run:
load rax &rsi
cmpi eax 03 00 00 00
jne :usage-fault
mov rbp rsi
load rsi &rbp+10
call :load-file
mov rbx rax
mov rcx rdx
load rsi &rbp+18
call :load-file
mov rsi rax
cmp rdx rcx
jne :files-differ
call :bytes-equal
or eax eax
je :files-differ
xor esi esi
jmp :exit

files-differ:
movi esi 01 00 00 00
jmp :exit

load-file:
push rsi
call :open-input
mov rsi rax
call :read-file
call :close-file
pop rsi
ret

bytes-equal:
push rbx
push rcx
push rdx
push rsi
add rdx rsi
bytes-equal-loop:
cmp rsi rdx
je :bytes-equal-pass
loadb eax &rsi
loadb ecx &rbx
cmp eax ecx
jne :bytes-equal-differ
addi rsi 01 00 00 00
addi rbx 01 00 00 00
jmp :bytes-equal-loop
bytes-equal-pass:
movi eax 01 00 00 00
jmp :bytes-equal-done
bytes-equal-differ:
xor eax eax
bytes-equal-done:
pop rsi
pop rdx
pop rcx
pop rbx
ret

usage-fault:
movi esi 02 00 00 00
movi ebx :usage-str
xor edx edx
jmp :err-fatal
usage-str:
db "usage fault: compare <file> <file>" 00
