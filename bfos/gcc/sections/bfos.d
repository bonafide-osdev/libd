/**
 * Where a BFOS program's modules and data are: the part of gcc.sections that
 * druntime has for each kind of system.
 *
 * This is ours, not GCC's: it has what the rest of druntime uses from the
 * others (elf.d, pecoff.d), with the same names. A "DSO" is the program, or a
 * shared library with D in it. Each has a constructor (crt/dso.c) that says
 * where its things are.
 */
module gcc.sections.bfos;

import rt.minfo : ModuleGroup;

/// What crt/dso.c says about each one
private struct DSOInfo
{
    immutable(ModuleInfo*)* startOfModules, endOfModules;
    void* startOfData, endOfData;
    void* startOfBss, endOfBss;
    const(void)* startOfEhFrame;
    void*[8] frameInfo; // for libgcc to keep things in (its struct object: 6 words)
}

/// From libgcc: tell it where the unwind tables are, which gcc's own startup
/// files (crtbegin.o) would do. ob is somewhere for it to keep that
private extern (C) void __register_frame_info(const void* begin, void* ob) nothrow @nogc;

alias SectionGroup = DSO;

struct DSO
{
    static int opApply(scope int delegate(ref DSO) dg)
    {
        foreach (ref dso; _dsos[0 .. _dsoCount])
        {
            if (auto res = dg(dso))
                return res;
        }
        return 0;
    }

    static int opApplyReverse(scope int delegate(ref DSO) dg)
    {
        foreach_reverse (ref dso; _dsos[0 .. _dsoCount])
        {
            if (auto res = dg(dso))
                return res;
        }
        return 0;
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

// (what a library needs is before it, and the program's last. loader's limit is 16)
private __gshared DSO[16] _dsos;
private __gshared size_t _dsoCount;

/// Each one's constructor calls this, before the runtime starts
extern (C) void _d_bfos_add_dso(DSOInfo* info) nothrow @nogc
{
    import core.stdc.stdlib : abort;

    if (_dsoCount == _dsos.length)
        abort();
    DSO* dso = &_dsos[_dsoCount++];
    dso._moduleGroup = ModuleGroup(info.startOfModules[0 .. info.endOfModules - info.startOfModules]);
    dso._gcRanges[0] = info.startOfData[0 .. info.endOfData - info.startOfData];
    dso._gcRanges[1] = info.startOfBss[0 .. info.endOfBss - info.startOfBss];
    __register_frame_info(info.startOfEhFrame, info.frameInfo.ptr);
}

/// Called before the garbage collector starts
void initSections() nothrow @nogc
{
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

/// gdc makes a constructor and a destructor that call this, to say where the
/// modules are. crt/dso.c has said that already, and where the data is too
extern (C) void _d_dso_registry(void*) nothrow @nogc
{
}
