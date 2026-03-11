bits 64             ; tell nasm we are 64 vice 32 bit

global _start       ; make _start symbol visible to linker

section	.text

_start:                     ; program entry point
    push    `rld\n`         ; build message
    mov     rdx, `Hello Wo`
    push    rdx		

    mov     rdx, 12         ; message length
    mov     rsi, rsp        ; pointer to message
    mov     rdi, 1          ; output to stdout

print:
    mov     rax, 1          ; system call number for write()
    syscall

done:
    mov     rdi, 0
    mov     rax, 60         ; exit
    syscall

