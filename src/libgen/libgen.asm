generate-code:
push rcx
push rdx
push rsi
push rdi
push rbp
mov rbp rsi
movi esi 01 00 00 00
call :new-dynarray
mov rsi rax
subi rsp 80 00 00 00
xor ecx ecx
generate-code-loop:
push rsi
mov rsi rbp
call :fill-of-dynarray
cmp rcx rax
jae :generate-code-done
push rbx
mov rbx rcx
call :load-reference-in-dynarray
pop rbx
mov rdi rax
pop rsi
mov rdx rsp
call :emit-sememe
addi rcx 01 00 00 00
jmp :generate-code-loop
generate-code-done:
pop rsi
mov rax rsi
addi rsp 80 00 00 00
pop rbp
pop rdi
pop rsi
pop rdx
pop rcx
ret

emit-sememe:
push rax
loadb eax &rdi
cmpi eax 4c 00 00 00
je :emit-sememe-sized
or eax eax
je :emit-sememe-sized
pop rax
jmp :invoke-emitter
emit-sememe-sized:
pop rax
push rax
push rdx
push rsi
load rsi &rdi+28
call :alloc
mov rdx rax
pop rsi
call :invoke-emitter
push rsi
mov rsi rdx
call :free
pop rsi
pop rdx
pop rax
ret

invoke-emitter:
jmp rbx

encode-sememe:
push rbx
loadb ebx &rdi
cmpi ebx ff 00 00 00
je :unresolved-definition-fault
cmpi ebx fd 00 00 00
je :encode-sememe-empty
cmpi ebx fe 00 00 00
je :encode-sememe-empty
loadb ebx &rdi+05
cmpi ebx 01 00 00 00
je :unresolved-reference-fault
loadb ebx &rdi
or ebx ebx
je :encode-sememe-data
push rsi
cmpi ebx 4b 00 00 00
je :encode-sememe-elf-header
cmpi ebx 4c 00 00 00
je :encode-sememe-pe-header
call :encode-instruction
jmp :encode-sememe-measure
encode-sememe-elf-header:
call :encode-elf-header
jmp :encode-sememe-measure
encode-sememe-pe-header:
call :encode-pe-header
encode-sememe-measure:
mov rdx rsi
pop rsi
sub rdx rsi
mov rax rsi
pop rbx
ret
encode-sememe-data:
push rsi
push rdi
mov rax rsi
mov rsi rdi
addi rsi 30 00 00 00
mov rdi rax
call :decode-members
pop rdi
pop rsi
load rdx &rdi+28
pop rbx
ret
encode-sememe-empty:
mov rax rsi
xor edx edx
pop rbx
ret

unresolved-definition-fault:
mov rdx rdi
addi rdx 11 00 00 00
jmp :unresolved-name-fault
unresolved-reference-fault:
mov rdx rdi
addi rdx 30 00 00 00
unresolved-name-fault:
movi ebx :name-fault-str
xor esi esi
jmp :err-fatal

append-hex-list:
push rax
push rbx
push rdx
add rdx rbx
append-hex-list-loop:
cmp rbx rdx
jae :append-hex-list-done
push rbx
movi ebx 20 00 00 00
call :append-byte
pop rbx
push rbx
loadb ebx &rbx
call :append-hex-byte
pop rbx
addi rbx 01 00 00 00
jmp :append-hex-list-loop
append-hex-list-done:
pop rdx
pop rbx
pop rax
ret

append-hex-byte:
push rax
push rbx
mov rax rbx
shr rbx 04
call :append-hex-digit
mov rbx rax
andi ebx 0f 00 00 00
call :append-hex-digit
pop rbx
pop rax
ret

append-hex-digit:
push rbx
addi rbx 30 00 00 00
cmpi rbx 39 00 00 00
jbe :append-hex-digit-store
addi rbx 07 00 00 00
append-hex-digit-store:
call :append-byte
pop rbx
ret
