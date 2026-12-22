#include "BSRebind.h"

#include <mach-o/dyld.h>
#include <mach-o/loader.h>
#include <mach-o/nlist.h>
#include <mach/mach.h>
#include <string.h>
#include <stdint.h>

static bool bs_protect(void *address, size_t size, vm_prot_t prot) {
    vm_address_t page = (vm_address_t)address & ~(vm_page_size - 1);
    vm_size_t span = ((vm_address_t)address + size - page + vm_page_size - 1) & ~(vm_page_size - 1);
    return vm_protect(mach_task_self(), page, span, false, prot) == KERN_SUCCESS;
}

static int bs_rebind_image(const struct mach_header_64 *header, intptr_t slide,
                           BSBinding *bindings, int count) {
    const struct load_command *command = (const void *)(header + 1);
    const struct symtab_command *symtab = NULL;
    const struct dysymtab_command *dysymtab = NULL;
    const struct segment_command_64 *linkedit = NULL;
    int patched = 0;

    for (uint32_t index = 0; index < header->ncmds; index++) {
        if (command->cmd == LC_SYMTAB) symtab = (const void *)command;
        if (command->cmd == LC_DYSYMTAB) dysymtab = (const void *)command;
        if (command->cmd == LC_SEGMENT_64) {
            const struct segment_command_64 *segment = (const void *)command;
            if (strcmp(segment->segname, SEG_LINKEDIT) == 0) linkedit = segment;
        }
        command = (const void *)((const uint8_t *)command + command->cmdsize);
    }
    if (!symtab || !dysymtab || !linkedit) return 0;

    const intptr_t base = (intptr_t)(linkedit->vmaddr - linkedit->fileoff) + slide;
    const struct nlist_64 *symbols = (const void *)(base + symtab->symoff);
    const char *strings = (const void *)(base + symtab->stroff);
    const void *indirect = (const void *)(base + dysymtab->indirectsymoff);

    command = (const void *)(header + 1);
    for (uint32_t index = 0; index < header->ncmds; index++) {
        if (command->cmd == LC_SEGMENT_64) {
            const struct segment_command_64 *segment = (const void *)command;
            const struct section_64 *sections = (const void *)(segment + 1);
            for (uint32_t s = 0; s < segment->nsects; s++) {
                const struct section_64 *sect = &sections[s];
                bool lazy = (sect->flags & SECTION_TYPE) == S_LAZY_SYMBOL_POINTERS;
                bool nonlazy = (sect->flags & SECTION_TYPE) == S_NON_LAZY_SYMBOL_POINTERS;
                if (!lazy && !nonlazy) continue;
                if (sect->reserved1 >= dysymtab->nindirectsyms) continue;

                void **slots = (void **)(sect->addr + slide);
                const uint32_t *indices = (const uint32_t *)indirect + sect->reserved1;
                size_t slot_count = sect->size / sizeof(void *);
                size_t available = dysymtab->nindirectsyms - sect->reserved1;
                if (slot_count > available) slot_count = available;

                if (!bs_protect(slots, sect->size, VM_PROT_READ | VM_PROT_WRITE | VM_PROT_COPY)) {
                    continue;
                }
                for (size_t slot = 0; slot < slot_count; slot++) {
                    uint32_t symbol_index = indices[slot];
                    if (symbol_index == INDIRECT_SYMBOL_LOCAL || symbol_index == INDIRECT_SYMBOL_ABS) {
                        continue;
                    }
                    const char *name = strings + symbols[symbol_index].n_un.n_strx;
                    for (int b = 0; b < count; b++) {
                        if (strcmp(name, bindings[b].symbol) != 0) continue;
                        if (bindings[b].original && !*bindings[b].original) {
                            *bindings[b].original = slots[slot];
                        }
                        slots[slot] = bindings[b].replacement;
                        patched++;
                    }
                }
                bs_protect(slots, sect->size, VM_PROT_READ);
            }
        }
        command = (const void *)((const uint8_t *)command + command->cmdsize);
    }
    return patched;
}

int bs_rebind_symbols(BSBinding *bindings, int count) {
    int total = 0;
    uint32_t images = _dyld_image_count();
    for (uint32_t index = 0; index < images; index++) {
        const struct mach_header *header = _dyld_get_image_header(index);
        if (!header || header->magic != MH_MAGIC_64) continue;
        if (header->filetype != MH_EXECUTE && header->filetype != MH_DYLIB &&
            header->filetype != MH_BUNDLE) {
            continue;
        }
        total += bs_rebind_image((const struct mach_header_64 *)header,
                                 _dyld_get_image_vmaddr_slide(index), bindings, count);
    }
    return total;
}
