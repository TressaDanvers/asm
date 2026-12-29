rmalloc:
push rdx
mov rax rbx
mul rcx
jb :size-overflow-fault
add rax rdi
jb :size-overflow-fault
mov rbx rax
pop rax
mul rcx
jb :size-overflow-fault
add rax rdi
jb :size-overflow-fault
mov rdx rax
jmp :ralloc

ralloc:
call :ralloc-in-place
or rax rax
je :ralloc-move
ret

ralloc-move:
push rbx
push rdx
push rsi
mov rsi rdx
call :alloc
cmp rdx rbx
jbe :ralloc-move-copy
mov rdx rbx
ralloc-move-copy:
load rbx &rsp
mov rsi rax
call :memcpy
pop rsi
pop rdx
pop rbx
jmp :free

memcpy:
push rax
push rbx
push rdx
push rsi
add rdx rsi
memcpy-loop:
cmp rsi rdx
je :memcpy-done
loadb eax &rbx
storeb &rsi al
addi rsi 01 00 00 00
addi rbx 01 00 00 00
jmp :memcpy-loop
memcpy-done:
pop rsi
pop rdx
pop rbx
pop rax
ret

malloc:
push rdx
mov rax rsi
mul rbx
jb :size-overflow-fault
pop rdx
add rax rdx
jb :size-overflow-fault
mov rsi rax
jmp :alloc

size-overflow-fault:
movi edx :size-overflow-str
jmp :memory-fault
size-overflow-str:
db "size overflow" 00

out-of-memory-fault:
movi edx :out-of-memory-str
jmp :memory-fault
out-of-memory-str:
db "out of memory" 00

release-failed-fault:
movi edx :release-failed-str
jmp :memory-fault
release-failed-str:
db "release failed" 00

memory-fault:
xor esi esi
movi ebx :memory-fault-str
jmp :err-fatal
memory-fault-str:
db "memory fault: " 00
