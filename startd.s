global entry
extern _Dmain

; lib's start code calls entry: run the D program's main
entry:
	call _Dmain
	ret
