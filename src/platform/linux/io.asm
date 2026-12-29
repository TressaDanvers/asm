exit:
mov edi esi
movi eax 3c 00 00 00
sys

standard-stream:
mov rax rsi
ret

open-for-reading:
push rcx
push rdx
push rsi
push rdi
mov rdi rsi
xor esi esi
xor edx edx
movi eax 02 00 00 00
sys
pop rdi
pop rsi
pop rdx
pop rcx
ret

open-for-writing:
push rcx
push rdx
push rsi
push rdi
mov rdi rsi
movi esi 41 02 00 00
movi edx b6 01 00 00
movi eax 02 00 00 00
sys
pop rdi
pop rsi
pop rdx
pop rcx
ret

close-file:
push rax
push rcx
push rdi
mov rdi rsi
movi eax 03 00 00 00
sys
pop rdi
pop rcx
pop rax
ret

read-chunk:
push rcx
push rsi
push rdi
mov rdi rsi
mov rsi rbx
xor eax eax
sys
pop rdi
pop rsi
pop rcx
ret

write-chunk:
push rcx
push rsi
push rdi
mov rdi rsi
mov rsi rbx
movi eax 01 00 00 00
sys
pop rdi
pop rsi
pop rcx
ret

file-size:
push rcx
push rdx
push rsi
push rdi
mov rdi rsi
xor esi esi
movi edx 02 00 00 00
movi eax 08 00 00 00
sys
or rax rax
jl :file-size-done
push rax
xor edx edx
movi eax 08 00 00 00
sys
or rax rax
pop rax
jl :file-size-failed
file-size-done:
pop rdi
pop rsi
pop rdx
pop rcx
ret
file-size-failed:
xor eax eax
not rax
jmp :file-size-done

seek-file:
push rcx
push rdx
push rsi
push rdi
mov rdi rsi
mov rsi rbx
xor edx edx
movi eax 08 00 00 00
sys
pop rdi
pop rsi
pop rdx
pop rcx
ret

make-directory:
push rax
push rcx
push rsi
push rdi
mov rdi rsi
movi esi ed 01 00 00
movi eax 53 00 00 00
sys
pop rdi
pop rsi
pop rcx
pop rax
ret

make-executable:
push rax
push rcx
push rdx
push rsi
push rdi
subi rsp 90 00 00 00
mov rdi rsi
mov rsi rsp
movi eax 05 00 00 00
sys
or rax rax
jl :make-executable-fault
load edx &rsp+18
mov eax edx
andi eax 00 f0 00 00
cmpi eax 00 80 00 00
jne :make-executable-done
push rdi
xor edi edi
movi eax 5f 00 00 00
sys
mov rdi rax
movi eax 5f 00 00 00
sys
mov rax rdi
pop rdi
not rax
andi eax 49 00 00 00
or edx eax
andi edx ff 0f 00 00
mov esi edx
movi eax 5b 00 00 00
sys
or rax rax
jl :make-executable-fault
make-executable-done:
addi rsp 90 00 00 00
pop rdi
pop rsi
pop rdx
pop rcx
pop rax
ret
make-executable-fault:
movi esi :cannot-make-executable-str
jmp :file-fault
cannot-make-executable-str:
db "file fault: cannot make output file executable: " 00

convert-separators:
ret

errno-table:
db 01 "Operation not permitted" 00
db 02 "No such file or directory" 00
db 05 "Input/output error" 00
db 09 "Bad file descriptor" 00
db 0C "Cannot allocate memory" 00
db 0D "Permission denied" 00
db 11 "File exists" 00
db 14 "Not a directory" 00
db 15 "Is a directory" 00
db 16 "Invalid argument" 00
db 18 "Too many open files" 00
db 1B "File too large" 00
db 1C "No space left on device" 00
db 1E "Read-only file system" 00
db 24 "File name too long" 00
db 00
