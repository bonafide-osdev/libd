/**
 * Threads for BFOS: the part of core.thread that druntime has for each system.
 *
 * This is ours, not druntime's (whose osthread.d is for Windows and POSIX): it
 * has what the rest of druntime uses from that one, with the same names.
 *
 * There's only the main thread so far. A new one would need its own
 * thread-local variables (the compiler finds them with gs, which the kernels
 * don't set for each thread) and a way to pause it while the garbage collector
 * looks at its stack (thread_pause doesn't work yet). So Thread has no start(),
 * and a program that tries to use it doesn't compile.
 */
module core.thread.osthread;

import core.thread.context;
import core.thread.threadbase;
import core.thread.types;

import os = core.sys.bfos.os;

private extern (C) void* _d_eh_swapContext(void* newContext) nothrow @nogc; // (gcc.deh)

class Thread : ThreadBase
{
    package this(size_t sz = 0) @safe pure nothrow @nogc
    {
        super(sz);
    }

    ~this() nothrow @nogc
    {
        destructBeforeDtor();
    }

    static Thread getThis() @trusted nothrow @nogc
    {
        return cast(Thread) cast(void*) ThreadBase.getThis();
    }

    /// Only the main thread exists, and it would be waiting for itself
    override final Throwable join(bool rethrow = true)
    {
        assert(0, "There aren't any other threads to join");
    }

    /// The registers are on the stack when it's scanned (callWithStackShell)
    override final void[] savedRegisters() nothrow @nogc
    {
        return null;
    }

    static void yield() @nogc nothrow
    {
        os.yield();
    }
}

private extern (D):

void thread_yield() @nogc nothrow
{
    os.yield();
}

void* swapContext(void* newContext) nothrow @nogc
{
    return _d_eh_swapContext(newContext);
}

void* getStackBottom() nothrow @nogc
{
    return os.tos_addr;
}

pragma(inline, false) void* getStackTop() nothrow @nogc
{
    import gcc.builtins : __builtin_frame_address;
    return __builtin_frame_address(0);
}

ThreadBase attachThread(ThreadBase t) @nogc nothrow
{
    assert(t.m_curr is &t.m_main);
    t.m_addr = os.thread_selfid().id;
    t.m_main.bstack = getStackBottom();
    t.m_main.tstack = t.m_main.bstack;
    t.m_isDaemon = true;
    t.tlsRTdataInit();
    ThreadBase.setThis(t);
    ThreadBase.add(t, false);
    ThreadBase.add(&t.m_main);
    return t;
}

/// Call fn with the registers that a function saves on the stack, so that
/// they're scanned with it
package void callWithStackShell(scope callWithStackShellDg fn) nothrow
{
    version (X86_64)
    {
        void*[6] regs = void;
        asm pure nothrow @nogc
        {
            "movq %%rbx, %0" : "=m" (regs[0]);
            "movq %%rbp, %0" : "=m" (regs[1]);
            "movq %%r12, %0" : "=m" (regs[2]);
            "movq %%r13, %0" : "=m" (regs[3]);
            "movq %%r14, %0" : "=m" (regs[4]);
            "movq %%r15, %0" : "=m" (regs[5]);
        }
    }
    else
    {
        void*[4] regs = void;
        asm pure nothrow @nogc
        {
            "movl %%ebx, %0" : "=m" (regs[0]);
            "movl %%esi, %0" : "=m" (regs[1]);
            "movl %%edi, %0" : "=m" (regs[2]);
            "movl %%ebp, %0" : "=m" (regs[3]);
        }
    }
    fn(&regs[0]);
}

void resume(ThreadBase t) nothrow @nogc
{
    // (only the main thread, which is this one)
}

align(__traits(classInstanceAlignment, Thread))
__gshared void[__traits(classInstanceSize, Thread)] _mainThreadStore;

extern (C):

/// Start and stop the thread code (rt.dmain2)
public void thread_init() @nogc nothrow
{
    initLowlevelThreads();
    ThreadBase.initLocks();
    _mainThreadStore[] = __traits(initSymbol, Thread)[];
    ThreadBase.sm_main = attachThread((cast(Thread) _mainThreadStore.ptr).__ctor());
}

/// ditto
public void thread_term() @nogc nothrow
{
    thread_term_tpl!(Thread)(_mainThreadStore);
}

public Thread thread_attachThis()
{
    return thread_attachThis_tpl!Thread();
}

/// Pause every other thread (there aren't any)
public void thread_suspendAll() nothrow
{
    ++suspendDepth;
}

public void thread_preStopTheWorld() nothrow
{
    ThreadBase.slock.lock_nothrow();
}
