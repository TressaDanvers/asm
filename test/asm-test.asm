test-assemble:
push rax
push rbx
push rcx
push rdx
push rsi
push rdi
movi esi :test-source
call :test-load-graphemes
mov rbx rax
mov rsi rax
call :lexical-analysis
mov rsi rax
xor edx edx
call :semantic-analysis
call :release-references
mov rsi rbx
call :release-dynarray
mov rsi rax
call :generate-binary
call :release-references
mov rsi rdx
call :release-references
mov rsi rax
call :test-store-output
call :release-dynarray
pop rdi
pop rsi
pop rdx
pop rcx
pop rbx
pop rax
ret

test-assemble-named:
push rbx
push rsi
push rdi
subi rsp 18 00 00 00
movi eax :test-file-name-str
store &rsp rax
call :test-load-graphemes
store &rsp+10 rax
mov rsi rax
call :lexical-analysis
store &rsp+08 rax
movi esi 18 00 00 00
call :new-dynarray
mov rsi rax
mov rbx rsp
call :append-to-dynarray
xor edx edx
call :meta-semantic-analysis
mov rdi rax
call :release-dynarray
load rsi &rsp+08
call :release-references
load rsi &rsp+10
call :release-dynarray
addi rsp 18 00 00 00
mov rsi rdi
call :generate-binary
call :release-references
pop rdi
pop rsi
pop rbx
ret

test-file-name-str:
db "test.asm" 00

test-load-graphemes:
push rbx
push rcx
push rsi
mov rcx rsi
movi esi 04 00 00 00
call :new-dynarray
mov rsi rax
test-load-grapheme:
loadb ebx &rcx
or ebx ebx
je :test-graphemes-loaded
call :append-reference-to-dynarray
addi rcx 01 00 00 00
jmp :test-load-grapheme
test-graphemes-loaded:
movi ebx 0A 00 00 00
call :append-reference-to-dynarray
mov rax rsi
pop rsi
pop rcx
pop rbx
ret

test-store-expected:
push rax
push rbx
push rdx
push rsi
call :fill-of-dynarray
mov rdx rax
movi eax :test-output
movi ebx :test-expected
sub eax ebx
cmp rdx rax
jbe :test-store-expected-copy
mov rdx rax
test-store-expected-copy:
load rbx &rsi+18
movi esi :test-expected
call :memcpy
add esi edx
movi eax :test-expected-end
store &rax esi
pop rsi
pop rdx
pop rbx
pop rax
ret

test-store-output:
push rax
push rbx
push rdx
push rsi
call :fill-of-dynarray
mov rdx rax
movi eax :test-output-limit
movi ebx :test-output
sub eax ebx
cmp rdx rax
jbe :test-store-output-copy
mov rdx rax
test-store-output-copy:
load rbx &rsi+18
movi esi :test-output
call :memcpy
add esi edx
movi eax :test-output-end
store &rax esi
pop rsi
pop rdx
pop rbx
pop rax
ret
