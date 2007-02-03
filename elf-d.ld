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

	/* Code and data on separate pages (svn r662) */
	.rodata ALIGN(0x1000) :
	{
		*(.rodata)
		*(.rodata.*)
		*(.gnu.linkonce.r.*)

		/* Exceptions: how to undo each function's stack frame (it ends
		   with a 0), and who catches what */
		. = ALIGN(4);
		start_of_eh_frame = .;
		KEEP (*(.eh_frame))
		LONG(0)
		*(.gcc_except_table .gcc_except_table.*)
	}
	/* The data and bss, for phobos's garbage collector (svn r643) */
	start_of_data = . ;
	.data :	
	{
		/* C++ constructors and destructors: each list starts with its
		   length and ends with 0. Modern gcc puts them in .init_array and
		   .fini_array, older ones in .ctors and .dtors */
		__CTOR_LIST__ = .; LONG((__CTOR_END__ - __CTOR_LIST__) / 4 - 2) *(.init_array*) *(.ctors*) LONG(0) __CTOR_END__ = .;
		__DTOR_LIST__ = .; LONG((__DTOR_END__ - __DTOR_LIST__) / 4 - 2) *(.fini_array*) *(.dtors*) LONG(0) __DTOR_END__ = .;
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
