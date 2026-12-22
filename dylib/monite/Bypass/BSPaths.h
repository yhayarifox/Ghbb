#ifndef BS_PATHS_H
#define BS_PATHS_H

#include <stdbool.h>
#include <stddef.h>

#ifdef __cplusplus
extern "C" {
#endif

/* >0 while the payload itself is touching disk (snapshot extraction), so the
 * file hooks must let those calls through untouched. */
extern __thread int bs_internal_depth;

extern char bs_bundle_path[1024];
extern char bs_clean_root[1024];
extern volatile bool bs_snapshot_ready;

/* Starts the one-time extraction of the pristine bundle snapshot. */
void bs_snapshot_prepare(void);

/* Maps a live-bundle path onto the pristine snapshot copy. */
bool bs_redirect_path(const char *path, char *out, size_t outlen);

/* True for jailbreak / cheat artifacts the game must not see. */
bool bs_is_hidden(const char *path);

/* True when the path belongs to our own payload. */
bool bs_is_own_artifact(const char *path);

#ifdef __cplusplus
}
#endif

#endif
