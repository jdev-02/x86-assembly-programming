
bits 64
;Jonathan Goohs, CS3140 Low Level Programming Assignment 2

global _start

section .text

; do not rename or delete any of the labels in this program
_start:
        mov     edx, ARRAY_LEN - 1

outerloop:
        inc     dword [passes]
	mov 	esi, 0
	mov     ecx, 0
	

innerloop:
        mov     ax, [array + ecx]
        cmp     al, ah
        jge      next	;if we change this jg -> jge then that takes care of the spec for 
        xchg    al, ah
	inc 	dword [swaps]
        mov     [array + ecx], ax
	mov 	esi, 1 ;flag that we did a swap and therefore need to keep going

next:
        inc     ecx
        cmp     ecx, edx
        jl      innerloop

endinner:
	cmp	esi, 0   ;check if esi is 0
	je      done	 ;if 0 that means no swaps so we can jump to done   
	dec     edx
        jnz     outerloop
	

done:
	mov	ecx, 0
copyloop:
	mov 	al, [array + ecx]
	mov 	[output + ecx], al
	inc	ecx
	cmp 	ecx, ARRAY_LEN
	jl	copyloop	;if all the bytes arent copied loop back and move the next thing
        mov     edi, [passes]
        mov     eax, 60 	;chagne to load 32 bits
	
        syscall 

section .data
passes: dd 0
swaps: dd 0
;dd is doubleword or long, 4 bytes same as int/uint/long in c

; ------ DO NOT CHANGE ANYTHING BETWEEN HERE ----------
; This variable must remain named exactly 'array'
array: db 'Will you please sort this string for me?'
ARRAY_LEN equ $-array
pad: times (256 - ARRAY_LEN) db 0
; ------------------ AND HERE -------------------------

section .bss
output: resb 256 ;reserve 256 bytes 
