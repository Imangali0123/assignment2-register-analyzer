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
    direct_result    resq 1
    indirect_result  resq 1
    indexed_result   resq 1
    second_result    resq 1
    third_result     resq 1
    fifth_result     resq 1
    zf_result        resq 1
    cf_result        resw 1
    of_result        resb 1
    and_result       resb 1
    or_result        resb 1
    xor_result       resb 1
    not_result       resb 1

section .text
global main
main:
    mov rbp, rsp
    push rbx

    mov rax, [value_a]
    mov rbx, [value_b]
    mov rcx, [value_c]
    mov al, [byte_data]
    mov dx, [word_data]
    nop

    mov rax, 0x123456789ABCDEF0
    nop
    mov al, 0x55
    nop
    mov ax, 0x1122
    nop
    mov eax, 0xAABBCCDD
    nop

    mov rbx, 0x1111111111111111
    mov bl, 0x22
    mov bh, 0x33
    nop
    mov rcx, 0x1111111111111111
    mov cx, 0x4455
    nop
    mov rdx, 0x1111111111111111
    mov edx, 0x66778899
    nop

    mov rax, rbx
    mov rcx, 100
    mov rdx, 0x1234
    nop

    mov rax, [numbers]
    mov [direct_result], rax

    lea rbx, [numbers]
    mov rax, [rbx]
    mov [indirect_result], rax

    mov rcx, 2
    mov rax, [rbx + rcx*8]
    mov [indexed_result], rax

    mov rax, [rbx + 8]
    mov [second_result], rax

    mov rcx, 1
    mov rax, [rbx + rcx*8 + 8]
    mov [third_result], rax

    mov rcx, 2
    mov rax, [rbx + rcx*8 + 16]
    mov [fifth_result], rax
    nop

    mov rax, 25
    sub rax, 25
    nop
    mov [zf_result], rax

    mov ax, 3
    sub ax, 5
    nop
    mov [cf_result], ax

    mov al, 127
    add al, 1
    nop
    mov [of_result], al

    mov al, [bit_a]
    and al, [bit_b]
    nop
    mov [and_result], al

    mov al, [bit_a]
    or al, [bit_b]
    nop
    mov [or_result], al

    mov al, [bit_a]
    xor al, [bit_b]
    nop
    mov [xor_result], al

    mov al, [bit_a]
    not al
    nop
    mov [not_result], al

    pop rbx
    xor eax, eax
    ret
