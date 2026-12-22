"""Minimal Mach-O surgery: load-command insertion and code-signature checks."""
import struct

MH_MAGIC_64 = 0xFEEDFACF
LC_SEGMENT_64 = 0x19
LC_SYMTAB = 0x2
LC_CODE_SIGNATURE = 0x1D
LC_LOAD_DYLIB = 0xC
LC_RPATH = 0x8000001C
CSMAGIC_EMBEDDED_SIGNATURE = 0xFADE0CC0
CSMAGIC_CODEDIRECTORY = 0xFADE0C02


def _align(value, alignment=8):
    return (value + alignment - 1) // alignment * alignment


class MachO:
    def __init__(self, data):
        self.data = bytearray(data)
        if struct.unpack_from('<I', self.data, 0)[0] != MH_MAGIC_64:
            raise ValueError('not a thin arm64 Mach-O')
        self.ncmds = struct.unpack_from('<I', self.data, 16)[0]
        self.sizeofcmds = struct.unpack_from('<I', self.data, 20)[0]
        self.commands = []
        cursor = 32
        for _ in range(self.ncmds):
            cmd, size = struct.unpack_from('<II', self.data, cursor)
            self.commands.append((cursor, cmd, size))
            cursor += size

    @property
    def header_end(self):
        return 32 + self.sizeofcmds

    def load_command(self, cmd_type):
        for offset, cmd, size in self.commands:
            if cmd == cmd_type:
                return offset, size
        return None

    def dylib_names(self):
        names = []
        for offset, cmd, size in self.commands:
            if cmd in (LC_LOAD_DYLIB, 0x18, 0x80000018, 0x1F, 0x8000001F):
                str_off = struct.unpack_from('<I', self.data, offset + 8)[0]
                raw = self.data[offset + str_off:offset + size].split(b'\0')[0]
                names.append(raw.decode(errors='ignore'))
        return names

    def rpaths(self):
        paths = []
        for offset, cmd, size in self.commands:
            if cmd == LC_RPATH:
                str_off = struct.unpack_from('<I', self.data, offset + 8)[0]
                raw = self.data[offset + str_off:offset + size].split(b'\0')[0]
                paths.append(raw.decode(errors='ignore'))
        return paths

    def strip_signature(self):
        found = self.load_command(LC_CODE_SIGNATURE)
        if not found:
            return False
        offset, _ = found
        dataoff, datasize = struct.unpack_from('<II', self.data, offset + 8)
        del self.data[dataoff:dataoff + datasize]
        del self.data[offset:offset + 16]
        self.ncmds -= 1
        self.sizeofcmds -= 16
        struct.pack_into('<I', self.data, 16, self.ncmds)
        struct.pack_into('<I', self.data, 20, self.sizeofcmds)
        self.__init__(bytes(self.data))
        return True

    def first_section_offset(self):
        smallest = None
        for offset, cmd, size in self.commands:
            if cmd != LC_SEGMENT_64:
                continue
            nsects = struct.unpack_from('<I', self.data, offset + 64)[0]
            cursor = offset + 72
            for _ in range(nsects):
                sect_offset = struct.unpack_from('<I', self.data, cursor + 48)[0]
                if sect_offset and (smallest is None or sect_offset < smallest):
                    smallest = sect_offset
                cursor += 80
        return smallest or len(self.data)

    def add_load_command(self, blob):
        free = self.first_section_offset() - self.header_end
        if len(blob) > free:
            raise ValueError(f'no header space: need {len(blob)}, free {free}')
        start = self.header_end
        self.data[start:start + len(blob)] = blob
        self.ncmds += 1
        self.sizeofcmds += len(blob)
        struct.pack_into('<I', self.data, 16, self.ncmds)
        struct.pack_into('<I', self.data, 20, self.sizeofcmds)
        self.__init__(bytes(self.data))

    def tobytes(self):
        return bytes(self.data)


def _dylib_command(path):
    name = path.encode() + b'\0'
    size = _align(24 + len(name))
    blob = struct.pack('<IIIIII', LC_LOAD_DYLIB, size, 24, 2, 0x10000, 0x10000)
    blob += name + b'\0' * (size - 24 - len(name))
    return blob


def _rpath_command(path):
    name = path.encode() + b'\0'
    size = _align(12 + len(name))
    blob = struct.pack('<III', LC_RPATH, size, 12)
    blob += name + b'\0' * (size - 12 - len(name))
    return blob


def inject_dylib(path, dylib='@rpath/Monite.dylib', rpath='@executable_path/Frameworks',
                 strip_signature=False):
    """Add LC_LOAD_DYLIB (+ LC_RPATH when missing).

    The existing LC_CODE_SIGNATURE is kept by default: ldid replaces it in
    place, while a truncated file trips ldid's __LINKEDIT bounds check.
    """
    with open(path, 'rb') as handle:
        macho = MachO(handle.read())
    if strip_signature:
        macho.strip_signature()
    if rpath not in macho.rpaths():
        macho.add_load_command(_rpath_command(rpath))
    if dylib not in macho.dylib_names():
        macho.add_load_command(_dylib_command(dylib))
    with open(path, 'wb') as handle:
        handle.write(macho.tobytes())
    return dylib in MachO(open(path, 'rb').read()).dylib_names()


def check_signature(path, samples=48):
    """Verify that the CodeDirectory page hashes match the file on disk."""
    import hashlib

    data = open(path, 'rb').read()
    if len(data) < 32 or struct.unpack_from('<I', data, 0)[0] != MH_MAGIC_64:
        return False, 'not a thin Mach-O'
    macho = MachO(data)
    found = macho.load_command(LC_CODE_SIGNATURE)
    if not found:
        return False, 'no LC_CODE_SIGNATURE'
    offset, _ = found
    sig_off, sig_size = struct.unpack_from('<II', data, offset + 8)
    if sig_off + sig_size > len(data):
        return False, 'signature out of range'
    if struct.unpack_from('>I', data, sig_off)[0] != CSMAGIC_EMBEDDED_SIGNATURE:
        return False, 'bad superblob magic'
    count = struct.unpack_from('>I', data, sig_off + 8)[0]
    directory = None
    for index in range(count):
        entry = sig_off + 12 + index * 8
        if struct.unpack_from('>I', data, entry)[0] == 0:
            directory = sig_off + struct.unpack_from('>I', data, entry + 4)[0]
            break
    if directory is None or struct.unpack_from('>I', data, directory)[0] != CSMAGIC_CODEDIRECTORY:
        return False, 'no CodeDirectory'
    hash_offset = struct.unpack_from('>I', data, directory + 16)[0]
    slots = struct.unpack_from('>I', data, directory + 28)[0]
    code_limit = struct.unpack_from('>I', data, directory + 32)[0]
    hash_size = data[directory + 36]
    hash_type = data[directory + 37]
    page_size = 1 << data[directory + 39]
    digest = hashlib.sha256 if hash_type == 2 else hashlib.sha1 if hash_type == 1 else None
    if digest is None:
        return False, f'unsupported hash type {hash_type}'
    if slots == 0:
        return False, 'no code slots'
    step = max(1, slots // samples)
    for page in range(0, slots, step):
        start = page * page_size
        end = min(start + page_size, code_limit)
        if end > len(data):
            return False, 'page beyond EOF'
        expected = digest(data[start:end]).digest()
        slot = data[directory + hash_offset + page * hash_size:
                    directory + hash_offset + (page + 1) * hash_size]
        if slot != expected[:len(slot)]:
            return False, f'page {page} mismatch'
    return True, f'{hash_type} pages={slots}'


def min_os_version(path):
    """Return the LC_BUILD_VERSION/LV_MINOS string of a Mach-O, or None."""
    with open(path, 'rb') as handle:
        data = handle.read()
    if len(data) < 32:
        return None
    magic = struct.unpack_from('<I', data, 0)[0]
    if magic != 0xFEEDFACF:
        return None
    ncmds = struct.unpack_from('<I', data, 16)[0]
    cursor = 32
    for _ in range(ncmds):
        if cursor + 8 > len(data):
            return None
        cmd, size = struct.unpack_from('<II', data, cursor)
        if cmd == 0x32 and cursor + 16 <= len(data):
            value = struct.unpack_from('<I', data, cursor + 12)[0]
            return f'{value >> 16}.{(value >> 8) & 0xFF}'
        if cmd == 0x24 and cursor + 12 <= len(data):
            value = struct.unpack_from('<I', data, cursor + 8)[0]
            return f'{value >> 16}.{(value >> 8) & 0xFF}'
        if size < 8:
            return None
        cursor += size
    return None
