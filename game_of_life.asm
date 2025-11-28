; Conway's Game of Life
; x64 Assembly - Linux

bits 64

section .data
    WIDTH equ 40
    HEIGHT equ 20
    GRID_SIZE equ WIDTH * HEIGHT

    alive_char db 219, 0
    dead_char db 46, 0
    newline db 10, 0

    banner db '========================================', 10
           db '     CONWAY', 39, 'S GAME OF LIFE', 10
           db '========================================', 10, 0

    prompt_cells db 'Number of initial cells (5-200): ', 0
    prompt_gen db 'Number of generations (1-999): ', 0
    prompt_delay db 'Delay between frames in ms (50-500): ', 0
    msg_generation db 10, 'Generation: ', 0
    msg_invalid db 'Invalid input', 10, 0
    msg_starting db 'Initializing simulation...', 10, 10, 0

    fmt_in db '%d', 0
    fmt_out db '%d', 0

    cls_cmd db 'clear', 0

section .bss
    grid resb GRID_SIZE
    next_grid resb GRID_SIZE
    num_cells resd 1
    num_generations resd 1
    delay_ms resd 1
    current_gen resd 1

section .text
    global main
    extern printf
    extern scanf
    extern system
    extern puts
    extern putchar
    extern time
    extern srand
    extern rand
    extern usleep

main:
    push rbp
    mov rbp, rsp
    sub rsp, 16

    xor edi, edi
    call time
    mov edi, eax
    call srand

    lea rdi, [rel banner]
    call puts

.get_cells:
    lea rdi, [rel prompt_cells]
    xor eax, eax
    call printf

    lea rdi, [rel fmt_in]
    lea rsi, [rel num_cells]
    xor eax, eax
    call scanf

    mov eax, [rel num_cells]
    cmp eax, 5
    jl .get_cells
    cmp eax, 200
    jg .get_cells

.get_gen:
    lea rdi, [rel prompt_gen]
    xor eax, eax
    call printf

    lea rdi, [rel fmt_in]
    lea rsi, [rel num_generations]
    xor eax, eax
    call scanf

    mov eax, [rel num_generations]
    cmp eax, 1
    jl .get_gen
    cmp eax, 999
    jg .get_gen

.get_delay:
    lea rdi, [rel prompt_delay]
    xor eax, eax
    call printf

    lea rdi, [rel fmt_in]
    lea rsi, [rel delay_ms]
    xor eax, eax
    call scanf

    mov eax, [rel delay_ms]
    cmp eax, 50
    jl .default_delay
    cmp eax, 500
    jle .delay_ok

.default_delay:
    mov dword [rel delay_ms], 100

.delay_ok:
    lea rdi, [rel msg_starting]
    call puts

    call init_grid

    mov dword [rel current_gen], 0

.loop:
    lea rdi, [rel cls_cmd]
    call system

    lea rdi, [rel msg_generation]
    xor eax, eax
    call printf

    mov esi, [rel current_gen]
    lea rdi, [rel fmt_out]
    xor eax, eax
    call printf

    mov edi, 10
    call putchar

    call display_grid

    mov eax, [rel current_gen]
    inc eax
    mov [rel current_gen], eax

    cmp eax, [rel num_generations]
    jge .done

    mov eax, [rel delay_ms]
    imul eax, 1000
    mov edi, eax
    call usleep

    call next_gen

    jmp .loop

.done:
    xor eax, eax
    leave
    ret

init_grid:
    push rbp
    mov rbp, rsp
    push r12
    push r13
    push r14

    lea rdi, [rel grid]
    xor eax, eax
    mov ecx, GRID_SIZE
    rep stosb

    xor r12d, r12d

.place_loop:
    mov eax, [rel num_cells]
    cmp r12d, eax
    jge .done

    call rand
    xor edx, edx
    mov ecx, WIDTH - 4
    div ecx
    add edx, 2
    mov r13d, edx

    call rand
    xor edx, edx
    mov ecx, HEIGHT - 4
    div ecx
    add edx, 2
    mov r14d, edx

    mov eax, r14d
    imul eax, WIDTH
    add eax, r13d

    lea rbx, [rel grid]
    mov byte [rbx + rax], 1

    cmp r13d, WIDTH - 2
    jge .skip_right
    mov byte [rbx + rax + 1], 1

.skip_right:
    cmp r14d, HEIGHT - 2
    jge .skip_down
    mov ecx, eax
    add ecx, WIDTH
    mov byte [rbx + rcx], 1

.skip_down:
    inc r12d
    jmp .place_loop

.done:
    pop r14
    pop r13
    pop r12
    pop rbp
    ret

display_grid:
    push rbp
    mov rbp, rsp
    push r12
    push r13

    xor r12d, r12d

.row_loop:
    cmp r12d, HEIGHT
    jge .done

    xor r13d, r13d

.col_loop:
    cmp r13d, WIDTH
    jge .end_row

    mov eax, r12d
    imul eax, WIDTH
    add eax, r13d

    lea rbx, [rel grid]
    movzx edx, byte [rbx + rax]

    test edx, edx
    jz .dead

.alive:
    mov edi, 219
    call putchar
    jmp .next

.dead:
    mov edi, 46
    call putchar

.next:
    inc r13d
    jmp .col_loop

.end_row:
    mov edi, 10
    call putchar

    inc r12d
    jmp .row_loop

.done:
    pop r13
    pop r12
    pop rbp
    ret

count_neighbors:
    push rbp
    mov rbp, rsp
    push rbx
    push r14
    push r15

    xor r14d, r14d
    mov r15d, -1

.dy_loop:
    cmp r15d, 2
    jge .done

    mov ebx, -1

.dx_loop:
    cmp ebx, 2
    jge .next_dy

    test r15d, r15d
    jnz .check
    test ebx, ebx
    jz .skip

.check:
    mov eax, r13d
    add eax, ebx
    mov ecx, r12d
    add ecx, r15d

    test eax, eax
    js .skip
    cmp eax, WIDTH
    jge .skip
    test ecx, ecx
    js .skip
    cmp ecx, HEIGHT
    jge .skip

    imul ecx, WIDTH
    add ecx, eax

    lea rdx, [rel grid]
    movzx edx, byte [rdx + rcx]
    test edx, edx
    jz .skip

    inc r14d

.skip:
    inc ebx
    jmp .dx_loop

.next_dy:
    inc r15d
    jmp .dy_loop

.done:
    mov eax, r14d

    pop r15
    pop r14
    pop rbx
    pop rbp
    ret

next_gen:
    push rbp
    mov rbp, rsp
    push rbx
    push r12
    push r13
    push r14

    xor r12d, r12d

.row_loop:
    cmp r12d, HEIGHT
    jge .copy

    xor r13d, r13d

.col_loop:
    cmp r13d, WIDTH
    jge .next_row

    call count_neighbors
    mov ebx, eax

    mov eax, r12d
    imul eax, WIDTH
    add eax, r13d
    mov r14d, eax

    lea rcx, [rel grid]
    movzx ecx, byte [rcx + r14]

    test ecx, ecx
    jz .dead_cell

.alive_cell:
    cmp ebx, 2
    je .set_alive
    cmp ebx, 3
    je .set_alive
    jmp .set_dead

.dead_cell:
    cmp ebx, 3
    je .set_alive
    jmp .set_dead

.set_alive:
    lea rdx, [rel next_grid]
    mov byte [rdx + r14], 1
    jmp .next_col

.set_dead:
    lea rdx, [rel next_grid]
    mov byte [rdx + r14], 0

.next_col:
    inc r13d
    jmp .col_loop

.next_row:
    inc r12d
    jmp .row_loop

.copy:
    lea rsi, [rel next_grid]
    lea rdi, [rel grid]
    mov ecx, GRID_SIZE
    rep movsb

    pop r14
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret
