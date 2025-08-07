%define W (60)
%define H (40)
%define SIZE W*H
%define DCELL ' '
%define LCELL '$'

%macro write_char 1
    mov rsi, %1
    mov rax, 1 
    mov rdi, 1 
    mov rdx, 1
    syscall
%endmacro

%macro matrix_decl 2
    %1: times W*H db %2
%endmacro

%macro matrix_nth 3
    mov rax, %2 
    imul rax, W
    add rax, %3
    lea rax, [%1 + rax]
%endmacro

%macro set_matrix_nth 4
    mov rax, %2 
    imul rax, W
    add rax, %3
    mov byte [%1 + rax], %4
%endmacro

%macro alive 5
mov r10, %2
mov r11, %3

add r10, %4

add r11, %5

matrix_nth %1, r10, r11

mov al, byte [rax]
cmp al, LCELL
sete al
movzx rax, al

cmp r10, 0
cmovl rax, r8

cmp r11, 0
cmovl rax, r8

cmp r10, H
cmovg rax, r8

cmp r11, W
cmovg rax, r8
%endmacro

section .text
global _start

show_matrix:
.start_loop:
mov rbx, 0
.body_loop:
mov rcx, rbx
imul rcx, W

mov rax, 1
mov rdi, 1
lea rsi, [m + rcx]
mov rdx, W
syscall

write_char newl

inc rbx
cmp rbx, H 
jl .body_loop
.end_loop:
ret

clear_screen:
mov rax, 1 
mov rdi, 1 
mov rsi, clear_seq
mov rdx, clear_len
syscall
ret

sleep:
mov rax, 35
mov rdi, ts 
mov rsi, 0 
syscall
ret

neighbours:
; rdi - Y
; rsi - X
mov r8, 0
mov rbx, 0

; LEFT
alive m, rdi, rsi, 0, -1
add rbx, rax

; LEFT TOP
alive m, rdi, rsi, -1, -1
add rbx, rax

; LEFT BOTTOM
alive m, rdi, rsi, 1, -1
add rbx, rax

; RIGHT
alive m, rdi, rsi, 0, 1
add rbx, rax

; RIGHT TOP
alive m, rdi, rsi, -1, 1
add rbx, rax

; RIGHT BOTTOM
alive m, rdi, rsi, 1, 1
add rbx, rax

; BOTTOM 
alive m, rdi, rsi, 1, 0
add rbx, rax

; TOP
alive m, rdi, rsi, -1, 0
add rbx, rax

mov rax, rbx
ret

change_byte:
; rdi - Y 
; rsi - X
alive m, rdi, rsi, 0, 0
cmp rax, 0 
jz .dead 
jnz .alive

.dead:
call neighbours
cmp rax, 3 
je .born
ret

.alive:
call neighbours
cmp rax, 3 
jg .die
cmp rax, 2
jl .die

jmp .born


.born:
set_matrix_nth m2, rdi, rsi, LCELL
ret

.die:
set_matrix_nth m2, rdi, rsi, DCELL
ret



secondary_loop:
.start_l:
mov rdx, 0
.body_l:
mov rsi, rdx
call change_byte
inc rdx
cmp rdx, W
jl .body_l
.end_l:
ret

main_loop:
.start_l:
mov rcx, 0
.body_l:
mov rdi, rcx 
call secondary_loop
inc rcx
cmp rcx, H 
jl .body_l
.end_l:
ret

swap:
.start_l:
mov rcx, 0
.body_l:
mov al, byte [m2+rcx]
mov byte [m+rcx], al
inc rcx
cmp rcx, SIZE
jl .body_l
.end_l:
ret

fill_random:
.start_l:
mov rcx, 0
.body_l:
rdrand rax
and al, 1
cmp al, 1
je .do
.next:
inc rcx 
cmp rcx, SIZE 
jl .body_l
.end_l:
ret
.do:
mov byte [m+rcx], LCELL
jmp .next

game:
call clear_screen
call show_matrix
call main_loop
call swap
call sleep 
jmp game

_start:
call fill_random
call game
mov rdi, 0
mov rax, 60
syscall

section .data
matrix_decl m2, DCELL
matrix_decl m, DCELL
m_len equ $ - m
newl: db 10
clear_seq: db 27, '[2J', 27, '[H'
clear_len equ $ - clear_seq
ts:
dq 0
dq 100000000
