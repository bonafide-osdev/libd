module bfos.c.bfos;

extern(C)
{
void *virt_alloc(uint size);
void virt_free(void *p, uint size);

} 
