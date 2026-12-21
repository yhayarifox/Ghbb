#ifndef ForceVisible_h
#define ForceVisible_h

#include <stdbool.h>
#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

// Forces every player's avatar render gate open.
//
// Player.CNELANECFHO at +0xB78 points at a GCommon.BitArrayBoolean
// (m_Value 0x10, m_InitialValue 0x14, m_Mode 0x18). The streamer clears the
// STREAMER / ZoneChange bits when it culls a model, and the aggregate reads
// visible only when every bit is set (mode AND_TRUE == 0, value == 0xFFFFFFFF).
// Writing the full mask makes the game render avatars it decided to hide, so
// bodies appear through walls and beyond the streamer's own range instead of
// only as ESP boxes.
//
// Only AND_TRUE objects are touched: an OR_TRUE/unknown object is left alone,
// because a full mask means something different there.

bool ForceVisibleEnabled(void);
void TickForceVisible(uint64_t match);
void ForceVisibleRestore(void);

#ifdef __cplusplus
}
#endif

#endif /* ForceVisible_h */
