#ifndef Impulse_h
#define Impulse_h

#include "UnityMath.h"

#ifdef __cplusplus
extern "C" {
#endif

// Movement-impulse channel.
//
// Player.PGAFCIAIJKJ at +0x1188 is the external-velocity vector that the game
// adds to the character controller every frame. Verified twice from the OB56
// binary:
//
//   Player.SetForceMoveVelocity(Vector3, uint)  RVA 0x5BF0DB0
//       str d1,[x19,#0x1188] ; str s0,[x19,#0x1190] ; [x19+0x1180] dict
//   Player.GetForceMoveVelocity()               RVA 0x5B7ECAC
//       returns [x19+0x1188..0x1190]
//   integrator                                  RVA 0x5C91440
//       v = [player+0x2178]+0x48 (base) * dt + [player+0x1188] * dt
//
// The only two writers are inside CLFDDBIAOKA (Player+0x1308, the force-move
// manager), so nothing clears the vector between knockback events: a written
// value keeps being added until it is written back to zero. The position that
// results is produced by the game's own controller, so it replicates as
// ordinary movement instead of a transform jump.

// renew.impulse toggle, read fresh so the menu needs no restart.
bool ImpulseEnabled(void);

bool ImpulseRead(uint64_t player, Vector3 *outVelocity);
bool ImpulseWrite(uint64_t player, const Vector3 &velocity);

// Menu-driven application: renew.impulse / renew.impulseMode / renew.impulseSpeed.
void TickImpulse(uint64_t localPawn, uint64_t targetPawn);
void ImpulseReset(void);

#ifdef __cplusplus
}
#endif

#endif /* Impulse_h */
