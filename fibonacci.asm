bits 64

global	_start

section	.text

_start:
    mov     rax,0       ; first number
    mov     rdx,1       ; second number
    mov     rcx,9       ; generate 10 numbers
                        ; 0,1,1,2,3,5,8,13,21,34,...
.loop:
    xadd    rax,rdx     ; rax=sum of two preceeding numbers
    loop    .loop

done:
    mov     eax,60      ; exit
    syscall

