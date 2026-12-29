header-sememe:
push rbx
push rcx
push rdx
push rsi
push rdi
push rbp
xor eax eax
cmpi rbx 78 00 00 00
jb :header-sememe-done
mov rbp rsi
mov rcx rbx
load edx &rbp
cmpi edx 4d 5a 00 00
je :header-sememe-pe
call :elf-header-sememe
mov rdi rax
load rax &rdi+4b
jmp :header-sememe-verify
header-sememe-pe:
cmpi rcx 00 06 00 00
jb :header-sememe-done
mov rdx rcx
andi rdx ff 01 00 00
jne :header-sememe-done
call :pe-header-sememe
mov rdi rax
load rax &rdi+36
header-sememe-verify:
shr rax 20
jne :header-sememe-reject
subi rsp 00 06 00 00
mov rsi rsp
call :encode-sememe
mov rbx rbp
call :bytes-equal
addi rsp 00 06 00 00
or rax rax
je :header-sememe-reject
load rax &rdi+08
cmp rax rcx
jne :header-sememe-reject
mov rax rdi
jmp :header-sememe-done
header-sememe-reject:
mov rsi rdi
call :free
xor eax eax
header-sememe-done:
pop rbp
pop rdi
pop rsi
pop rdx
pop rcx
pop rbx
ret

reference-sememe:
push rbx
push rcx
push rdx
push rsi
push rdi
mov rdi rsi
mov rcx rbx
movi esi 01 00 00 00
call :new-dynarray
mov rsi rax
movi ebx 07 00 00 00
call :append-member-start
movi ebx 3a 00 00 00
call :append-byte
mov rbx rcx
call :append-string
xor ebx ebx
call :append-byte
movi ebx 07 00 00 00
call :append-member-start
push rsi
mov rsi rcx
call :string-size
pop rsi
movi edx 2f 00 00 00
sub rdx rax
jge :reference-sememe-align
xor edx edx
reference-sememe-align:
call :append-spaces
mov rbx rdi
movi edx 08 00 00 00
call :append-comment-chars
xor ebx ebx
call :append-byte
movi ebx 08 00 00 00
call :seal-data-sememe
pop rdi
pop rsi
pop rdx
pop rcx
pop rbx
ret

data-sememe:
push rbx
push rcx
push rdx
push rsi
push rdi
mov rdi rsi
mov rcx rbx
movi esi 01 00 00 00
call :new-dynarray
mov rsi rax
mov rbx rdi
mov rdx rcx
call :check-for-string
or rax rax
je :data-sememe-bytes
call :append-mixed-members
jmp :data-sememe-seal
data-sememe-bytes:
call :append-hex-members
call :append-ascii-comment
data-sememe-seal:
mov rbx rcx
call :seal-data-sememe
pop rdi
pop rsi
pop rdx
pop rcx
pop rbx
ret

definition-sememe:
push rbx
push rdx
movi ebx ff 00 00 00
movi edx 11 00 00 00
call :text-sememe
pop rdx
pop rbx
ret

file-sememe:
push rbx
push rdx
movi ebx fd 00 00 00
movi edx 01 00 00 00
call :text-sememe
pop rdx
pop rbx
ret

named-sememe:
push rbx
push rcx
push rdx
push rsi
push rdi
mov rdi rsi
mov rcx rbx
mov rsi rbx
call :string-size
mov rdx rax
mov rsi rax
addi rsi 30 00 00 00
call :alloc
mov rsi rax
mov rbx rdi
push rdx
movi edx 30 00 00 00
call :memcpy
pop rdx
addi rsi 30 00 00 00
mov rbx rcx
call :memcpy
movi ecx 01 00 00 00
storeb &rax+05 cl
mov rsi rdi
call :free
pop rdi
pop rsi
pop rdx
pop rcx
pop rbx
ret

elf-header-sememe:
push rsi
push rdi
mov rdi rsi
movi esi 6b 00 00 00
call :new-sememe
mov rsi rdi
mov rdi rax
movi eax 4b 00 00 00
storeb &rdi al
movi eax 78 00 00 00
store &rdi+28 rax
call :gather-header-fields
mov rax rdi
pop rdi
pop rsi
ret

pe-header-sememe:
push rsi
push rdi
mov rdi rsi
movi esi 44 00 00 00
call :new-sememe
mov rsi rdi
mov rdi rax
movi eax 4c 00 00 00
storeb &rdi al
movi eax 00 06 00 00
store &rdi+28 rax
store &rdi+08 rcx
call :gather-pe-header-fields
mov rax rdi
pop rdi
pop rsi
ret

new-sememe:
push rbx
call :alloc
xor ebx ebx
store &rax rbx
store &rax+08 rbx
store &rax+10 rbx
store &rax+18 rbx
store &rax+20 rbx
store &rax+28 rbx
pop rbx
ret

gather-header-fields:
push rax
push rbx
push rcx
push rdx
movi ecx :elf-header-field-list
gather-header-fields-loop:
loadb edx &rcx+02
or edx edx
je :gather-header-fields-done
push rsi
loadb eax &rcx
mov rbx rsi
add rbx rax
loadb eax &rcx+01
mov rsi rdi
add rsi rax
call :memcpy
pop rsi
addi rcx 03 00 00 00
jmp :gather-header-fields-loop
gather-header-fields-done:
pop rdx
pop rcx
pop rbx
pop rax
ret

gather-pe-header-fields:
push rax
push rbx
push rdx
movi eax :pe-header-field-list
gather-pe-header-fields-loop:
load ebx &rax
or ebx ebx
je :gather-pe-header-fields-done
mov rdx rbx
shr rdx 18
push rsi
push rbx
andi rbx ff ff 00 00
add rsi rbx
pop rbx
shr rbx 10
andi rbx ff 00 00 00
add rbx rdi
push rbx
mov rbx rsi
pop rsi
call :memcpy
pop rsi
addi rax 04 00 00 00
jmp :gather-pe-header-fields-loop
gather-pe-header-fields-done:
pop rdx
pop rbx
pop rax
ret

append-member-start:
push rbx
push rdx
call :append-byte
xor ebx ebx
movi edx 10 00 00 00
append-member-start-position:
call :append-byte
subi rdx 01 00 00 00
jne :append-member-start-position
pop rdx
pop rbx
ret

append-comment-chars:
push rbx
push rcx
push rdx
mov rcx rbx
add rdx rbx
movi ebx 23 00 00 00
call :append-byte
movi ebx 20 00 00 00
call :append-byte
append-comment-chars-loop:
cmp rcx rdx
jae :append-comment-chars-done
loadb ebx &rcx
cmpi ebx 20 00 00 00
jb :append-comment-chars-dot
cmpi ebx 7f 00 00 00
jb :append-comment-chars-byte
append-comment-chars-dot:
movi ebx 2e 00 00 00
append-comment-chars-byte:
call :append-byte
addi rcx 01 00 00 00
jmp :append-comment-chars-loop
append-comment-chars-done:
pop rdx
pop rcx
pop rbx
ret

seal-data-sememe:
push rbx
push rcx
push rdx
push rsi
push rdi
mov rcx rbx
xor ebx ebx
call :append-byte
call :fill-of-dynarray
mov rdx rax
mov rdi rsi
mov rsi rax
addi rsi 30 00 00 00
call :new-sememe
store &rax+28 rcx
mov rsi rax
addi rsi 30 00 00 00
load rbx &rdi+18
call :memcpy
mov rsi rdi
call :release-dynarray
pop rdi
pop rsi
pop rdx
pop rcx
pop rbx
ret

check-for-string:
push rbx
push rdx
add rdx rbx
check-for-string-loop:
cmp rbx rdx
jae :check-for-string-none
call :measure-string-run
cmpi eax 04 00 00 00
jae :check-for-string-found
add rbx rax
addi rbx 01 00 00 00
jmp :check-for-string-loop
check-for-string-found:
movi eax 01 00 00 00
jmp :check-for-string-done
check-for-string-none:
xor eax eax
check-for-string-done:
pop rdx
pop rbx
ret

append-mixed-members:
push rax
push rbx
push rcx
push rdx
add rdx rbx
append-mixed-members-loop:
cmp rbx rdx
jae :append-mixed-members-done
call :measure-string-run
cmpi eax 04 00 00 00
jb :append-mixed-members-byte
mov rcx rax
call :append-string-member
add rbx rcx
jmp :append-mixed-members-loop
append-mixed-members-byte:
push rdx
movi edx 01 00 00 00
call :append-hex-members
pop rdx
addi rbx 01 00 00 00
jmp :append-mixed-members-loop
append-mixed-members-done:
pop rdx
pop rcx
pop rbx
pop rax
ret

append-hex-members:
push rbx
push rcx
push rdx
mov rcx rbx
add rdx rbx
append-hex-members-loop:
cmp rcx rdx
jae :append-hex-members-done
movi ebx 06 00 00 00
call :append-member-start
loadb ebx &rcx
call :append-hex-byte
xor ebx ebx
call :append-byte
addi rcx 01 00 00 00
jmp :append-hex-members-loop
append-hex-members-done:
pop rdx
pop rcx
pop rbx
ret

append-ascii-comment:
push rax
push rbx
push rdx
push rbx
movi ebx 07 00 00 00
call :append-member-start
movi eax 10 00 00 00
sub rax rdx
push rdx
mov rdx rax
add rdx rax
add rdx rax
call :append-spaces
pop rdx
pop rbx
call :append-comment-chars
xor ebx ebx
call :append-byte
pop rdx
pop rbx
pop rax
ret

text-sememe:
push rbx
push rcx
push rdx
push rsi
push rdi
mov rdi rsi
call :string-size
mov rcx rax
mov rsi rax
addi rsi 30 00 00 00
call :new-sememe
storeb &rax bl
mov rsi rax
add rsi rdx
mov rbx rdi
mov rdx rcx
call :memcpy
add rsi rcx
xor ecx ecx
storeb &rsi cl
pop rdi
pop rsi
pop rdx
pop rcx
pop rbx
ret

measure-string-run:
push rcx
mov rcx rbx
measure-string-run-loop:
cmp rcx rdx
jae :measure-string-run-done
loadb eax &rcx
cmpi eax 20 00 00 00
jb :measure-string-run-done
cmpi eax 7e 00 00 00
ja :measure-string-run-done
cmpi eax 22 00 00 00
je :measure-string-run-done
cmpi eax 23 00 00 00
je :measure-string-run-done
addi rcx 01 00 00 00
jmp :measure-string-run-loop
measure-string-run-done:
mov rax rcx
sub rax rbx
pop rcx
ret

append-string-member:
push rbx
push rcx
push rbx
movi ebx 07 00 00 00
call :append-member-start
movi ebx 22 00 00 00
call :append-byte
pop rbx
append-string-member-loop:
or rcx rcx
je :append-string-member-close
push rbx
loadb ebx &rbx
call :append-byte
pop rbx
addi rbx 01 00 00 00
subi rcx 01 00 00 00
jmp :append-string-member-loop
append-string-member-close:
movi ebx 22 00 00 00
call :append-byte
xor ebx ebx
call :append-byte
pop rcx
pop rbx
ret
