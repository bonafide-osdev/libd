/**
 * Where a BFOS program's modules and data are: the part of gcc.sections that
 * druntime has for each kind of system.
 *
 * This is ours, not GCC's: it has what the rest of druntime uses from the
 * others (elf.d, pecoff.d), with the same names. A program is one ELF file with
 * no shared libraries, so there's only ever one "DSO", and the link script says
 * where its data is.
 */
module gcc.sections.bfos;

import rt.minfo : ModuleGroup;

/// From the link script (libc's elf.ld)
private extern (C) extern __gshared
{
    ubyte start_of_data, end_of_data, start_of_bss, end_of_bss;
    ubyte start_of_eh_frame;
}

/// From libgcc: tell it where the unwind tables are, which gcc's own startup
/// files (crtbegin.o) would do. ob is somewhere for it to keep that
private extern (C) void __register_frame_info(const void* begin, void* ob) nothrow @nogc;
private __gshared void*[8] _frameInfo; // (its struct object: 6 words)

alias SectionGroup = DSO;

struct DSO
{
    static int opApply(scope int delegate(ref DSO) dg)
    {
        return dg(_program);
    }

    static int opApplyReverse(scope int delegate(ref DSO) dg)
    {
        return dg(_program);
    }

    @property immutable(ModuleInfo*)[] modules() const nothrow @nogc
    {
        return _moduleGroup.modules;
    }

    @property ref inout(ModuleGroup) moduleGroup() inout return nothrow @nogc
    {
        return _moduleGroup;
    }

    /// What the garbage collector looks in for pointers, besides the stack
    @property inout(void[])[] gcRanges() inout return nothrow @nogc
    {
        return _gcRanges[];
    }

private:
    ModuleGroup _moduleGroup;
    void[][2] _gcRanges;
}

private __gshared DSO _program;

/// Called before the garbage collector starts
void initSections() nothrow @nogc
{
    __register_frame_info(&start_of_eh_frame, _frameInfo.ptr);
    _program._gcRanges[0] = (cast(void*) &start_of_data)[0 .. &end_of_data - &start_of_data];
    _program._gcRanges[1] = (cast(void*) &start_of_bss)[0 .. &end_of_bss - &start_of_bss];
}

/// Called after it ends
void finiSections() nothrow @nogc
{
}

alias ScanDG = void delegate(void* pbeg, void* pend) nothrow;

/// There aren't any thread-local variables (the link script checks that)
void* initTLSRanges() nothrow @nogc
{
    return null;
}

/// ditto
void finiTLSRanges(void*) nothrow @nogc
{
}

/// ditto
void scanTLSRanges(void*, scope ScanDG) nothrow
{
}

/// What gdc passes to _d_dso_registry
private struct CompilerDSOData
{
    size_t _version;
    void** _slot;
    immutable(ModuleInfo*)* _minfo_beg, _minfo_end;
}

/// Each D object file has a constructor and a destructor that call this. Only
/// the first of them does it, with the list of all of the program's modules
extern (C) void _d_dso_registry(CompilerDSOData* data) nothrow @nogc
{
    if (*data._slot is null)
    {
        *data._slot = &_program;
        _program._moduleGroup = ModuleGroup(
            data._minfo_beg[0 .. data._minfo_end - data._minfo_beg]);
    }
    else
        *data._slot = null;
}
