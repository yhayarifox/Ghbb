#ifndef FeatureController_h
#define FeatureController_h

#include <stdint.h>
#include <stdbool.h>

// Frame-level exploit toggles ported from the OB55 donor build. Every write
// goes through RemoteWriteDomain::Feature (kernel R/W provider), never through
// a task port or task_for_pid.
void FeatureSyncPreferences(void);
void FeatureTick(uint64_t localPawn, uint64_t targetPawn);
bool FeatureSilentAimEnabled(void);
#ifdef __cplusplus
struct Vector3;
// Position the server currently holds for us (where the frozen model stands).
bool GhostModelPosition(Vector3 *out);
// Ghost freeze is on (the pin thread is running).
bool GhostActive(void);
// Horizontal distance between the frozen model point and our real position.
float GhostModelDistance(void);
// modelPos: where the frozen model stands for peers. livePos: our real position.
bool GhostMarkerState(Vector3 *modelPos, Vector3 *livePos);
// Height difference between the capsule centre the server sends and the feet.
float GhostModelYOffset(void);
// Drop the tracked mirrored position (match change, respawn, mode change).
void FeatureGhostReset(void);
#endif
// True when any feature needs a selected enemy this frame (silent aim, silent
// legit, aim magnet). Target selection must run even when silent aim is off.
bool FeatureTargetSelectionEnabled(void);
// Monotonic shot counter. The burst lock uses a gap in this counter to tell a
// released trigger from a held one: PlayerUGCStartFiring stays set for the
// whole weapon session, so it cannot be used as a "trigger held" signal.
uint64_t FeatureShotCounter(void);
void FeatureReset(void);

#endif /* FeatureController_h */
