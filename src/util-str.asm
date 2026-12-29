append-path-components:
push rax
push rbx
push rcx
push rdx
mov rdx rsi
append-path-components-loop:
loadb eax &rbx
or eax eax
je :append-path-components-done
cmpi eax 2f 00 00 00
jne :append-path-components-measure
addi rbx 01 00 00 00
jmp :append-path-components-loop
append-path-components-measure:
xor ecx ecx
append-path-components-scan:
addi rcx 01 00 00 00
mov rax rbx
add rax rcx
loadb eax &rax
or eax eax
je :append-path-components-classify
cmpi eax 2f 00 00 00
jne :append-path-components-scan
append-path-components-classify:
loadb eax &rbx
cmpi eax 2e 00 00 00
jne :append-path-components-separate
cmpi rcx 01 00 00 00
je :append-path-components-next
cmpi rcx 02 00 00 00
jne :append-path-components-separate
loadb eax &rbx+01
cmpi eax 2e 00 00 00
je :parent-directory-fault
append-path-components-separate:
cmp rsi rdx
je :append-path-components-copy
movi eax 2f 00 00 00
storeb &rsi al
addi rsi 01 00 00 00
append-path-components-copy:
push rdx
mov rdx rcx
call :memcpy
pop rdx
add rsi rcx
append-path-components-next:
add rbx rcx
jmp :append-path-components-loop
append-path-components-done:
pop rdx
pop rcx
pop rbx
pop rax
ret
parent-directory-fault:
movi esi 02 00 00 00
movi ebx :invalid-file-name-str
xor edx edx
jmp :err-fatal
invalid-file-name-str:
db "usage fault: invalid file name" 00

string-size:
push rbx
push rdx
mov rdx rsi
string-size-loop:
loadb ebx &rdx
addi rdx 01 00 00 00
or ebx ebx
jne :string-size-loop
mov rax rdx
sub rax rsi
pop rdx
pop rbx
ret

string-equal:
push rbx
push rcx
push rdx
mov rdx rsi
string-equal-loop:
loadb eax &rdx
loadb ecx &rbx
cmp eax ecx
jne :string-equal-differ
addi rdx 01 00 00 00
addi rbx 01 00 00 00
or eax eax
jne :string-equal-loop
movi eax 01 00 00 00
jmp :string-equal-done
string-equal-differ:
xor eax eax
string-equal-done:
pop rdx
pop rcx
pop rbx
ret

skip-text:
push rbx
push rcx
skip-text-loop:
loadb eax &rbx
or eax eax
je :skip-text-matched
cmp rsi rdx
jae :skip-text-differ
loadb ecx &rsi
cmp eax ecx
jne :skip-text-differ
addi rsi 01 00 00 00
addi rbx 01 00 00 00
jmp :skip-text-loop
skip-text-matched:
movi eax 01 00 00 00
jmp :skip-text-done
skip-text-differ:
xor eax eax
skip-text-done:
pop rcx
pop rbx
ret

index-of-string-in-list:
push rbx
push rcx
mov rbx rdx
xor ecx ecx
index-of-string-in-list-loop:
loadb eax &rbx
or eax eax
je :index-of-string-in-list-missing
call :string-equal
or eax eax
jne :index-of-string-in-list-found
index-of-string-in-list-skip:
loadb eax &rbx
addi rbx 01 00 00 00
or eax eax
jne :index-of-string-in-list-skip
addi rcx 01 00 00 00
jmp :index-of-string-in-list-loop
index-of-string-in-list-found:
mov rax rcx
jmp :index-of-string-in-list-done
index-of-string-in-list-missing:
xor eax eax
not rax
index-of-string-in-list-done:
pop rcx
pop rbx
ret

utf8-char-count:
push rbx
push rsi
xor eax eax
utf8-char-count-loop:
loadb ebx &rsi
addi rsi 01 00 00 00
or ebx ebx
je :utf8-char-count-done
andi ebx c0 00 00 00
cmpi ebx 80 00 00 00
je :utf8-char-count-loop
addi rax 01 00 00 00
jmp :utf8-char-count-loop
utf8-char-count-done:
pop rsi
pop rbx
ret
