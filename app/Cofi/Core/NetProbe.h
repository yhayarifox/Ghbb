#ifndef NetProbe_h
#define NetProbe_h

#include <stdint.h>
#include <stdbool.h>

// Phase 1 of the Remote Strike plan: read-only mirror of the state the client
// serialises to the server (position, camera rotation, fire flags, aim info).
// Nothing here writes; it exists so the packet path can be identified from a
// device log instead of guessed.
void NetProbeTick(uint64_t localPawn);

#endif
