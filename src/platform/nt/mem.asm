alloc:
push rbx
push rsi
mov rbx rsi
addi rbx 08 00 00 00
jb :size-overflow-fault
push rbx
movi ebx 08 00 00 00
push rbx
mov rsi rsp
call :GetProcessHeap
push rax
mov rsi rsp
call :HeapAlloc
addi rsp 18 00 00 00
pop rsi
pop rbx
or rax rax
je :out-of-memory-fault
store &rax rsi
addi rax 08 00 00 00
ret

free:
push rax
push rbx
push rsi
mov rbx rsi
subi rbx 08 00 00 00
push rbx
xor ebx ebx
push rbx
mov rsi rsp
call :GetProcessHeap
push rax
mov rsi rsp
call :HeapFree
addi rsp 18 00 00 00
or eax eax
je :release-failed-fault
pop rsi
pop rbx
pop rax
ret

ralloc-in-place:
push rbx
load rbx &rsi+f8
cmp rdx rbx
pop rbx
ja :grow-block
mov rax rsi
ret

grow-block:
push rbx
push rsi
mov rbx rdx
addi rbx 08 00 00 00
jb :size-overflow-fault
push rbx
mov rbx rsi
subi rbx 08 00 00 00
push rbx
movi ebx 18 00 00 00
push rbx
mov rsi rsp
call :GetProcessHeap
push rax
mov rsi rsp
call :HeapReAlloc
addi rsp 20 00 00 00
pop rsi
pop rbx
or rax rax
je :grow-block-done
store &rsi+f8 rdx
mov rax rsi
grow-block-done:
ret
