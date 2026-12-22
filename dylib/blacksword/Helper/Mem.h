#ifndef MEM_H
#define MEM_H

#include <substrate.h>
#include <mach-o/dyld.h>
#include <Foundation/Foundation.h>
#include <mach/mach.h>
#include <mach/mach_traps.h>
#include <CoreFoundation/CoreFoundation.h>
#include <string>

// ==================== ماكروهات ====================
#define timer(sec) dispatch_after(dispatch_time(DISPATCH_TIME_NOW, sec * NSEC_PER_SEC), dispatch_get_main_queue(), ^
#define HOOK(offset, ptr, orig) MSHookFunction((void *)getRealOffset(offset), (void *)ptr, (void **)&orig)
#define HOOK_NO_ORIG(offset, ptr) MSHookFunction((void *)getRealOffset(offset), (void *)ptr, NULL)

#define HOOKSYM(sym, ptr, org) MSHookFunction((void*)dlsym((void *)RTLD_DEFAULT, sym), (void *)ptr, (void **)&org)
#define HOOKSYM_NO_ORIG(sym, ptr)  MSHookFunction((void*)dlsym((void *)RTLD_DEFAULT, sym), (void *)ptr, NULL)
#define getSym(symName) dlsym((void *)RTLD_DEFAULT, symName)

#define UIColorFromHex(hexColor) [UIColor colorWithRed:((float)((hexColor & 0xFF0000) >> 16))/255.0 green:((float)((hexColor & 0xFF00) >> 8))/255.0 blue:((float)(hexColor & 0xFF))/255.0 alpha:1.0]

// ==================== دوال مساعدة ====================
inline bool getType(unsigned int data) {
    int a = data & 0xffff8000;
    int b = a + 0x00008000;
    int c = b & 0xffff7fff;
    return c;
}


// ==================== Struct MemoryFileInfo ====================
struct MemoryFileInfo {
    uint32_t index;
    const struct mach_header *header;
    const char *name;
    long long address;
};

// ==================== getMemoryFileInfo ====================
inline MemoryFileInfo getMemoryFileInfo(const std::string& fileName) {
    MemoryFileInfo _info = {0, nullptr, nullptr, 0};
    const uint32_t imageCount = _dyld_image_count();
    
    for (uint32_t i = 0; i < imageCount; i++) {
        const char *name = _dyld_get_image_name(i);
        if (!name) continue;
        
        std::string fullpath(name);
        if (fullpath.length() < fileName.length()) continue;
        if (fullpath.compare(fullpath.length() - fileName.length(), fileName.length(), fileName) != 0) continue;
        
        _info.index = i;
        _info.header = _dyld_get_image_header(i);
        _info.name = _dyld_get_image_name(i);
        _info.address = _dyld_get_image_vmaddr_slide(i);
        break;
    }
    return _info;
}

// ==================== getAbsoluteAddress ====================
inline uintptr_t getAbsoluteAddress(const char *fileName, uintptr_t address) {
    if (!fileName) {
        // Fallback: البحث عن التطبيق الرئيسي
        std::string applicationsPath = "/private/var/containers/Bundle/Application";
        for (uint32_t i = 0; i < _dyld_image_count(); i++) {
            const char *name = _dyld_get_image_name(i);
            if (!name) continue;
            if (strncmp(name, applicationsPath.c_str(), applicationsPath.size()) == 0) {
                return _dyld_get_image_vmaddr_slide(i) + address;
            }
        }
        return address;
    }
    
    MemoryFileInfo info = getMemoryFileInfo(fileName);
    if (info.address == 0) return address;
    return info.address + address;
}

// ==================== getRealOffset (محدث لـ OB53) ====================
inline uint64_t getRealOffset(uint64_t offset) {
    static uint64_t unityBase = 0;
    static bool checked = false;
    
    if (!checked) {
        // البحث عن UnityFramework أولاً (لـ OB53+)
        unityBase = getAbsoluteAddress("UnityFramework", 0);
        if (unityBase == 0) {
            // إذا مالقيناش UnityFramework، استعمل Main Executable (لـ OB52 وأقدم)
            unityBase = getAbsoluteAddress(NULL, 0);
        }
        checked = true;
    }
    
    return unityBase + offset;
}

// ==================== vm_write للذاكرة ====================
inline bool vm_unity(long long offset, unsigned int data) {
    const char *fileName = "UnityFramework";
    uintptr_t address = getAbsoluteAddress(fileName, offset);
    if (address == 0) return false;

    kern_return_t err;
    mach_port_t port = mach_task_self();
err = vm_protect(port, (mach_vm_address_t)address, sizeof(data), false, VM_PROT_READ | VM_PROT_WRITE | VM_PROT_COPY);
    if (err != KERN_SUCCESS) return false;

    if (getType(data)) {
        data = CFSwapInt32(data);
        err = vm_write(port, (mach_vm_address_t)address, (vm_offset_t)&data, sizeof(data));
    } else {
        data = (unsigned short)data;
        data = CFSwapInt16(data);
        err = vm_write(port, (mach_vm_address_t)address, (vm_offset_t)&data, sizeof(data));
    }

    if (err != KERN_SUCCESS) return false;

    err = vm_protect(port, (mach_vm_address_t)address, sizeof(data), false, VM_PROT_READ | VM_PROT_EXECUTE);
    return (err == KERN_SUCCESS);
}

inline bool vm_main(long long offset, unsigned int data) {
    const char *fileName = NULL;
    uintptr_t address = getAbsoluteAddress(fileName, offset);
    if (address == 0) return false;

    kern_return_t err;
    mach_port_t port = mach_task_self();

    err = vm_protect(port, (mach_vm_address_t)address, sizeof(data), false, VM_PROT_READ | VM_PROT_WRITE | VM_PROT_COPY);
    if (err != KERN_SUCCESS) return false;

    if (getType(data)) {
        data = CFSwapInt32(data);
        err = vm_write(port, (mach_vm_address_t)address, (vm_offset_t)&data, sizeof(data));
    } else {
        data = (unsigned short)data;
        data = CFSwapInt16(data);
        err = vm_write(port, (mach_vm_address_t)address, (vm_offset_t)&data, sizeof(data));
    }

    if (err != KERN_SUCCESS) return false;

    err = vm_protect(port, (mach_vm_address_t)address, sizeof(data), false, VM_PROT_READ | VM_PROT_EXECUTE);
    return (err == KERN_SUCCESS);
}

inline bool vm_anogs(long long offset, unsigned int data) {
    const char *fileName = "anogs";
    uintptr_t address = getAbsoluteAddress(fileName, offset);
    if (address == 0) return false;

    kern_return_t err;
    mach_port_t port = mach_task_self();

    err = vm_protect(port, (mach_vm_address_t)address, sizeof(data), false, VM_PROT_READ | VM_PROT_WRITE | VM_PROT_COPY);
    if (err != KERN_SUCCESS) return false;

    if (getType(data)) {
        data = CFSwapInt32(data);
        err = vm_write(port, (mach_vm_address_t)address, (vm_offset_t)&data, sizeof(data));
    } else {
        data = (unsigned short)data;
        data = CFSwapInt16(data);
        err = vm_write(port, (mach_vm_address_t)address, (vm_offset_t)&data, sizeof(data));
    }

    if (err != KERN_SUCCESS) return false;

    err = vm_protect(port, (mach_vm_address_t)address, sizeof(data), false, VM_PROT_READ | VM_PROT_EXECUTE);
    return (err == KERN_SUCCESS);
}

// ==================== دالة إضافية ذكية ====================
inline uintptr_t get_UnityBase() {
    static uintptr_t unityBase = 0;
    if (unityBase != 0) return unityBase;
    
    unityBase = getAbsoluteAddress("UnityFramework", 0);
    if (unityBase == 0) {
        unityBase = getAbsoluteAddress(NULL, 0);
    }
    return unityBase;
}

// ماكرو بديل (اختياري)
#define UNITY_OFFSET(offset) (get_UnityBase() + (offset))

#endif // MEM_H