// There are no shared objects to walk: the unwinder in libgcc_eh calls this
int dl_iterate_phdr(void *callback, void *data);

int dl_iterate_phdr(void *callback, void *data)
{
	(void)callback;
	(void)data;
	return 0;
}
