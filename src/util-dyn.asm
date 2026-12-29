append-decimal:
push rax
push rbx
push rdx
xor edx edx
movi ebx 0a 00 00 00
div rbx
or rax rax
je :append-decimal-digit
call :append-decimal
append-decimal-digit:
mov rbx rdx
addi rbx 30 00 00 00
call :append-byte
pop rdx
pop rbx
pop rax
ret

append-string:
push rbx
push rdx
mov rdx rbx
append-string-loop:
loadb ebx &rdx
or ebx ebx
je :append-string-done
call :append-byte
addi rdx 01 00 00 00
jmp :append-string-loop
append-string-done:
pop rdx
pop rbx
ret

append-byte:
jmp :append-reference-to-dynarray

append-reference-to-dynarray:
push rbx
mov rbx rsp
call :append-to-dynarray
pop rbx
ret

append-to-dynarray:
push rax
push rbx
push rdx
load rax &rsi+08
load rdx &rsi
cmp rax rdx
jne :append-to-dynarray-store
call :expand-dynarray
append-to-dynarray-store:
mov rdx rbx
mov rbx rax
addi rax 01 00 00 00
store &rsi+08 rax
call :set-in-dynarray
pop rdx
pop rbx
pop rax
ret

remove-last-in-dynarray:
push rax
load rax &rsi+08
subi rax 01 00 00 00
jb :index-out-of-bounds-fault
store &rsi+08 rax
pop rax
ret

last-in-dynarray:
push rbx
load rbx &rsi+08
subi rbx 01 00 00 00
call :get-in-dynarray
pop rbx
ret

load-reference-in-dynarray:
call :get-in-dynarray
load rax &rax
ret

set-in-dynarray:
push rax
push rbx
push rdx
push rsi
call :get-in-dynarray
mov rbx rdx
load rdx &rsi+10
mov rsi rax
call :memcpy
pop rsi
pop rdx
pop rbx
pop rax
ret

get-in-dynarray:
load rax &rsi+08
cmp rbx rax
jae :index-out-of-bounds-fault
push rdx
load rax &rsi+10
mul rbx
load rdx &rsi+18
add rax rdx
pop rdx
ret

fill-of-dynarray:
load rax &rsi+08
ret

new-dynarray:
push rdx
push rbx
push rsi
mov rbx rsi
movi esi 00 01 00 00
movi edx 20 00 00 00
call :malloc
pop rsi
movi edx 00 01 00 00
store &rax rdx
xor edx edx
store &rax+08 rdx
store &rax+10 rsi
mov rdx rax
addi rdx 20 00 00 00
store &rax+18 rdx
pop rbx
pop rdx
ret

release-references:
call :release-in-dynarray
jmp :release-dynarray

release-in-dynarray:
push rax
push rbx
push rdx
push rsi
load rax &rsi+08
load rbx &rsi+10
mul rbx
load rdx &rsi+18
add rax rdx
release-in-dynarray-loop:
cmp rdx rax
je :release-in-dynarray-done
load rsi &rdx
call :free
add rdx rbx
jmp :release-in-dynarray-loop
release-in-dynarray-done:
pop rsi
pop rdx
pop rbx
pop rax
ret

release-dynarray:
jmp :free

expand-dynarray:
push rax
push rbx
push rcx
push rdx
push rdi
load rbx &rsi
mov rdx rbx
add rdx rdx
load rcx &rsi+10
movi edi 20 00 00 00
call :rmalloc
mov rsi rax
load rdx &rsi
add rdx rdx
store &rsi rdx
mov rdx rsi
addi rdx 20 00 00 00
store &rsi+18 rdx
pop rdi
pop rdx
pop rcx
pop rbx
pop rax
ret

index-out-of-bounds-fault:
movi edx :index-out-of-bounds-str
jmp :memory-fault
index-out-of-bounds-str:
db "index out of bounds" 00
