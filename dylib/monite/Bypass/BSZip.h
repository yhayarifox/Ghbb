#ifndef BS_ZIP_H
#define BS_ZIP_H

#include <stdbool.h>
#include <stddef.h>

#ifdef __cplusplus
extern "C" {
#endif

/* Extracts a zip archive (stored + deflate, symlinks, directories) into
 * dest_dir, creating parents as needed. Returns false on a hard error. */
bool bs_unzip(const char *zip_path, const char *dest_dir);

/* Number of entries extracted by the last successful bs_unzip call. */
size_t bs_unzip_entry_count(void);

#ifdef __cplusplus
}
#endif

#endif
