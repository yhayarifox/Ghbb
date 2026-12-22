#include "BSZip.h"

#include <dirent.h>
#include <errno.h>
#include <fcntl.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/mman.h>
#include <sys/stat.h>
#include <unistd.h>
#include <zlib.h>

static size_t g_extracted = 0;

size_t bs_unzip_entry_count(void) { return g_extracted; }

static uint16_t rd16(const uint8_t *p) { return (uint16_t)(p[0] | (p[1] << 8)); }
static uint32_t rd32(const uint8_t *p) {
    return (uint32_t)p[0] | ((uint32_t)p[1] << 8) | ((uint32_t)p[2] << 16) | ((uint32_t)p[3] << 24);
}

static void make_parents(const char *path) {
    char buffer[4096];
    size_t len = strlen(path);
    if (len >= sizeof(buffer)) return;
    memcpy(buffer, path, len + 1);
    for (char *cursor = buffer + 1; *cursor; cursor++) {
        if (*cursor != '/') continue;
        *cursor = 0;
        mkdir(buffer, 0755);
        *cursor = '/';
    }
}

static bool write_file(const char *path, const uint8_t *data, size_t size, mode_t mode) {
    make_parents(path);
    int fd = open(path, O_WRONLY | O_CREAT | O_TRUNC, mode ? mode : 0644);
    if (fd < 0) return false;
    size_t written = 0;
    while (written < size) {
        ssize_t n = write(fd, data + written, size - written);
        if (n <= 0) { close(fd); return false; }
        written += (size_t)n;
    }
    close(fd);
    chmod(path, mode ? mode : 0644);
    return true;
}

static bool inflate_stream_to_file(const uint8_t *src, size_t src_len,
                                   const char *path, mode_t mode) {
    make_parents(path);
    int fd = open(path, O_WRONLY | O_CREAT | O_TRUNC, mode ? mode : 0644);
    if (fd < 0) return false;

    z_stream stream;
    memset(&stream, 0, sizeof(stream));
    if (inflateInit2(&stream, -MAX_WBITS) != Z_OK) { close(fd); return false; }

    uint8_t out[65536];
    size_t in_offset = 0;
    bool ok = true;
    int rc = Z_OK;
    while (rc != Z_STREAM_END) {
        if (stream.avail_in == 0) {
            size_t chunk = src_len > in_offset ? src_len - in_offset : 0;
            if (chunk == 0) { ok = false; break; }
            if (chunk > (1u << 20)) chunk = 1u << 20;
            stream.next_in = (Bytef *)(src + in_offset);
            stream.avail_in = (uInt)chunk;
            in_offset += chunk;
        }
        stream.next_out = out;
        stream.avail_out = sizeof(out);
        rc = inflate(&stream, Z_NO_FLUSH);
        if (rc != Z_OK && rc != Z_STREAM_END) { ok = false; break; }
        size_t have = sizeof(out) - stream.avail_out;
        size_t written = 0;
        while (written < have) {
            ssize_t n = write(fd, out + written, have - written);
            if (n <= 0) { ok = false; break; }
            written += (size_t)n;
        }
        if (!ok) break;
    }
    inflateEnd(&stream);
    close(fd);
    if (ok) chmod(path, mode ? mode : 0644);
    else unlink(path);
    return ok;
}

static bool inflate_to(const uint8_t *src, size_t src_len, uint8_t *dst, size_t dst_len) {
    z_stream stream;
    memset(&stream, 0, sizeof(stream));
    if (inflateInit2(&stream, -MAX_WBITS) != Z_OK) return false;
    stream.next_in = (Bytef *)src;
    stream.avail_in = (uInt)src_len;
    stream.next_out = dst;
    stream.avail_out = (uInt)dst_len;
    int rc = inflate(&stream, Z_FINISH);
    inflateEnd(&stream);
    return (rc == Z_STREAM_END || rc == Z_OK) && stream.total_out == dst_len;
}

bool bs_unzip(const char *zip_path, const char *dest_dir) {
    g_extracted = 0;
    int fd = open(zip_path, O_RDONLY);
    if (fd < 0) return false;
    struct stat st;
    if (fstat(fd, &st) != 0 || st.st_size < 22) { close(fd); return false; }
    size_t size = (size_t)st.st_size;
    uint8_t *map = mmap(NULL, size, PROT_READ, MAP_PRIVATE, fd, 0);
    close(fd);
    if (map == MAP_FAILED) return false;

    /* End of central directory: scan backwards over the (optional) comment. */
    size_t eocd = 0;
    size_t limit = size > 66000 ? size - 66000 : 0;
    for (size_t pos = size - 22 + 1; pos-- > limit;) {
        if (rd32(map + pos) == 0x06054b50) { eocd = pos; break; }
    }
    if (!eocd) { munmap(map, size); return false; }

    uint16_t entries = rd16(map + eocd + 10);
    uint32_t cd_offset = rd32(map + eocd + 16);

    bool ok = true;
    size_t cursor = cd_offset;
    for (uint16_t index = 0; index < entries; index++) {
        if (cursor + 46 > size || rd32(map + cursor) != 0x02014b50) { ok = false; break; }
        const uint8_t *entry = map + cursor;
        uint16_t method = rd16(entry + 10);
        uint32_t compressed = rd32(entry + 20);
        uint32_t uncompressed = rd32(entry + 24);
        uint16_t name_len = rd16(entry + 28);
        uint16_t extra_len = rd16(entry + 30);
        uint16_t comment_len = rd16(entry + 32);
        uint32_t external = rd32(entry + 38);
        uint32_t local_offset = rd32(entry + 42);
        const char *name = (const char *)(entry + 46);

        char path[4096];
        if (name_len == 0 || name_len >= 3000) { ok = false; break; }
        snprintf(path, sizeof(path), "%s/%.*s", dest_dir, name_len, name);

        if (name[name_len - 1] == '/') {
            make_parents(path);
            mkdir(path, 0755);
        } else {
            if (local_offset + 30 > size || rd32(map + local_offset) != 0x04034b50) { ok = false; break; }
            uint16_t local_name = rd16(map + local_offset + 26);
            uint16_t local_extra = rd16(map + local_offset + 28);
            const uint8_t *payload = map + local_offset + 30 + local_name + local_extra;
            if ((size_t)(payload - map) + compressed > size) { ok = false; break; }

            mode_t mode = (mode_t)((external >> 16) & 0777);
            bool is_symlink = ((external >> 16) & 0xF000) == 0xA000;

            if (method != 0 && method != 8) { ok = false; break; }

            if (is_symlink) {
                /* Link targets are tiny; keep them in memory. */
                uint8_t *heap = NULL;
                const uint8_t *data = payload;
                if (method == 8) {
                    heap = malloc(uncompressed ? uncompressed + 1 : 2);
                    if (!heap || !inflate_to(payload, compressed, heap, uncompressed)) {
                        free(heap);
                        ok = false;
                        break;
                    }
                    data = heap;
                }
                char target[2048];
                size_t copy = uncompressed < sizeof(target) - 1 ? uncompressed : sizeof(target) - 1;
                memcpy(target, data, copy);
                target[copy] = 0;
                free(heap);
                make_parents(path);
                unlink(path);
                symlink(target, path);
            } else {
                bool stored_ok = (method == 0)
                    ? write_file(path, payload, uncompressed, mode)
                    : inflate_stream_to_file(payload, compressed, path, mode);
                if (!stored_ok) { ok = false; break; }
            }
        }

        g_extracted++;
        cursor += 46 + name_len + extra_len + comment_len;
    }

    munmap(map, size);
    return ok;
}
