	ifndef	??version
?debug	macro
	endm
	endif
	?debug	S "ovf.c"
_TEXT	segment	byte public 'CODE'
DGROUP	group	_DATA,_BSS
	assume	cs:_TEXT,ds:DGROUP,ss:DGROUP
_TEXT	ends
_DATA	segment word public 'DATA'
d@	label	byte
d@w	label	word
_DATA	ends
_BSS	segment word public 'BSS'
b@	label	byte
b@w	label	word
	?debug	C E99098845D056F76662E63
	?debug	C E900101D1112633A5C696E636C7564655C737464696F2E68
	?debug	C E900101D1113633A5C696E636C7564655C7374646172672E68
	?debug	C E900101D1112633A5C696E636C7564655C636F6E696F2E68
	?debug	C E900101D1110633A5C696E636C7564655C646F732E68
_BSS	ends
_DATA	segment word public 'DATA'
_caught	label	word
	dw	0
_flags	label	word
	dw	0
_result	label	word
	dw	0
_DATA	ends
_TEXT	segment	byte public 'CODE'
;	?debug	L 29
_handler	proc	far
	push	ax
	push	bx
	push	cx
	push	dx
	push	es
	push	ds
	push	si
	push	di
	push	bp
	mov	bp,DGROUP
	mov	ds,bp
;	?debug	L 31
	mov	word ptr DGROUP:_caught,1
;	?debug	L 32
	mov	ax,offset DGROUP:s@
	push	ax
	call	near ptr _cprintf
	pop	cx
@1:
;	?debug	L 33
	pop	bp
	pop	di
	pop	si
	pop	ds
	pop	es
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	iret	
_handler	endp
;	?debug	L 35
_main	proc	near
	push	bp
	mov	bp,sp
	sub	sp,12
;	?debug	L 39
	call	near ptr _clrscr
;	?debug	L 40
	mov	ax,offset DGROUP:s@+53
	push	ax
	call	near ptr _cprintf
	pop	cx
;	?debug	L 41
	mov	ax,offset DGROUP:s@+81
	push	ax
	call	near ptr _cprintf
	pop	cx
;	?debug	L 44
	mov	ax,4
	push	ax
	call	near ptr _getvect
	pop	cx
	mov	word ptr [bp-2],dx
	mov	word ptr [bp-4],ax
;	?debug	L 45
	push	cs
	mov	ax,offset _handler
	push	ax
	mov	ax,4
	push	ax
	call	near ptr _setvect
	add	sp,6
;	?debug	L 46
	push	word ptr [bp-2]
	push	word ptr [bp-4]
	mov	ax,offset DGROUP:s@+120
	push	ax
	call	near ptr _cprintf
	add	sp,6
;	?debug	L 47
	push	cs
	mov	ax,offset _handler
	push	ax
	mov	ax,offset DGROUP:s@+145
	push	ax
	call	near ptr _cprintf
	add	sp,6
;	?debug	L 51
	mov	word ptr [bp-10],0
	mov	word ptr [bp-12],16
;	?debug	L 52
	les	bx,dword ptr [bp-4]
	mov	word ptr [bp-6],es
	mov	word ptr [bp-8],bx
;	?debug	L 53
	les	bx,dword ptr [bp-12]
	push	word ptr es:[bx]
	les	bx,dword ptr [bp-12]
	push	word ptr es:[bx+2]
	mov	ax,offset DGROUP:s@+170
	push	ax
	call	near ptr _cprintf
	add	sp,6
;	?debug	L 54
;	?debug	L 55
	les	bx,dword ptr [bp-8]
	mov	al,byte ptr es:[bx+3]
	mov	ah,0
	push	ax
	les	bx,dword ptr [bp-8]
	mov	al,byte ptr es:[bx+2]
	mov	ah,0
	push	ax
	les	bx,dword ptr [bp-8]
	mov	al,byte ptr es:[bx+1]
	mov	ah,0
	push	ax
	les	bx,dword ptr [bp-8]
	mov	al,byte ptr es:[bx]
	mov	ah,0
	push	ax
	mov	ax,offset DGROUP:s@+202
	push	ax
	call	near ptr _cprintf
	add	sp,10
;	?debug	L 58
	mov	ax,offset DGROUP:s@+243
	push	ax
	call	near ptr _cprintf
	pop	cx
;	?debug	L 61
 	mov	 ax, 30000
;	?debug	L 62
 	add	 ax, 30000
;	?debug	L 63
 	mov	 DGROUP:_result, ax
;	?debug	L 64
 	pushf	
;	?debug	L 65
 	pop	 ax
;	?debug	L 66
 	mov	 DGROUP:_flags, ax
;	?debug	L 67
 	into	
;	?debug	L 69
	push	word ptr DGROUP:_result
	push	word ptr DGROUP:_result
	mov	ax,offset DGROUP:s@+297
	push	ax
	call	near ptr _cprintf
	add	sp,6
;	?debug	L 70
;	?debug	L 75
	test	word ptr DGROUP:_flags,64
	je	@6
	mov	ax,1
	jmp	short @5
@6:
	xor	ax,ax
@5:
	push	ax
	test	word ptr DGROUP:_flags,128
	je	@8
	mov	ax,1
	jmp	short @7
@8:
	xor	ax,ax
@7:
	push	ax
	test	word ptr DGROUP:_flags,2048
	je	@10
	mov	ax,1
	jmp	short @9
@10:
	xor	ax,ax
@9:
	push	ax
	test	word ptr DGROUP:_flags,1
	je	@12
	mov	ax,1
	jmp	short @11
@12:
	xor	ax,ax
@11:
	push	ax
	push	word ptr DGROUP:_flags
	mov	ax,offset DGROUP:s@+323
	push	ax
	call	near ptr _cprintf
	add	sp,12
;	?debug	L 77
	cmp	word ptr DGROUP:_caught,0
	je	@3
;	?debug	L 78
	push	word ptr DGROUP:_result
	mov	ax,offset DGROUP:s@+371
	push	ax
	call	near ptr _cprintf
	pop	cx
	pop	cx
;	?debug	L 78
	jmp	short @4
@3:
;	?debug	L 80
	mov	ax,offset DGROUP:s@+421
	push	ax
	call	near ptr _cprintf
	pop	cx
@4:
;	?debug	L 83
	push	word ptr [bp-2]
	push	word ptr [bp-4]
	mov	ax,4
	push	ax
	call	near ptr _setvect
	add	sp,6
;	?debug	L 84
	mov	ax,offset DGROUP:s@+458
	push	ax
	call	near ptr _cprintf
	pop	cx
;	?debug	L 85
	call	near ptr _getch
;	?debug	L 86
	xor	ax,ax
	jmp	short @2
@2:
;	?debug	L 87
	mov	sp,bp
	pop	bp
	ret	
_main	endp
_TEXT	ends
	?debug	C E9
_DATA	segment word public 'DATA'
s@	label	byte
	db	13
	db	10
	db	91
	db	73
	db	78
	db	84
	db	32
	db	52
	db	93
	db	32
	db	111
	db	118
	db	101
	db	114
	db	102
	db	108
	db	111
	db	119
	db	32
	db	99
	db	97
	db	117
	db	103
	db	104
	db	116
	db	32
	db	98
	db	121
	db	32
	db	109
	db	121
	db	32
	db	104
	db	97
	db	110
	db	100
	db	108
	db	101
	db	114
	db	32
	db	40
	db	79
	db	70
	db	32
	db	119
	db	97
	db	115
	db	32
	db	49
	db	41
	db	13
	db	10
	db	0
	db	73
	db	78
	db	84
	db	32
	db	52
	db	32
	db	40
	db	73
	db	78
	db	84
	db	79
	db	41
	db	32
	db	104
	db	97
	db	110
	db	100
	db	108
	db	101
	db	114
	db	32
	db	100
	db	101
	db	109
	db	111
	db	13
	db	10
	db	0
	db	61
	db	61
	db	61
	db	61
	db	61
	db	61
	db	61
	db	61
	db	61
	db	61
	db	61
	db	61
	db	61
	db	61
	db	61
	db	61
	db	61
	db	61
	db	61
	db	61
	db	61
	db	61
	db	61
	db	61
	db	61
	db	61
	db	61
	db	61
	db	61
	db	61
	db	61
	db	61
	db	61
	db	61
	db	61
	db	61
	db	13
	db	10
	db	0
	db	111
	db	108
	db	100
	db	32
	db	73
	db	78
	db	84
	db	32
	db	52
	db	32
	db	118
	db	101
	db	99
	db	116
	db	111
	db	114
	db	32
	db	58
	db	32
	db	37
	db	70
	db	112
	db	13
	db	10
	db	0
	db	110
	db	101
	db	119
	db	32
	db	73
	db	78
	db	84
	db	32
	db	52
	db	32
	db	118
	db	101
	db	99
	db	116
	db	111
	db	114
	db	32
	db	58
	db	32
	db	37
	db	70
	db	112
	db	13
	db	10
	db	0
	db	73
	db	86
	db	84
	db	91
	db	52
	db	93
	db	32
	db	48
	db	48
	db	48
	db	48
	db	58
	db	48
	db	48
	db	49
	db	48
	db	32
	db	45
	db	62
	db	32
	db	37
	db	48
	db	52
	db	88
	db	58
	db	37
	db	48
	db	52
	db	88
	db	13
	db	10
	db	0
	db	111
	db	108
	db	100
	db	32
	db	104
	db	97
	db	110
	db	100
	db	108
	db	101
	db	114
	db	32
	db	98
	db	121
	db	116
	db	101
	db	115
	db	58
	db	32
	db	37
	db	48
	db	50
	db	88
	db	32
	db	37
	db	48
	db	50
	db	88
	db	32
	db	37
	db	48
	db	50
	db	88
	db	32
	db	37
	db	48
	db	50
	db	88
	db	13
	db	10
	db	0
	db	13
	db	10
	db	99
	db	111
	db	109
	db	112
	db	117
	db	116
	db	101
	db	32
	db	51
	db	48
	db	48
	db	48
	db	48
	db	32
	db	43
	db	32
	db	51
	db	48
	db	48
	db	48
	db	48
	db	32
	db	40
	db	115
	db	105
	db	103
	db	110
	db	101
	db	100
	db	32
	db	49
	db	54
	db	45
	db	98
	db	105
	db	116
	db	41
	db	44
	db	32
	db	116
	db	104
	db	101
	db	110
	db	32
	db	73
	db	78
	db	84
	db	79
	db	58
	db	13
	db	10
	db	0
	db	32
	db	32
	db	114
	db	101
	db	115
	db	117
	db	108
	db	116
	db	32
	db	61
	db	32
	db	37
	db	100
	db	32
	db	32
	db	40
	db	48
	db	120
	db	37
	db	48
	db	52
	db	88
	db	41
	db	13
	db	10
	db	0
	db	32
	db	32
	db	70
	db	76
	db	65
	db	71
	db	83
	db	32
	db	32
	db	61
	db	32
	db	48
	db	120
	db	37
	db	48
	db	52
	db	88
	db	32
	db	32
	db	67
	db	70
	db	61
	db	37
	db	100
	db	32
	db	32
	db	79
	db	70
	db	61
	db	37
	db	100
	db	32
	db	32
	db	83
	db	70
	db	61
	db	37
	db	100
	db	32
	db	32
	db	90
	db	70
	db	61
	db	37
	db	100
	db	13
	db	10
	db	0
	db	98
	db	97
	db	99
	db	107
	db	32
	db	105
	db	110
	db	32
	db	109
	db	97
	db	105
	db	110
	db	58
	db	32
	db	104
	db	97
	db	110
	db	100
	db	108
	db	101
	db	114
	db	32
	db	114
	db	101
	db	116
	db	117
	db	114
	db	110
	db	101
	db	100
	db	44
	db	32
	db	114
	db	101
	db	115
	db	117
	db	108
	db	116
	db	32
	db	115
	db	116
	db	105
	db	108
	db	108
	db	32
	db	37
	db	100
	db	13
	db	10
	db	0
	db	98
	db	97
	db	99
	db	107
	db	32
	db	105
	db	110
	db	32
	db	109
	db	97
	db	105
	db	110
	db	58
	db	32
	db	104
	db	97
	db	110
	db	100
	db	108
	db	101
	db	114
	db	32
	db	100
	db	105
	db	100
	db	32
	db	78
	db	79
	db	84
	db	32
	db	114
	db	117
	db	110
	db	33
	db	13
	db	10
	db	0
	db	13
	db	10
	db	111
	db	108
	db	100
	db	32
	db	118
	db	101
	db	99
	db	116
	db	111
	db	114
	db	32
	db	114
	db	101
	db	115
	db	116
	db	111
	db	114
	db	101
	db	100
	db	46
	db	32
	db	112
	db	114
	db	101
	db	115
	db	115
	db	32
	db	97
	db	110
	db	121
	db	32
	db	107
	db	101
	db	121
	db	46
	db	46
	db	46
	db	13
	db	10
	db	0
_DATA	ends
_TEXT	segment	byte public 'CODE'
	extrn	_setvect:near
	extrn	_getvect:near
	extrn	_clrscr:near
	extrn	_cprintf:near
	extrn	_getch:near
_TEXT	ends
	public	_handler
	public	_result
	public	_caught
	public	_flags
	public	_main
	end
