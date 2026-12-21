#import "ForceVisible.h"

#import <Foundation/Foundation.h>

#include "MemoryUtils.h"
#include "GameOffsets.h"
#include "CpuGuard.h"
#include "../LogTextView.h"

#include <time.h>

namespace {

constexpr int      kMaxForceVisible = 24;
constexpr uint64_t kForceVisibleMs  = 250;
constexpr uint32_t kAllBits         = 0xFFFFFFFFu;
constexpr int      kMaxDictSlots    = 256;

struct BitArrayBoolean {
    uint32_t value;
    uint8_t  initialValue;
    uint8_t  padding[3];
    int32_t  mode;
};
static_assert(sizeof(BitArrayBoolean) == 12, "BitArrayBoolean layout changed");

struct Slot {
    uint64_t object;
    uint32_t saved;
};
Slot g_slots[kMaxForceVisible];
int  g_slotCount = 0;
uint64_t g_lastTickMs = 0;

uint64_t NowMs(void) {
    struct timespec ts;
    clock_gettime(CLOCK_MONOTONIC, &ts);
    return static_cast<uint64_t>(ts.tv_sec) * 1000ULL +
           static_cast<uint64_t>(ts.tv_nsec) / 1000000ULL;
}

void RestoreLocked(void) {
    for (int i = 0; i < g_slotCount; i++) {
        if (!isValidPtr(g_slots[i].object)) continue;
        WriteAddr<uint32_t>(RemoteWriteDomain::Feature,
                            g_slots[i].object + GameOffsets::BitArrayBooleanValue,
                            g_slots[i].saved);
    }
    if (g_slotCount > 0) log_user("[VISIBLE] restore %d gate(s)\n", g_slotCount);
    g_slotCount = 0;
}

int FindSlot(uint64_t object) {
    for (int i = 0; i < g_slotCount; i++)
        if (g_slots[i].object == object) return i;
    return -1;
}

}  // namespace

bool ForceVisibleEnabled(void) {
    NSUserDefaults *d = [NSUserDefaults standardUserDefaults];
    return [d objectForKey:@"renew.forceVisible"] ? [d boolForKey:@"renew.forceVisible"] : NO;
}

void ForceVisibleRestore(void) {
    RestoreLocked();
}

void TickForceVisible(uint64_t match) {
    if (!ForceVisibleEnabled() || !isValidPtr(match)) {
        if (g_slotCount > 0) RestoreLocked();
        return;
    }
    if (FeatureCpuThrottled()) return;

    const uint64_t now = NowMs();
    if (now - g_lastTickMs < kForceVisibleMs) return;
    g_lastTickMs = now;

    uint64_t dict = 0;
    if (!TryReadAddr(match + GameOffsets::MatchShortIdToPlayers, &dict) ||
        !isValidPtr(dict)) {
        return;
    }
    uint64_t entries = 0;
    int32_t count = 0;
    if (!TryReadAddr(dict + GameOffsets::DictionaryEntries, &entries) ||
        !isValidPtr(entries) ||
        !TryReadAddr(dict + GameOffsets::DictionaryCount, &count) ||
        count <= 0 || count > 128) {
        return;
    }
    uint64_t capacity = 0;
    if (!TryReadAddr(entries + GameOffsets::ArrayLength, &capacity) ||
        capacity < static_cast<uint64_t>(count) || capacity > kMaxDictSlots) {
        return;
    }

    int opened = 0;
    for (uint64_t i = 0; i < capacity; i++) {
        BytePlayerDictionaryEntry entry = {};
        if (!TryReadAddr(
                entries + GameOffsets::ArrayItems +
                    GameOffsets::BytePlayerEntrySize * i, &entry)) {
            continue;
        }
        if (entry.hashCode < 0 || !isValidPtr(entry.value)) continue;

        uint64_t object = 0;
        if (!TryReadAddr(entry.value + GameOffsets::PlayerModelVisibilityState,
                         &object) || !isValidPtr(object)) {
            continue;
        }
        BitArrayBoolean bits = {};
        if (!TryReadAddr(object + GameOffsets::BitArrayBooleanValue, &bits)) {
            continue;
        }
        if (bits.mode != GameOffsets::BitArrayBooleanAndTrue) continue;
        if (bits.value == kAllBits) continue;

        int slot = FindSlot(object);
        if (slot < 0) {
            if (g_slotCount >= kMaxForceVisible) continue;
            slot = g_slotCount++;
            g_slots[slot].object = object;
            g_slots[slot].saved = bits.value;
        }
        if (WriteAddr<uint32_t>(RemoteWriteDomain::Feature,
                                object + GameOffsets::BitArrayBooleanValue, kAllBits)) {
            opened++;
        }
    }

    static uint64_t sLogMs = 0;
    if (opened > 0 && now - sLogMs >= 5000) {
        sLogMs = now;
        log_user("[VISIBLE] gates=%d tracked=%d\n", opened, g_slotCount);
    }
}
