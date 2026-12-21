#include "NetProbe.h"

#include <math.h>
#include <string.h>
#include <mach/mach_time.h>
#include <time.h>

#include "GameOffsets.h"
#include "UnityMath.h"
#include "MemoryUtils.h"
#include "LogTextView.h"

namespace {

uint64_t NowMs(void) {
    static mach_timebase_info_data_t tb = {};
    if (tb.denom == 0) mach_timebase_info(&tb);
    return (mach_absolute_time() * tb.numer / tb.denom) / 1000000ULL;
}

bool Sane3(const Vector3 &v) {
    return isfinite(v.x) && isfinite(v.y) && isfinite(v.z) &&
           fabsf(v.x) < 1.0e5f && fabsf(v.y) < 1.0e5f && fabsf(v.z) < 1.0e5f;
}

constexpr int kPriSlots = 96;
constexpr int kPriLogPerTick = 8;

uint64_t sLogMs = 0;
uint64_t sPriMs = 0;
Vector3 sLastPos = {};
bool sHavePos = false;

// Player rotation cluster (dump.cs, OB56 1.135.1). One of these is the value
// the client hands to the network layer; logging them all shows which one
// follows the camera and which one is written by the game itself.
struct RotField { uint64_t off; const char *name; Quaternion last; bool have; };
RotField sRots[] = {
    { 0x05C8, "q5C8",  {}, false },
    { 0x068C, "q68C",  {}, false },
    { 0x06A8, "q6A8",  {}, false },
    { 0x0A58, "qA58",  {}, false },
    { 0x0A68, "qA68",  {}, false },
    { 0x1C84, "q1C84", {}, false },
    { 0x1C94, "curAim", {}, false },
    { 0x1CA4, "q1CA4", {}, false },
    { 0x1CBC, "q1CBC", {}, false },
    { 0x1CCC, "q1CCC", {}, false },
    { 0x1CDC, "q1CDC", {}, false },
    { 0x1CEC, "q1CEC", {}, false },
};
uint32_t sLastAimCount = 0;
bool sHaveAimCount = false;

// PRI replication pool (ReplicationDataPool): m_Datas at +0x10 is a
// ReplicationData[] of pointers; each entry carries GroupID at +0x10 and the
// 8-byte union value at +0x18. Reading it shows exactly what the client
// replicates to the server this tick.
struct PriSlot { uint32_t gid; uint64_t val; bool have; };
PriSlot sPri[kPriSlots] = {};
uint64_t sPriPool = 0;

void PriDump(uint64_t localPawn) {
    uint64_t pool = ReadAddr<uint64_t>(localPawn + GameOffsets::PlayerPRIDataPool);
    if (!isValidPtr(pool)) {
        if (pool != sPriPool) {
            sPriPool = pool;
            log_user("[PRI] pool=0x%llx invalid\n", (unsigned long long)pool);
        }
        return;
    }
    if (pool != sPriPool) {
        sPriPool = pool;
        memset(sPri, 0, sizeof(sPri));
        log_user("[PRI] pool=0x%llx\n", (unsigned long long)pool);
    }
    uint64_t arr = ReadAddr<uint64_t>(pool + 0x10);
    int32_t maxCount = ReadAddr<int32_t>(pool + 0x18);
    if (!isValidPtr(arr)) return;
    int32_t len = ReadAddr<int32_t>(arr + 0x18);
    if (len < 0 || len > kPriSlots) len = kPriSlots;

    struct PriRaw { uint32_t gid; uint32_t pad; uint64_t val; };
    int lines = 0;
    for (int i = 0; i < len; i++) {
        uint64_t elem = ReadAddr<uint64_t>(arr + 0x20 + (uint64_t)i * 8);
        if (!isValidPtr(elem)) continue;
        PriRaw raw = ReadAddr<PriRaw>(elem + 0x10);
        uint32_t gid = raw.gid;
        uint64_t val = raw.val;
        PriSlot &s = sPri[i];
        if (s.have && s.gid == gid && s.val == val) continue;
        s.gid = gid; s.val = val; s.have = true;
        if (lines++ >= kPriLogPerTick) continue;
        float f;
        memcpy(&f, &val, sizeof(f));
        log_user("[PRI] i=%d gid=%u val=0x%llx f=%.3f\n", i, gid,
                 (unsigned long long)val, (double)f);
    }
    if (lines > kPriLogPerTick)
        log_user("[PRI] ... %d more changed (max=%d len=%d)\n",
                 lines - kPriLogPerTick, (int)maxCount, (int)len);
}

} // namespace


void NetProbeTick(uint64_t localPawn) {
    if (!isValidPtr(localPawn)) return;
    uint64_t now = NowMs();

    // The fire state lives for a few frames; a 1 Hz sample never sees it.
    if (now - sPriMs >= 100) {
        sPriMs = now;
        PriDump(localPawn);
    }

    if (now - sLogMs < 1000) return;
    sLogMs = now;

    Vector3 pos = {};
    uint64_t node = ReadAddr<uint64_t>(localPawn + GameOffsets::PlayerRootNode);
    if (isValidPtr(node)) {
        pos = getPositionExtUncached(ReadAddr<uint64_t>(node + GameOffsets::TransformNodeTransform));
    }
    if (!Sane3(pos)) {
        pos = getPositionExtUncached(ReadAddr<uint64_t>(localPawn + GameOffsets::EntityCachedTransform));
    }
    if (!Sane3(pos)) { log_user("[NET] no-position\n"); return; }

    float moved = 0.0f;
    if (sHavePos) {
        moved = sqrtf((pos.x - sLastPos.x) * (pos.x - sLastPos.x) +
                      (pos.y - sLastPos.y) * (pos.y - sLastPos.y) +
                      (pos.z - sLastPos.z) * (pos.z - sLastPos.z));
    }
    sLastPos = pos;
    sHavePos = true;

    Quaternion rot = ReadAddr<Quaternion>(localPawn + GameOffsets::PlayerCurrentAimRotation);
    if (!isfinite(rot.x) || !isfinite(rot.w)) rot = Quaternion(0, 0, 0, 1);

    uint8_t fire = ReadAddr<uint8_t>(localPawn + GameOffsets::PlayerIsPrepareAttack);
    uint64_t info = ReadAddr<uint64_t>(localPawn + GameOffsets::PlayerAimInfoSlots[0]);
    Vector3 start = {}, dir = {};
    if (isValidPtr(info)) {
        start = ReadAddr<Vector3>(info + GameOffsets::HitInfoStartPosition);
        dir = ReadAddr<Vector3>(info + GameOffsets::HitInfoRayDirection);
    }

    log_user("[NET] pos=(%.2f %.2f %.2f) moved=%.2f rot=(%.3f %.3f %.3f %.3f) fire=%d "
             "info=0x%llx start=(%.2f %.2f %.2f) dir=(%.2f %.2f %.2f)\n",
             (double)pos.x, (double)pos.y, (double)pos.z, (double)moved,
             (double)rot.x, (double)rot.y, (double)rot.z, (double)rot.w,
             fire ? 1 : 0, (unsigned long long)info,
             (double)start.x, (double)start.y, (double)start.z,
             (double)dir.x, (double)dir.y, (double)dir.z);

    for (RotField &f : sRots) {
        Quaternion q = ReadAddr<Quaternion>(localPawn + f.off);
        if (!isfinite(q.x) || !isfinite(q.y) || !isfinite(q.z) || !isfinite(q.w)) continue;
        if (f.have &&
            fabsf(q.x - f.last.x) < 1.0e-4f && fabsf(q.y - f.last.y) < 1.0e-4f &&
            fabsf(q.z - f.last.z) < 1.0e-4f && fabsf(q.w - f.last.w) < 1.0e-4f) continue;
        f.last = q;
        f.have = true;
        log_user("[NETQ] %s=(%.4f %.4f %.4f %.4f)\n", f.name,
                 (double)q.x, (double)q.y, (double)q.z, (double)q.w);
    }

    uint32_t aimCount = ReadAddr<uint32_t>(localPawn + 0x890);
    if (!sHaveAimCount || aimCount != sLastAimCount) {
        sHaveAimCount = true;
        sLastAimCount = aimCount;
        log_user("[NETQ] callSetAimRotation=%u\n", aimCount);
    }
}
