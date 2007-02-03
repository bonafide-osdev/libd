/**
 * The mutex that druntime's own ones (core.sync.mutex, rt.monitor_) are made
 * from. This is ours, not druntime's.
 *
 * A thread can lock one that it already has, as D's synchronized needs. libc's
 * pthread mutexes don't allow that, and its threads can't wait for each other,
 * so like those this gives up the processor until it gets the lock.
 */
module core.sys.bfos.mutex;

import core.atomic;

import core.sys.bfos.os : thread_selfid, yield;

struct RecursiveMutex
{
    private shared uint owner; // the thread's cap (0 is never one)
    private uint count;

nothrow @nogc:

    bool tryLock()
    {
        const self = thread_selfid().id;
        if (atomicLoad!(MemoryOrder.raw)(owner) != self && !cas(&owner, 0u, self))
            return false;
        ++count;
        return true;
    }

    void lock()
    {
        while (!tryLock())
            yield();
    }

    void unlock()
    {
        assert(atomicLoad!(MemoryOrder.raw)(owner) == thread_selfid().id && count > 0);
        if (--count == 0)
            atomicStore!(MemoryOrder.rel)(owner, 0u);
    }
}
