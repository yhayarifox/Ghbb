#ifndef PriStrike_h
#define PriStrike_h

#include <stdbool.h>
#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

// Replication-channel shot trigger.
//
// The client never sends a fire packet: of the 257 RUDP_C2S_* commands in the
// OB56 dump none carries a shot, a hit or a movement. The server rebuilds the
// shot from the shooter's replicated state instead, and that state lives in
// Player.m_PRIDataPool. Two of its slots decide the shot:
//
//   0x15 (PriVarFire)   byte  Player.SetFireStatePRIData  RVA 0x5CC67BC
//                             Player.get_IsFiringFromPRI RVA 0x5CB5DE4 -> slot == 2
//   0x0C (PriVarScope)  uint  Player.SetSightingPRIData   RVA 0x5CC68D0
//
// The game writes those slots only on input transitions (two call sites each),
// so a single external write persists until the next real press. A write of 2
// into 0x15 is therefore a shot that exists in the replication stream and
// nowhere in the touch stream.
//
// Pool traversal, verified against ReplicationDataPool / GetDataUInt8
// (RVA 0x71EA99C):
//   Player + 0x70 -> pool
//   pool   + 0x10 -> ReplicationData[] m_Datas
//   pool   + 0x18 -> int m_MaxVarCount
//   array  + 0x18 -> int max_length
//   array  + 0x20 + 8 * varID -> ReplicationData*
//   entry  + 0x18 -> ReplicationDataValueUnion (8 bytes)
// PRIDataPoolUnsafe stores a pointer at entry+0x18; that case is dereferenced.

bool PriSlotValueAddress(uint64_t player, int varID, uint64_t *outValueAddress);
bool PriSlotReadU64(uint64_t player, int varID, uint64_t *outValue);
bool PriSlotWriteU64(uint64_t player, int varID, uint64_t value);

// renew.priStrike toggle. Read once per call so the menu needs no restart.
bool PriStrikeEnabled(void);

// Pulsed fire trigger. wantShot = "a target is locked and the trigger is hot".
// Each accepted pulse writes fire=2 for kPriStrikeHoldMs, then returns the
// slot to its captured value, so the game's own state machine never sees a
// value it did not write. Returns true when a pulse was emitted.
bool PriStrikeTick(uint64_t player, bool wantShot);

// Restores both slots to the values captured at arm time. Safe to call with
// no arm: it only reads state and returns.
void PriStrikeRelease(uint64_t player);

#ifdef __cplusplus
}
#endif

#endif /* PriStrike_h */
