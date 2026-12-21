#import "Impulse.h"

#import <Foundation/Foundation.h>

#include "MemoryUtils.h"
#include "GameOffsets.h"
#include "GameLogic.h"
#include "CpuGuard.h"
#include "../LogTextView.h"

#include <cmath>

namespace {

constexpr float kImpulseMaxSpeed = 40.0f;
constexpr float kImpulseEps      = 0.05f;

float Length3(const Vector3 &v) {
    return sqrtf(v.x * v.x + v.y * v.y + v.z * v.z);
}

bool ReadVec(uint64_t addr, Vector3 *out) {
    return out && _read(addr, out, sizeof(*out));
}

Vector3 BonePos(uint64_t pawn, uint64_t boneOffset) {
    if (!isValidPtr(pawn)) return {};
    uint64_t bodyPart = ReadAddr<uint64_t>(pawn + boneOffset);
    if (!isValidPtr(bodyPart)) return {};
    uint64_t node = ReadAddr<uint64_t>(bodyPart + GameOffsets::TransformNodeTransform);
    if (!isValidPtr(node)) return {};
    return getPositionExt(node);
}

bool ValidVec(const Vector3 &v) {
    return std::isfinite(v.x) && std::isfinite(v.y) && std::isfinite(v.z) &&
           fabsf(v.x) < 100000.0f && fabsf(v.y) < 100000.0f && fabsf(v.z) < 100000.0f &&
           (v.x != 0.0f || v.y != 0.0f || v.z != 0.0f);
}

struct ImpulseState {
    bool written = false;
    Vector3 last{};
};

ImpulseState g_imp;

int Mode(void) {
    NSUserDefaults *d = [NSUserDefaults standardUserDefaults];
    int m = (int)lroundf([d floatForKey:@"renew.impulseMode"]);
    return (m >= 0 && m <= 3) ? m : 0;
}

float Speed(void) {
    NSUserDefaults *d = [NSUserDefaults standardUserDefaults];
    float s = [d objectForKey:@"renew.impulseSpeed"] ? [d floatForKey:@"renew.impulseSpeed"] : 14.0f;
    if (!(s >= 1.0f)) s = 14.0f;
    if (s > kImpulseMaxSpeed) s = kImpulseMaxSpeed;
    return s;
}

bool Same(const Vector3 &a, const Vector3 &b) {
    return fabsf(a.x - b.x) <= kImpulseEps &&
           fabsf(a.y - b.y) <= kImpulseEps &&
           fabsf(a.z - b.z) <= kImpulseEps;
}

}  // namespace

bool ImpulseEnabled(void) {
    NSUserDefaults *d = [NSUserDefaults standardUserDefaults];
    return [d objectForKey:@"renew.impulse"] ? [d boolForKey:@"renew.impulse"] : NO;
}

bool ImpulseRead(uint64_t player, Vector3 *outVelocity) {
    if (!isValidPtr(player) || !outVelocity) return false;
    return ReadVec(player + GameOffsets::PlayerForceMoveVelocity, outVelocity);
}

bool ImpulseWrite(uint64_t player, const Vector3 &velocity) {
    if (!isValidPtr(player)) return false;
    if (!IsRemoteWriteDomainEnabled(RemoteWriteDomain::Feature)) return false;
    if (!WriteAddr<Vector3>(RemoteWriteDomain::Feature,
                            player + GameOffsets::PlayerForceMoveVelocity, velocity)) {
        return false;
    }
    g_imp.written = true;
    g_imp.last = velocity;
    return true;
}

void ImpulseReset(void) {
    g_imp.written = false;
    g_imp.last = Vector3{};
}

void TickImpulse(uint64_t localPawn, uint64_t targetPawn) {
    if (!isValidPtr(localPawn)) return;

    const bool on = ImpulseEnabled();
    if (!on) {
        if (g_imp.written) {
            ImpulseWrite(localPawn, Vector3{});
            g_imp.written = false;
            g_imp.last = Vector3{};
            log_user("[IMPULSE] off - velocity cleared\n");
        }
        return;
    }
    if (FeatureCpuThrottled()) return;

    const float speed = Speed();
    const int mode = Mode();

    // No locked target means no direction: stop instead of coasting on the
    // last vector. Fly needs none, every other mode does.
    if (mode != 1 && !isValidPtr(targetPawn)) {
        if (g_imp.written) {
            ImpulseWrite(localPawn, Vector3{});
            g_imp.written = false;
            g_imp.last = Vector3{};
        }
        return;
    }

    Vector3 desired{};

    if (mode == 1) {
        desired = {0.0f, speed, 0.0f};
    } else {
        Vector3 self = BonePos(localPawn, GameOffsets::PlayerHeadNode);
        Vector3 foe = BonePos(targetPawn, GameOffsets::PlayerHeadNode);
        if (!ValidVec(self) || !ValidVec(foe)) return;

        Vector3 dir{foe.x - self.x, foe.y - self.y, foe.z - self.z};
        if (mode == 0 || mode == 3) dir.y = 0.0f;   // stay on the ground
        const float len = Length3(dir);
        if (len < 0.05f) return;
        const float k = (mode == 3 ? -speed : speed) / len;
        desired = {dir.x * k, dir.y * k, dir.z * k};
    }

    if (!ValidVec(desired)) return;
    if (g_imp.written && Same(g_imp.last, desired)) return;
    if (ImpulseWrite(localPawn, desired)) {
        static int sLogged = -1;
        if (sLogged != mode) {
            sLogged = mode;
            log_user("[IMPULSE] mode=%d speed=%.1f vec=(%.1f,%.1f,%.1f)\n",
                     mode, speed, desired.x, desired.y, desired.z);
        }
    }
}
