; CS3140 Assignment 3
; File name: assign3.asm
; Jonathan Goohs
;
; Program description:
; This program implements barebones Unix cat utility command, with a modification of functionality to copy all input from stdin to stdout and convert any lower-case letters to uppercase and vice versa.
;
; Assebly instructions:
; nasm -f elf64 assign3.asm -o assign3.o
;
; Linking instructions:
; ld assign3.o -o assign3
; 
; Run instruction:
; assign3 with no command line arguments required.

bits64

;linux sys calls results returned in rax, results <0 indicates error
;arg1 -> rdi, arg2 -> rsi, arg3 -> rdx, systcall num -> rax and return -> rax

;Constants
%define SYS_READ  0
%define SYS_WRITE 1
%define SYS_EXIT  60
%define STDIN	  0
%define STDOUT    1
%define CASE_DIFF 32

global _start

section .text

_start:

read_loop:
    ;read(STDIN,charbuf,1)
    ;want to load rax/rdi/rsi then syscall

    mov rax, SYS_READ
    mov rdi, STDIN
    mov rsi, charbuf
    mov rdx, 1
    syscall
    
    cmp    rax, 1
    jne    exit_clean

    mov    al, byte [charbuf]
    ;loads input byte for testing  


    ;lowercase testing

    cmp    al, 'a'
    jl     check_upper  ;lower bound for lowercase letters
    cmp    al, 'z'
    jg     check_upper

    ;otherwise is lower so to convert we subtract 32
    sub    al, CASE_DIFF
    ;then need to store modified byte back into charbuf before writing it.
    mov    byte [charbuf], al
    jmp    write_byte

check_upper:
    ;uppercase testing portion logic
    cmp    al, 'A'
    jl     write_byte
    cmp    al, 'Z'
    jg     write_byte

    add    al, CASE_DIFF
    mov    byte [charbuf], al

write_byte:
    ; write(STDOUT, charbuf, 1)

    mov    rax, SYS_WRITE
    mov    rdi, STDOUT
    mov    rsi, charbuf
    mov    rdx, 1
    syscall

    jmp read_loop

exit_clean:
    ;exits the program gracefully when EOF on stdin is detected.    
    
    mov    rax, SYS_EXIT
    mov    rdi, 0
    syscall

section .bss

charbuf resb 1

