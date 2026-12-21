#import "PriStrike.h"

#import <Foundation/Foundation.h>

#include "MemoryUtils.h"
#include "GameOffsets.h"
#include "CpuGuard.h"
#include "../LogTextView.h"

#include <mutex>
#include <time.h>

namespace {

constexpr uint64_t kPriStrikeHoldMs     = 30;   // fire state held per pulse
constexpr uint64_t kPriStrikeIntervalMs = 90;   // ~11 pulses/s ceiling
constexpr uint64_t kPriStrikeResolveMs  = 400;  // re-resolve cadence
constexpr uint64_t kPriFireActive       = 2;    // slot 0x15 == 2 is "firing"
constexpr uint64_t kPriScopeAds         = 1;    // slot 0x0C != 0 is aimed

struct StrikeState {
    uint64_t player = 0;
    uint64_t fireAddr = 0;
    uint64_t scopeAddr = 0;
    uint64_t savedFire = 0;
    uint64_t savedScope = 0;
    bool     armed = false;
    bool     wroteFire = false;
    bool     wroteScope = false;
    bool     holding = false;
    bool     announced = false;
    uint64_t holdUntilMs = 0;
    uint64_t nextPulseMs = 0;
    uint64_t resolvedAtMs = 0;
};

StrikeState g_strike;
std::mutex g_strikeLock;

uint64_t NowMs(void) {
    struct timespec ts;
    clock_gettime(CLOCK_MONOTONIC, &ts);
    return static_cast<uint64_t>(ts.tv_sec) * 1000ULL +
           static_cast<uint64_t>(ts.tv_nsec) / 1000000ULL;
}

bool ReadU64(uint64_t addr, uint64_t *out) {
    return out && _read(addr, out, sizeof(*out));
}

bool ReadU32(uint64_t addr, uint32_t *out) {
    return out && _read(addr, out, sizeof(*out));
}

// Slots touched here are <= 32 bit while the union is 8 bytes wide, so the
// write preserves the upper lanes instead of zeroing them.
bool WriteSlotValue(uint64_t valueAddr, uint64_t value) {
    uint64_t current = 0;
    if (ReadU64(valueAddr, &current)) {
        const uint64_t mask = 0xFFFFFFFFULL;
        value = (current & ~mask) | (value & mask);
    }
    return WriteAddr<uint64_t>(RemoteWriteDomain::Aim, valueAddr, value);
}

bool ResolvePool(uint64_t player, uint64_t *outArray, uint32_t *outMaxVar) {
    uint64_t pool = 0;
    if (!ReadU64(player + GameOffsets::PlayerPRIDataPool, &pool) ||
        !isValidPtr(pool)) {
        return false;
    }
    uint64_t array = 0;
    uint32_t maxVar = 0;
    if (!ReadU64(pool + GameOffsets::ReplicationDataPoolData, &array) ||
        !isValidPtr(array) || !ReadU32(pool + 0x18, &maxVar)) {
        return false;
    }
    if (maxVar == 0 || maxVar > 4096) return false;
    *outArray = array;
    *outMaxVar = maxVar;
    return true;
}

void ReleaseLocked(uint64_t player) {
    if (!g_strike.armed) return;
    // A different Player means the captured addresses may already belong to a
    // freed object: restore only while the same pawn is still alive.
    const bool samePawn = (player == 0 || g_strike.player == player);
    if (samePawn) {
        if (g_strike.wroteFire && isValidPtr(g_strike.fireAddr))
            WriteSlotValue(g_strike.fireAddr, g_strike.savedFire);
        if (g_strike.wroteScope && isValidPtr(g_strike.scopeAddr))
            WriteSlotValue(g_strike.scopeAddr, g_strike.savedScope);
    }
    g_strike = StrikeState{};
}

}  // namespace

bool PriSlotValueAddress(uint64_t player, int varID, uint64_t *outValueAddress) {
    if (!outValueAddress || !isValidPtr(player) || varID < 0) return false;
    *outValueAddress = 0;

    uint64_t array = 0;
    uint32_t maxVar = 0;
    if (!ResolvePool(player, &array, &maxVar)) return false;
    if (static_cast<uint32_t>(varID) >= maxVar) return false;

    uint32_t length = 0;
    if (!ReadU32(array + GameOffsets::ArrayLength, &length)) return false;
    if (static_cast<uint32_t>(varID) >= length) return false;

    uint64_t entry = 0;
    if (!ReadU64(array + GameOffsets::ArrayItems + sizeof(uint64_t) *
                                                   static_cast<uint64_t>(varID),
                 &entry) ||
        !isValidPtr(entry)) {
        return false;
    }

    uint64_t raw = 0;
    if (!ReadU64(entry + GameOffsets::ReplicationDataValue, &raw)) return false;

    // PRIDataPoolUnsafe keeps the scalar behind a pointer; the regular pool
    // stores the union inline. Fire/scope values (0, 1, 2) can never pass the
    // pointer test, so the heuristic cannot misread them.
    *outValueAddress = isValidPtr(raw) ? raw : entry + GameOffsets::ReplicationDataValue;
    return isValidPtr(*outValueAddress);
}

bool PriSlotReadU64(uint64_t player, int varID, uint64_t *outValue) {
    uint64_t addr = 0;
    if (!PriSlotValueAddress(player, varID, &addr)) return false;
    return ReadU64(addr, outValue);
}

bool PriSlotWriteU64(uint64_t player, int varID, uint64_t value) {
    uint64_t addr = 0;
    if (!PriSlotValueAddress(player, varID, &addr)) return false;
    return WriteSlotValue(addr, value);
}

bool PriStrikeEnabled(void) {
    NSUserDefaults *d = [NSUserDefaults standardUserDefaults];
    return [d objectForKey:@"renew.priStrike"] ? [d boolForKey:@"renew.priStrike"] : NO;
}

void PriStrikeRelease(uint64_t player) {
    std::lock_guard<std::mutex> lk(g_strikeLock);
    ReleaseLocked(player);
}

bool PriStrikeTick(uint64_t player, bool wantShot) {
    if (!isValidPtr(player)) return false;

    std::lock_guard<std::mutex> lk(g_strikeLock);

    if (!PriStrikeEnabled() || !IsRemoteWriteDomainEnabled(RemoteWriteDomain::Aim)) {
        ReleaseLocked(player);
        return false;
    }
    if (FeatureCpuThrottled()) return false;

    const uint64_t now = NowMs();

    if (g_strike.armed && g_strike.player != player) ReleaseLocked(player);

    if (!g_strike.armed || now - g_strike.resolvedAtMs > kPriStrikeResolveMs) {
        uint64_t fireAddr = 0, scopeAddr = 0;
        if (!PriSlotValueAddress(player, GameOffsets::PriVarFire, &fireAddr) ||
            !PriSlotValueAddress(player, GameOffsets::PriVarScope, &scopeAddr)) {
            return false;
        }
        if (!g_strike.armed) {
            if (!ReadU64(fireAddr, &g_strike.savedFire) ||
                !ReadU64(scopeAddr, &g_strike.savedScope)) {
                return false;
            }
            g_strike.player = player;
            g_strike.armed = true;
            g_strike.announced = false;
        }
        g_strike.fireAddr = fireAddr;
        g_strike.scopeAddr = scopeAddr;
        g_strike.resolvedAtMs = now;
    }

    // Close a running pulse before anything else, so a hold can never be left
    // behind when the target drops or the trigger releases.
    if (g_strike.holding && now >= g_strike.holdUntilMs) {
        WriteSlotValue(g_strike.fireAddr, g_strike.savedFire);
        g_strike.holding = false;
    }

    if (!wantShot) return false;
    if (now < g_strike.nextPulseMs) return false;

    // Sighting first: the server must already hold the aimed state when the
    // fire state flips, otherwise the first shot of the pulse uses hip spread.
    if (!g_strike.wroteScope) {
        uint64_t scope = 0;
        if (ReadU64(g_strike.scopeAddr, &scope) && (scope & 0xFFFFFFFFULL) != kPriScopeAds) {
            g_strike.savedScope = scope;
            g_strike.wroteScope = WriteSlotValue(g_strike.scopeAddr, kPriScopeAds);
        } else {
            g_strike.wroteScope = true;   // already aiming; nothing to restore
        }
    }

    g_strike.wroteFire = WriteSlotValue(g_strike.fireAddr, kPriFireActive);
    g_strike.holding = g_strike.wroteFire;
    g_strike.holdUntilMs = now + kPriStrikeHoldMs;
    g_strike.nextPulseMs = now + kPriStrikeIntervalMs;

    if (g_strike.wroteFire && !g_strike.announced) {
        g_strike.announced = true;
        log_user("[PRI] strike live fire=0x%llx scope=0x%llx saved=%llu/%llu\n",
                 (unsigned long long)g_strike.fireAddr,
                 (unsigned long long)g_strike.scopeAddr,
                 (unsigned long long)g_strike.savedFire,
                 (unsigned long long)g_strike.savedScope);
    }
    return g_strike.wroteFire;
}
