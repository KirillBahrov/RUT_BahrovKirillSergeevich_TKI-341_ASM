global _start

section .data
    msg db "Hello, World!", 0x0A  ; правильный перевод строки
    len equ $ - msg                ; длина строки + \n

section .text
    bits 64

_start:
    ; write(1, msg, len)
    mov rax, 1             ; syscall: sys_write
    mov rdi, 1             ; stdout (fd = 1)
    mov rsi, msg           ; адрес строки
    mov rdx, len           ; длина строки
    syscall

    ; exit(0)
    mov rax, 60            ; syscall: sys_exit
    xor rdi, rdi           ; код возврата = 0
    syscall