; CS3140 - Assignment 4
; assign4.asm
; Raajpaal S. Gohlwar (Capt - USMC)
; Jonathan Goohs (LT - USN)
;
; Program Description:
;
; Assembling Instructions:
;   nasm -f elf64 start.asm
;   nasm -f elf64 assign4.asm
; Linking Instruction: gcc -no-pie -o assign4 -m64 main.c assign4.o start.o -nostdlib -nodefaultlibs -fno-nuiltin -nostartfiles
; Running Instruction: ./assign4
;
; Attribution: Jonathan Goohs worked on l_open, l_close partially, whilst focusing on l_atoi, l_itoa, and l_rand. 
;Raaj worked on l_strlen, l_strcmp, l_gets, l_puts, l_write, l_open, l_close, and l_exit.
;
; References: https://web.stanford.edu/class/cs107/resources/x86-64-reference.pdf

bits 64

global l_strlen
global l_strcmp
global l_gets
global l_puts
global l_write
global l_open
global l_close
global l_atoi
global l_itoa
global l_rand
global l_exit


section .text

;-------------------------------------------------------------------------------
; int l_strlen(char *str)
;
; Function Description: 
;   Returns the length of the null terminated string, str.
; Argument(s):
;   1. char *str in $RDI
; Return Value(s):
;   - The length of the input string in $RAX 
;-------------------------------------------------------------------------------
l_strlen: 
    push    rbp                     ; save old call frame
    mov     rbp, rsp                ; initialize new call frame
    xor     rax, rax                ; initialize counter

.loop:
    cmp     byte [rdi + rax], 0     ; compare index[rax] with '\0'
    je      .done                   ; finish loop if at end of string
    inc     rax                     ; increment rax loop counter
    jmp     .loop                   ; repeat loop

.done:
    mov     rsp, rbp                ; restore stack pointer from call frame
    pop     rbp                     ; restore caller's base pointer
    ret                             ; return

;-------------------------------------------------------------------------------
; int l_strcmp(char *str1, char *str2)
;
; Function Description:
;   Compares two strings (str1 and str2) and returns 0 if they are equal and 1
;   if they are not.
; Argument(s):
;   1. char *str1 in $RDI
;   2. char *str2 in $RSI
; Return Value(s):
;   - 0: str1 and str2 are equal
;   - 1: str1 and str2 are not equal
;-------------------------------------------------------------------------------
l_strcmp:
    push    rbp                     ; save old call frame
    mov     rbp, rsp                ; initialize new call frame
    xor     rcx, rcx                ; counter register

.loop:
    mov     r8b, byte [rdi + rcx]   ; load first char of rdi
    mov     r9b, byte [rsi + rcx]   ; load first char of rsi
    cmp     r8b, r9b                ; compare both chars for equivalence
    jne     .diff                   ; jump to .diff if they are different
    or      r8b, r9b                ; check to see if we are at '\0'
    jz      .same                   ; jump to .same if we are at '\0'
    inc     rcx                     ; increment counter
    jmp    .loop                    ; repeat loop

.diff:
    mov     rax, 1                  ; load return value of 1 -> not equal
    mov     rsp, rbp
    pop     rbp
    ret                             ; return

.same:
    xor     rax, rax                ; load return value of 0 -> equal
    mov     rsp, rbp                ; restore stack pointer from call frame
    pop     rbp                     ; restore caller's base pointer
    ret                             ; return

;-------------------------------------------------------------------------------
; int l_gets(int fd, char *buf, int len)
;
; Function Description:
;   Reads len - 1 bytes from file descriptor fd, placing them into buffer buf.
;   Returns the total number of bytes read, places a null terminator after the
;   last character read (not included in the count returned).
; Argument(s):
;   1. int fd in $RDI
;   2. char *buf in $RSI
;   3. int len in $RDX
; Return Value(s):
;   - The number of bytes read (may be <= 0 if end of file is reached or an
;   error occurs)
;-------------------------------------------------------------------------------
l_gets: 
    push    rbp                     ; save old call frame
    mov     rbp, rsp                ; initialize new call frame
    mov     r8, rdx                 ; save rdx since syscall needs it
    xor     r9, r9                  ; initialize counter
    mov     r10, rsi                ; move char *buf
    cmp     rdx, 1                  ; check if len == 0 or len == 1
    jg      .loop                   ; start loop if len > 1
    je      .done                   ; exit if len == 1 (need to add '\n')
    mov     rax, r9                 ; exit if len == 0 (do not add '\n')
    mov     rsp, rbp                ; restore stack pointer from call frame
    pop     rbp                     ; restore caller's base pointer
    ret                             ; return

.loop:
    lea     rsi, [r10 + r9]         ; char *buf
    mov     rdx, 1                  ; size_t len
    mov     rax, 0                  ; load syscall number to read
    syscall                         ; call read
    cmp     rax, 1                  ; check read() return value
    jne     .done                   ; exit on eof or error
    inc     r9                      ; increment counter on successful read
    cmp     byte [rsi], 0x0A        ; check if byte read is new line char
    je      .done                   ; jump to .done 
    dec     r8                      ; decrement len
    cmp     r8, 1                   ; check len (read max of len-1)
    je      .done                   ; jump to .done
    jmp     .loop                   ; repeat loop

.done:
    mov     byte [r10 + r9], 0x00   ; place null terminator at end of string
    mov     rax, r9
    mov     rsp, rbp                ; restore stack pointer from call frame
    pop     rbp                     ; restore caller's base pointer
    ret                             ; return

;-------------------------------------------------------------------------------
; void l_puts(const char *buf)
;
; Function Description:
;   Writes the contents of the null terminated string buf to stdout. If the
;   length of the string is 0, no bytes are written.
; Argument(s):
;   1. const char *buf in $RDI
; Return Value(s):
;   - None
;-------------------------------------------------------------------------------
l_puts: 
    push    rbp                     ; save old call frame
    mov     rbp, rsp                ; initialize new call frame
    mov     r8, rdi                 ; save rdi since syscall needs it
    xor     r9, r9                  ; intialize counter
    cmp     byte [r8], 0            ; check if string passed is of length 0 
    je      .done                   ; don't print anything, jump to done

.loop:
    cmp     byte [r8 + r9], 0       ; compare index[rax] with '\0'
    je      .write                  ; finish loop if at end of string
    inc     r9                      ; incremement loop counter
    jmp     .loop                   ; repeat loop

.write:
    mov     rdi, 1                  ; int fd
    mov     rsi, r8                 ; char *buf
    mov     rdx, r9                 ; size_t len
    mov     rax, 1                  ; load syscall number to write
    syscall

.done:
    mov     rsp, rbp                ; restore stack pointer from call frame
    pop     rbp                     ; restore caller's base pointer
    ret                             ; return

;-------------------------------------------------------------------------------
; int l_write(int fd, char *buf, int len, int *err)
;
; Function Description:
;   Writes len bytes from buffer buf to file descriptor fd.
; Argument(s):
;   1. int fd in $RDI
;   2. char *buf in $RSI
;   3. int len in $RDX
;   4. int *err in $RCX
; Return Value(s):
;   - The number of bytes actually written or -1 if an error occurs
;-------------------------------------------------------------------------------
l_write: 
    push    rbp                     ; save old call frame
    mov     rbp, rsp                ; initialize new call frame
    mov     r8, rcx                 ; preserve value of rcx
    mov     rax, 1                  ; load syscall number to write
    syscall                         ; execute write
    test    rax, rax                ; check return code from write
    js      .error
    mov     dword [r8], 0           ; *err = 0
    mov     rsp, rbp
    pop     rbp
    ret         

.error:
    neg     eax                     ; rax = errno
    mov     dword [r8], eax         ; *err = errno
    mov     rax, -1                 ; return -1 for error
    mov     rsp, rbp                ; restore stack pointer from call frame
    pop     rbp                     ; restore caller's base pointer
    ret                             ; return

;-------------------------------------------------------------------------------
; int l_open(const char *name, int flags, int mode, int *err)
;
; Function Description:
;   Open the named file with the supplied flags and mode.
; Argument(s):
;   1. const char *name in $RDI
;   2. int flags in $RSI
;   3. int mode in $RDX
;   4. int *err in $RCX
; Return Value(s):
;   - The integer file descriptor of the newly opened file or -1 if the file
;   can't be opened.
;-------------------------------------------------------------------------------
l_open: 
    push    rbp                     ; save old call frame
    mov     rbp, rsp                ; initialize new call frame
    mov     r8, rcx                 ; preserve value of rcx
    mov     rax, 2                  ; syscall value for open
    syscall
    test    rax, rax                ; check return code from open
    js      .error
    mov     dword [r8], 0           ; *err = 0
    mov     rsp, rbp                ; restore stack pointer from call frame
    pop     rbp                     ; restore caller's base pointer
    ret                             ; return

.error:
    neg     eax                     ; rax = errno, using eax to store the *err which is an int
    mov     dword [r8], eax         ; *err = errno
    mov     rax, -1                 ; return -1 for error
    mov     rsp, rbp                ; restore stack pointer from call frame
    pop     rbp                     ; restore caller's base pointer
    ret                             ; return

;-------------------------------------------------------------------------------
; int l_close(int fd, int *err)
;
; Function Description:
;   Close the indicated file.
; Argument(s):
;   1. int fd in $RDI
;   2. int *err in $RSI
; Return Value(s):
;   - 0 if the file was successfully closed or -1 if not, with errno being
;   stored in *err.
;-------------------------------------------------------------------------------
l_close: ; DONE
    push    rbp                     ; save old call frame
    mov     rbp, rsp                ; initialize new call frame
    mov     rax, 3                  ; syscall value for close
    syscall
    test    rax, rax                ; check return code from close
    js      .error

    mov     dword [rsi], 0          ; *err = 0
    mov     rsp, rbp                ; restore stack pointer from call frame
    pop     rbp                     ; restore caller's base pointer
    ret                             ; return

.error:
    neg     eax                     ; rax = errno
    mov     dword [rsi], eax        ; *err = errno
    mov     rax, -1                 ; return -1 for error
    mov     rsp, rbp                ; restore stack pointer from call frame
    pop     rbp                     ; restore caller's base pointer
    ret                             ; return

;-------------------------------------------------------------------------------
; unsigned int l_atoi(char *value)
;
; Function Description:
;   Perform an ASCII to decimal conversion of the decimal number contained in
;   value.
; Argument(s):
;   1. char *value in $RDI
; Return Value(s):
;   - The 4-byte, litte endian representation of all consecutive decimal digits
;   from the beginning of string.
;-------------------------------------------------------------------------------
l_atoi: ; DONE
    push    rbp                     ; save old call frame 
    mov     rbp, rsp                ; initialize new call frame
    xor     eax, eax                ; initialize total return value
    xor     r8, r8                  ; initialize counter

.loop:
    movzx   r9d, byte [rdi + r8]    ; zero extend r9d with the value of rdi+r8 
    cmp     r9d, 0x30               ; check lower bound
    jb      .done                   ; if outside bound -> jump to done
    cmp     r9d, 0x39               ; check upper bound
    ja      .done                   ; if outside bound -> jump to done
    sub     r9d, 0x30               ; convert from ASCII number to normal digit
    imul    eax, 10                 ; get to correct 10s place
    add     eax, r9d                ; add value 
    inc     r8                      ; increment counter
    jmp     .loop                   ; continue loop

.done:
    mov     rsp, rbp                ; restore stack pointer from call frame
    pop     rbp                     ; restore caller's base pointer
    ret                             ; return

;-------------------------------------------------------------------------------
; char *l_itoa(unsigned int value, char *buffer)
;
; Function Description:
;   Perform the decimal to ASCII conversion of value, placing the null 
;   terminated ASCII content into buffer.
; Argument(s):
;   1. unsigned int value in $RDI
;   2. char *buffer in $RSI
; Return Value(s):
;-------------------------------------------------------------------------------
l_itoa:
    push    rbp                     ; save old call frame 
    mov     rbp, rsp                ;initialize call frame
    mov     r8, rsi		    
    mov     eax, edi                ; dividend for div
    xor     r9, r9                  ; digit counter = 0
    test    eax, eax                ; check if value == 0
    jnz     .div_loop               ; if not zero, start dividing
    mov     byte [rsi],  '0'        ; special case where input is 0, store '0' in buffer
    mov     byte [rsi + 1], 0       ; null terminate
    mov     rax, r8                ; return pointer into buffer
    mov     rsp, rbp                ; restore stack pointer from call frame
    pop     rbp                     ; restore caller's base pointer
    ret                             ; return

.div_loop:
    xor     edx, edx                ; clears edx (upper 32 bits of the dividend)
    mov     ecx, 10                 ; divisor = 10
    div     ecx                     ; edx: eax/10 -> remainder goes into edx
    add     dl, 0x30                ; convert remainder to ascii digit
    push    rdx                     ; push ascii digit onto stack
    inc     r9                      ; increment digit counter
    test    eax, eax                ; check if quotient is 0
    jnz     .div_loop               ; if not zero -> keep dividing

.store_loop:
    pop     rdx                     ; pop digit from the stack (will be in reverse order due to stack nature)
    mov     byte [rsi], dl          ; store ascii digit in buffer
    inc     rsi                     ; advance buffer pointer
    dec     r9                      ; decrement digit counter
    jnz     .store_loop             ; repeat until all digits popped off
    mov     byte [rsi], 0           ; null term the string
    mov     rax, r8                ; return original buffer pointer
    mov     rsp, rbp                ; restore stack pointer from call frame
    pop     rbp                     ; restore caller's base pointer
    ret                             ; return

;-------------------------------------------------------------------------------
; unsigned int l_rand(unsigned int n)
;
; Function Description:
;   Generate a random number in the range 0 to n-1 inclusive.
; Argument(s):
;   1. unsigned int n in $RDI
; Return Value(s):
;   - The randomly generated unsigned int
;-------------------------------------------------------------------------------
l_rand: 
    push    rbp                     ; save caller's frame pointer    
    mov     rbp, rsp                ; setup our frame pointer    
    sub     rsp, 16                 ; allocate space for 4-byte read buffers
    mov     r8, rdi                 ; save n into r8
 
; Step 1: Open /dev/urandom
    mov     rax, 2                  ; syscall number for open
    lea     rdi, [rel urandom_path] ; pointer to filename
    xor     esi, esi                ; flags = O_RDONLY (0)
    xor     edx, edx                ; mode = 0
    syscall                         ; open file
    test    rax, rax                ; check if open succeeded
    js      .error                  ; if negative, open failed 
    mov     r9, rax                 ; save fd into r9

; Step 2: Read first 4 bytes from /dev/urandom
    mov     rax, 0                  ; syscall number for read
    mov     rdi, r9                 ; fd from r9
    lea     rsi, [rbp - 8]          ; address of our stack buffer
    mov     rdx, 4                  ; read 4 bytes, size_t len
    syscall
 
; Step 3: Close /dev/urandom
    mov rax, 3                      ; systcall number for sys_close
    mov rdi, r9                     ; int fd number
    syscall

; Step 4: compute r % n    
    mov     eax, [rbp - 8]           ; load 4 random bytes into eax    
    xor     edx, edx                 ; clear upper 32 bits of dividend    
    div     r8d                      ; edx:eax / n -> remainder in edx    
    mov     eax, edx                 ; return value = r % n       
    mov     rsp, rbp                 ; deallocate locals    
    pop     rbp                      ; restore caller's frame pointer    
    ret

.error:    
    xor     eax, eax                 ; return 0 if open failed    
    mov     rsp, rbp                 ; deallocate locals    
    pop     rbp                      ; restore caller's frame pointer    
    ret

;-------------------------------------------------------------------------------
; void l_exit(int rc)
;
; Function Description:
;   Terminate the calling program with the exit code rc.
; Argument(s):
;   1. int rc in $RDI
; Return Value(s):
;   None
;-------------------------------------------------------------------------------
l_exit: ; DONE
    mov     rax, 60
    syscall

section .data
urandom_path: db '/dev/urandom', 0
