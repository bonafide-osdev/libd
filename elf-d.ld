/* The link script for D programs: libc's elf.ld, with the tables that the D
   runtime needs (for exceptions and modules) */
ENTRY(start)

PHDRS
{
	headers PT_PHDR PHDRS ;
	text PT_LOAD FILEHDR PHDRS ;
	data PT_LOAD ;
	bss PT_LOAD FLAGS (0x200006) ;
}

SECTIONS
{
	/* The usual ELF address, as svn r688 got from ld's own script */
	. = 0x08048000 + SIZEOF_HEADERS;
	.text :
	{
		*(.text)
		*(.text.*)
		*(.gnu.linkonce.t.*)
	} :text

	.rodata :
	{
		*(.rodata)
		*(.rodata.*)
		*(.gnu.linkonce.r.*)

		/* Exceptions: how to undo each function's stack frame (it ends
		   with a 0), and who catches what */
		. = ALIGN(8);
		start_of_eh_frame = .;
		KEEP (*(.eh_frame))
		LONG(0)
		*(.gcc_except_table .gcc_except_table.*)
	}
	/* Code and data on separate pages, as loader makes all of a segment writable if any
	   of its pages has data in it */
	. = ALIGN(0x1000);
	/* The data and bss, for phobos's garbage collector (svn r643) */
	start_of_data = . ;
	.data :	
	{
		/* C++ constructors and destructors: lib's cstart.c calls
		   them. Modern gcc puts them in .init_array and
		   .fini_array, older ones in .ctors and .dtors */
		. = ALIGN(8);
		__CTOR_LIST__ = .; *(.init_array*) *(.ctors*) __CTOR_END__ = .;
		__DTOR_LIST__ = .; *(.fini_array*) *(.dtors*) __DTOR_END__ = .;
		*(.data)
		*(.data.*)
		*(.gnu.linkonce.d.*)
		/* A pointer to each D module's details */
		. = ALIGN(4);
		__start_minfo = .;
		KEEP (*(minfo))
		__stop_minfo = .;
	} :data
	/* Before edata: start.s clears from it to the end of its page */
	.jcr : { KEEP (*(.jcr)) }
	.got :
	{
		*(.got.plt*)
		*(.got*)
	}
	edata = . ;
	end_of_data = . ;

	/* On a page of its own: loader maps each segment's pages */
	. = ALIGN(0x1000);
	start_of_bss = . ;
	.bss :
	{
		*(.bss)
		*(.bss.*)
		*(COMMON)
	} :bss
	end_of_bss = . ;
	end = . ;

	/* Nothing sets up thread-local variables, which D's are unless they're
	   shared, __gshared or immutable */
	.tdata : { *(.tdata .tdata.* .tbss .tbss.*) }
	ASSERT(SIZEOF(.tdata) == 0, "error: thread-local variables (make them __gshared)")
	/DISCARD/ : { *(.comment) *(.note*) }
}
