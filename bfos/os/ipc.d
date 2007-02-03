/**
 * Sending messages to other programs (svn r1291's, from its lib/d/os). libc's
 * sys/os.h says more about how they work.
 */
module os.ipc;

public import core.sys.bfos.os : cap_id;

private extern (C) nothrow @nogc
{
    bool ipc_reply(cap_id cap, const void* message, size_t size, const cap_id* transfer, size_t transfer_max);
    size_t ipc_recv(cap_id* cap, void* message, size_t size, cap_id* transfer, size_t transfer_max, bool block);
    size_t ipc_send(cap_id cap, void* message, size_t size, cap_id* transfer, size_t transfer_max);
}

/// Gets messages from anyone
class IPCListener
{
    /// Wait for a message. Returns its size, and from is who sent it. caps gets
    /// those that came with it, and then 0s
    size_t recv(out cap_id from, void[] message, cap_id[] caps = null)
    {
        return ipc_recv(&from, message.ptr, message.length, caps.ptr, caps.length, true);
    }
}

/// Someone to talk to
class IPC
{
    private cap_id id;

    this(cap_id id)
    {
        this.id = id;
    }

    /// Our cap for them
    cap_id cap() const
    {
        return id;
    }

    /// Send a message, and caps (which aren't ours after that)
    bool send(const void[] message, const cap_id[] caps = null)
    {
        return ipc_reply(id, message.ptr, message.length, caps.ptr, caps.length);
    }

    /// Wait for a message from them. Returns its size
    size_t recv(void[] message, cap_id[] caps = null)
    {
        return ipc_recv(&id, message.ptr, message.length, caps.ptr, caps.length, true);
    }

    /// Get a message from them, if there is one (0 if there isn't)
    size_t recvnb(void[] message, cap_id[] caps = null)
    {
        return ipc_recv(&id, message.ptr, message.length, caps.ptr, caps.length, false);
    }

    /// Send a message, and wait for the answer, which goes in its place.
    /// Returns the answer's size
    size_t sendrecv(void[] message, cap_id[] caps = null)
    {
        return ipc_send(id, message.ptr, message.length, caps.ptr, caps.length);
    }
}
