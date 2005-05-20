module bfos.c.bfos;

struct ThreadNum {
	uint pid;
	uint tid;
};

struct mimetype_t {
	uint mclass;
	uint mtype;
};

alias uint lock;

alias ThreadNum thread_num;
extern(C) {alias static void* (*thread_func)(void *);}

alias int off_t;

extern(C)
{
	int __errno;
	void *virt_alloc(uint size);
	void virt_free(void *p, uint size);
	void send_ipc(thread_num to, uint code, void * data, size_t size,
	void * shared_data, size_t shared_size);
	void receive_ipc(thread_num * from, uint * code, void * data, size_t size,
	void * shared_data, size_t shared_size);
	void receive_ipc_from(thread_num from, uint * code, void * data, size_t size,
        void * shared_data, size_t shared_size);
	void set_ipc_name(char * name);
	thread_num find_ipc_name(char * name);
	void grab_lock(lock * l);
	void release_lock(lock * l);
	uint create_thread(thread_func func, size_t stack_size, char * format, ...);
	void exit_thread();
	thread_num who_am_i();
	ulong time(ulong *timer);
} 
