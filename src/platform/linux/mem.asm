alloc:
push rcx
push rdx
push rdi
call :next-block
mov rdi rax
add rdi rsi
jb :size-overflow-fault
addi rdi 08 00 00 00
jb :size-overflow-fault
push rax
mov rax rdi
call :region-end
mov rdi rax
movi eax 0c 00 00 00
sys
cmp rax rdi
jne :out-of-memory-fault
pop rax
load rcx &rdx
addi rcx 01 00 00 00
store &rdx rcx
store &rax rsi
addi rax 08 00 00 00
pop rdi
pop rdx
pop rcx
ret

next-block:
push rcx
push rdi
xor edi edi
movi eax 0c 00 00 00
sys
mov rdx rax
andi rdx 00 f0 ff ff
cmp rax rdx
je :next-block-new-page
mov rdi rax
sub rdi rdx
add rdi rsi
jb :size-overflow-fault
addi rdi 08 00 00 00
jb :size-overflow-fault
cmpi rdi 00 10 00 00
jbe :next-block-return
next-block-new-page:
addi rax ff 0f 00 00
andi rax 00 f0 ff ff
mov rdx rax
addi rax 08 00 00 00
next-block-return:
pop rdi
pop rcx
ret

free:
push rax
push rdx
push rdi
mov rdi rsi
subi rdi 08 00 00 00
andi rdi 00 f0 ff ff
load rax &rdi
subi rax 01 00 00 00
store &rdi rax
jne :free-return
load rdx &rsi+f8
add rdx rsi
addi rdx ff 0f 00 00
andi rdx 00 f0 ff ff
call :release-pages
free-return:
pop rdi
pop rdx
pop rax
ret

release-pages:
push rax
push rcx
push rsi
push rdi
mov rsi rdi
xor edi edi
movi eax 0c 00 00 00
sys
cmp rax rdx
mov rdi rsi
ja :release-pages-unmap
movi eax 0c 00 00 00
sys
cmp rax rdi
jne :release-failed-fault
jmp :release-pages-return
release-pages-unmap:
mov rsi rdx
sub rsi rdi
movi eax 0b 00 00 00
sys
or rax rax
jne :release-failed-fault
release-pages-return:
pop rdi
pop rsi
pop rcx
pop rax
ret

region-end:
push rax
sub rax rdx
cmpi rax 00 10 00 00
pop rax
jbe :region-end-return
addi rax ff 0f 00 00
jb :size-overflow-fault
andi rax 00 f0 ff ff
region-end-return:
ret

ralloc-in-place:
push rbx
load rbx &rsi+f8
cmp rdx rbx
pop rbx
ja :grow-last-block
mov rax rsi
ret

grow-last-block:
push rcx
push rdx
push rbx
push rdi
mov rdi rsi
subi rdi 08 00 00 00
andi rdi 00 f0 ff ff
load rbx &rsi+f8
add rbx rsi
mov rcx rdx
add rcx rsi
jb :size-overflow-fault
mov rax rcx
sub rax rdi
cmpi rax 00 10 00 00
jbe :grow-last-block-check
mov rax rbx
sub rax rdi
cmpi rax 00 10 00 00
jbe :grow-last-block-fail
grow-last-block-check:
mov rdx rdi
mov rax rbx
call :region-end
mov rbx rax
mov rax rcx
call :region-end
mov rdx rax
xor edi edi
movi eax 0c 00 00 00
sys
cmp rax rbx
jne :grow-last-block-fail
mov rdi rdx
movi eax 0c 00 00 00
sys
cmp rax rdi
jne :grow-last-block-fail
load rcx &rsp+10
store &rsi+f8 rcx
mov rax rsi
jmp :grow-last-block-return
grow-last-block-fail:
xor eax eax
grow-last-block-return:
pop rdi
pop rbx
pop rdx
pop rcx
ret
