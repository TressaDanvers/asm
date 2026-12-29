generate-symbols:
push rbx
push rcx
push rdx
push rsi
push rdi
mov rdi rsi
call :name-column-width
mov rcx rax
movi esi 01 00 00 00
call :new-dynarray
mov rsi rax
call :append-symbols-header
xor edx edx
generate-symbols-loop:
push rsi
mov rsi rdi
call :fill-of-dynarray
cmp rdx rax
jae :generate-symbols-done
mov rbx rdx
call :load-reference-in-dynarray
pop rsi
call :append-symbol-row
addi rdx 01 00 00 00
jmp :generate-symbols-loop
generate-symbols-done:
pop rsi
mov rax rsi
pop rdi
pop rsi
pop rdx
pop rcx
pop rbx
ret

name-column-width:
push rbx
push rcx
movi ecx 04 00 00 00
xor ebx ebx
name-column-width-loop:
call :fill-of-dynarray
cmp rbx rax
jae :name-column-width-done
call :load-reference-in-dynarray
addi rbx 01 00 00 00
call :symbol-name-width
cmp rax rcx
jbe :name-column-width-loop
mov rcx rax
jmp :name-column-width-loop
name-column-width-done:
mov rax rcx
addi rax 02 00 00 00
pop rcx
pop rbx
ret

append-symbols-header:
push rbx
push rdx
movi ebx :header-start-str
call :append-string
mov rdx rcx
subi rdx 05 00 00 00
call :append-spaces
movi ebx :header-end-str
call :append-string
pop rdx
pop rbx
ret
header-start-str:
db "kind,       name," 00
header-end-str:
db "address,  target" 0A 00

append-symbol-row:
push rax
push rbx
push rdx
push rdi
mov rdi rax
loadb ebx &rdi
movi edx :kind-str-list
call :append-list-string
call :append-symbol-name
movi ebx 2c 00 00 00
call :append-byte
mov rax rdi
call :symbol-name-width
mov rdx rcx
sub rdx rax
subi rdx 01 00 00 00
call :append-spaces
load rbx &rdi+01
call :append-address
loadb ebx &rdi
or ebx ebx
je :append-symbol-row-end
movi ebx :separator-str
call :append-string
load rbx &rdi+09
call :append-address
append-symbol-row-end:
movi ebx 0a 00 00 00
call :append-byte
pop rdi
pop rdx
pop rbx
pop rax
ret
kind-str-list:
db "file,       " 00
db "definition, " 00
db "use,        " 00
db "import,     " 00
separator-str:
db ", " 00

append-symbol-name:
push rbx
loadb ebx &rdi
or ebx ebx
je :append-symbol-name-quoted
mov rbx rdi
addi rbx 11 00 00 00
call :append-string
pop rbx
ret
append-symbol-name-quoted:
movi ebx 22 00 00 00
call :append-byte
mov rbx rdi
addi rbx 11 00 00 00
call :append-string
movi ebx 22 00 00 00
call :append-byte
pop rbx
ret

symbol-name-width:
push rdx
push rsi
loadb edx &rax
mov rsi rax
addi rsi 11 00 00 00
call :string-size
subi rax 01 00 00 00
or edx edx
jne :symbol-name-width-done
addi rax 02 00 00 00
symbol-name-width-done:
pop rsi
pop rdx
ret

append-address:
push rax
push rbx
push rdx
mov rax rbx
movi ebx :hex-prefix-str
call :append-string
mov rbx rax
shr rbx 18
movi edx 03 00 00 00
append-address-measure:
or rbx rbx
je :append-address-align
addi rdx 01 00 00 00
shr rbx 08
jmp :append-address-measure
append-address-align:
movi ebx 08 00 00 00
sub rbx rdx
append-address-shift:
or rbx rbx
je :append-address-digits
shl rax 08
subi rbx 01 00 00 00
jmp :append-address-shift
append-address-digits:
mov rbx rax
shr rbx 38
call :append-hex-byte
shl rax 08
subi rdx 01 00 00 00
jne :append-address-digits
pop rdx
pop rbx
pop rax
ret
hex-prefix-str:
db "0x" 00

append-spaces:
push rbx
push rdx
movi ebx 20 00 00 00
append-spaces-loop:
or rdx rdx
je :append-spaces-done
call :append-byte
subi rdx 01 00 00 00
jmp :append-spaces-loop
append-spaces-done:
pop rdx
pop rbx
ret
