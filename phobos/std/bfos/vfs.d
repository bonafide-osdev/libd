module bfos.vfs;

private import std.c.bfos.bfos;

struct vfs_object {
	uint vfs_id; // id assigned by VFS
	void *data; // data
	ulong data_offset; // where the data starts
	ulong data_length; // how much data we have
	ubyte mode; // file mode
};

extern (C){
	thread_num get_vfs();
	vfs_object* vfs_open( char* file, mimetype_t mimetype, ubyte mode );
	ulong vfs_get_file_size(vfs_object *vo);
	int vfs_read(vfs_object *vo, void *data, ulong data_offset, ulong data_length);
	void vfs_close(vfs_object *vo);
}
