%include "io64.inc"

default rel

section .data
    value_a     dq 100
    value_b     dq 250
    value_c     dq 500
    byte_data   db 0x3A
    word_data   dw 0x1234

    numbers     dq 10, 20, 30, 40, 50

    bit_a       db 0x3C
    bit_b       db 0x0F

section .bss
    direct_result       resq 1
    indirect_result     resq 1
    based_indexed_res   resq 1
    disp_second_elem    resq 1
    disp_third_elem     resq 1
    disp_fifth_elem     resq 1

    and_result          resb 1
    or_result           resb 1
    xor_result          resb 1
    not_result          resb 1

section .text
global CMAIN
CMAIN:
    mov rbp, rsp
    push rbx

    xor rdx, rdx
    mov rax, [value_a]
    mov rbx, [value_b]
    mov rcx, [value_c]
    mov al,  [byte_data]
    mov dx,  [word_data]
    nop

    mov rax, 0x123456789ABCDEF0
    nop
    mov al,  0x55
    nop
    mov ax,  0x1122
    nop
    mov eax, 0xAABBCCDD
    nop

    mov rbx, 0x1122334455667788
    mov bl,  0xAA
    mov bh,  0xBB
    mov bx,  0xCCDD
    mov ebx, 0x12345678

    mov rcx, 0x2233445566778899
    mov cl,  0x11
    mov ch,  0x22
    mov cx,  0x3344
    mov ecx, 0x55667788

    mov rdx, 0x33445566778899AA
    mov dl,  0xEE
    mov dh,  0xFF
    mov dx,  0x7788
    mov edx, 0x99AABBCC
    nop

    mov rbx, [value_b]
    mov rax, rbx
    mov rcx, 100
    mov rdx, 0x1234
    nop

    mov rax, [numbers]
    mov [direct_result], rax

    lea rbx, [numbers]
    mov rax, [rbx]
    mov [indirect_result], rax

    lea rbx, [numbers]
    mov rcx, 2
    mov rax, [rbx + rcx*8]
    mov [based_indexed_res], rax

    mov rax, [rbx + 8]
    mov [disp_second_elem], rax

    mov rcx, 1
    mov rax, [rbx + rcx*8 + 8]
    mov [disp_third_elem], rax

    mov rcx, 2
    mov rax, [rbx + rcx*8 + 16]
    mov [disp_fifth_elem], rax
    nop

    mov rax, 25
    sub rax, 25
    nop

    xor rax, rax
    mov ax, 3
    sub ax, 5
    nop

    xor rax, rax
    mov al, 127
    add al, 1
    nop

    xor rax, rax
    mov al, [bit_a]
    and al, [bit_b]
    mov [and_result], al
    nop

    xor rax, rax
    mov al, [bit_a]
    or  al, [bit_b]
    mov [or_result], al
    nop

    xor rax, rax
    mov al, [bit_a]
    xor al, [bit_b]
    mov [xor_result], al
    nop

    xor rax, rax
    mov al, [bit_a]
    not al
    mov [not_result], al
    nop

    pop rbx
    xor rax, rax
    ret