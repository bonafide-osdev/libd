// SPDX-FileCopyrightText: 2026 Scott Parlane
// SPDX-License-Identifier: LGPL-3.0-only

/*
 * Every D program and shared library is linked with its own copy of this, which
 * tells the runtime where its modules and data are. (It's what gcc's crtbegin.o
 * does elsewhere.) The link scripts say where they are, and it's hidden, as
 * otherwise a library would find the program's.
 */

#pragma GCC visibility push(hidden)
extern const void *const __start_minfo[], *const __stop_minfo[];
extern char start_of_data[], end_of_data[], start_of_bss[], end_of_bss[];
extern const char start_of_eh_frame[];
#pragma GCC visibility pop

// (gcc.sections.bfos has this too)
struct dso_info {
	const void *const *start_of_modules, *const *end_of_modules;
	char *start_of_data, *end_of_data;
	char *start_of_bss, *end_of_bss;
	const char *start_of_eh_frame;
	void *frame_info[8]; // for libgcc: its struct object
};

void _d_bfos_add_dso(struct dso_info *info);

static void __attribute__((constructor)) add_dso(void)
{
	static struct dso_info info = {
		.start_of_modules = __start_minfo, .end_of_modules = __stop_minfo,
		.start_of_data = start_of_data, .end_of_data = end_of_data,
		.start_of_bss = start_of_bss, .end_of_bss = end_of_bss,
		.start_of_eh_frame = start_of_eh_frame,
	};
	_d_bfos_add_dso(&info);
}
