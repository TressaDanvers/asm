test-round-trip-localized:
push rax
push rbx
push rcx
push rdx
push rsi
push rdi
push rbp
push rax
movi esi :test-source
call :test-assemble-named
mov rdi rax
mov rsi rdx
call :release-references
mov rsi rdi
call :test-store-expected
xor edx edx
call :test-disassemble
mov rbp rdx
call :release-dynarray
mov rsi rax
call :test-reassemble
mov rsi rax
call :release-references
pop rax
movi edx 01 00 00 00
xor ebx ebx
call :test-compare
or rbp rbp
je :test-round-trip-localized-done
call :test-mismatch
test-round-trip-localized-done:
pop rbp
pop rdi
pop rsi
pop rdx
pop rcx
pop rbx
pop rax
ret

test-round-trip-symbolized:
push rax
push rbx
push rcx
push rdx
push rsi
push rdi
push rbp
push rax
movi esi :test-source
call :test-assemble-named
mov rsi rax
mov rbp rdx
call :test-store-expected
mov rbx rbp
call :test-disassemble-symbolized
call :release-dynarray
mov rsi rax
call :test-reassemble
mov rsi rbp
mov rbx rax
call :test-symbols-equal
mov rdi rax
call :release-references
mov rsi rbx
call :release-references
mov rbp rdi
pop rax
movi edx 01 00 00 00
xor ebx ebx
call :test-compare
or rbp rbp
jne :test-round-trip-symbolized-done
call :test-mismatch
test-round-trip-symbolized-done:
pop rbp
pop rdi
pop rsi
pop rdx
pop rcx
pop rbx
pop rax
ret

test-disassemble-symbolized:
push rbx
push rcx
push rdx
push rsi
push rdi
mov rdi rsi
mov rsi rbx
call :generate-symbols
mov rsi rax
push rsi
call :fill-of-dynarray
mov rbx rax
load rdx &rdi+08
movi ecx :test-file-name-str
load rsi &rsi+18
call :symbol-analysis
mov rdx rax
push rdx
mov rsi rdi
call :test-disassemble
pop rsi
call :release-dynarray
pop rsi
call :release-dynarray
pop rdi
pop rsi
pop rdx
pop rcx
pop rbx
ret

test-disassemble:
push rbx
push rsi
push rdi
mov rbx rsi
load rsi &rbx+18
load rbx &rbx+08
call :binary-analysis
mov rsi rax
call :test-count-data
mov rdi rax
call :generate-assembly
call :release-references
mov rsi rax
xor ebx ebx
call :append-byte
mov rax rsi
mov rdx rdi
pop rdi
pop rsi
pop rbx
ret

test-reassemble:
push rdx
push rsi
push rsi
load rsi &rsi+18
call :test-assemble-named
mov rsi rax
call :test-store-output
call :release-dynarray
pop rsi
call :release-dynarray
mov rax rdx
pop rsi
pop rdx
ret

test-symbols-equal:
push rbx
push rcx
push rdx
push rsi
push rdi
call :generate-symbols
mov rdi rax
mov rsi rbx
call :generate-symbols
mov rcx rax
mov rsi rdi
call :fill-of-dynarray
mov rdx rax
mov rsi rcx
call :fill-of-dynarray
cmp rax rdx
jne :test-symbols-differ
load rsi &rcx+18
load rbx &rdi+18
call :bytes-equal
jmp :test-symbols-release
test-symbols-differ:
xor eax eax
test-symbols-release:
mov rsi rdi
call :release-dynarray
mov rsi rcx
call :release-dynarray
pop rdi
pop rsi
pop rdx
pop rcx
pop rbx
ret

test-count-data:
push rbx
push rcx
xor ebx ebx
xor ecx ecx
test-count-data-sememe:
call :fill-of-dynarray
cmp rbx rax
jae :test-data-counted
call :load-reference-in-dynarray
addi rbx 01 00 00 00
loadb eax &rax
or eax eax
jne :test-count-data-sememe
addi rcx 01 00 00 00
jmp :test-count-data-sememe
test-data-counted:
mov rax rcx
pop rcx
pop rbx
ret
