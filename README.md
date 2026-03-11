# x86-64 Assembly Programming

x86-64 assembly language programs written for CS3140 (Low-Level Programming II) at the Naval Postgraduate School.

## Contents

| File | Description |
|------|-------------|
| `hello_world.asm` | Entry-point program using raw Linux syscalls |
| `fibonacci.asm` | Iterative Fibonacci sequence in pure assembly |
| `assign1.asm` | RC4 stream cipher — KSA and PRGA phases implemented in assembly |
| `assign2.asm` | Bubble sort on string arrays in pure assembly |
| `assign3.asm` | Unix `cat`-style utility with uppercase/lowercase conversion via syscalls |
| `assignment-4/assign4.asm` | C-compatible assembly library: `l_atoi`, `l_itoa`, `l_rand` |
| `assignment-4/main.c` | C driver that calls the assembly library |
| `assignment-4/start.asm` | Entry point and startup for the mixed C+ASM binary |

## Assignment 4 — Assembly Library

`assign4.asm` implements a library of C-callable functions in x86-64 assembly, following the System V AMD64 ABI calling convention (`rdi`, `rsi`, `rdx`, `rcx` for arguments).

Key functions (authored by J. Goohs):
- **`l_atoi`** — converts ASCII string to integer with sign handling
- **`l_itoa`** — converts integer to ASCII string
- **`l_rand`** — generates a random number by reading 4 bytes from `/dev/urandom` via raw `open`/`read`/`close` syscalls

Assignment 4 was a paired lab assignment; the string operation functions (`l_strlen`, `l_strcmp`, etc.) were written by a lab partner.

## Concepts Demonstrated

- x86-64 calling convention compliance (System V AMD64 ABI)
- Stack frame management with `push/pop rbp`
- Linux syscall interface (`sys_write`, `sys_read`, `sys_open`, `sys_exit`)
- Cryptographic algorithm (RC4) implemented at the instruction level
- Sorting algorithms and string manipulation without standard library

## Background

Naval Postgraduate School · CS3140 Low-Level Programming II · 2026
