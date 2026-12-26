/* The link script for D programs and libraries that use shared libraries: it's
   elf-d.ld with what loader needs, as libc's elf-shared.ld is elf.ld with that.
   (A library is at 0: ld's -Ttext-segment) */
ENTRY(start)

PHDRS
{
	headers PT_PHDR PHDRS ;
	text PT_LOAD FILEHDR PHDRS ;
	data PT_LOAD ;
	bss PT_LOAD FLAGS (0x200006) ;
	dynamic PT_DYNAMIC ;
}

SECTIONS
{
	/* The usual ELF address, as svn r688 got from ld's own script */
	. = SEGMENT_START("text-segment", 0x08048000) + SIZEOF_HEADERS;
	.hash : { *(.hash) } :text
	.dynsym : { *(.dynsym) }
	.dynstr : { *(.dynstr) }
	/* (all of them but .rel.plt) */
	.rel.dyn : { *(.rel.[!p]*) }
	.rela.dyn : { *(.rela.[!p]*) }
	.rel.plt : { *(.rel.plt) }
	.rela.plt : { *(.rela.plt) }
	.plt : { *(.plt) *(.plt.*) }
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
	/* Constructors and destructors: cstart.c calls a program's, and loader
	   finds a library's by what these sections are called */
	.init_array ALIGN(8) :
	{
		PROVIDE_HIDDEN(__CTOR_LIST__ = .);
		KEEP (*(.init_array* .ctors*))
		PROVIDE_HIDDEN(__CTOR_END__ = .);
	} :data
	.fini_array ALIGN(8) :
	{
		PROVIDE_HIDDEN(__DTOR_LIST__ = .);
		KEEP (*(.fini_array* .dtors*))
		PROVIDE_HIDDEN(__DTOR_END__ = .);
	} :data
	.data :
	{
		*(.data)
		*(.data.*)
		*(.gnu.linkonce.d.*)
		/* A pointer to each D module's details */
		. = ALIGN(4);
		__start_minfo = .;
		KEEP (*(minfo))
		__stop_minfo = .;
	} :data
	.dynamic : { *(.dynamic) } :data :dynamic
	/* Before edata: start.s clears from it to the end of its page */
	.jcr : { KEEP (*(.jcr)) } :data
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
		*(.dynbss)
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
