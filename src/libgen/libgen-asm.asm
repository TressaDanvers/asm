generate-assembly:
push rbx
movi ebx :emit-assembly
call :generate-code
pop rbx
ret

emit-assembly:
push rbx
push rdx
loadb ebx &rdi
cmpi ebx ff 00 00 00
je :emit-assembly-label
cmpi ebx fe 00 00 00
je :emit-assembly-resolved-label
cmpi ebx fd 00 00 00
je :emit-assembly-file
movi edx :mnemonic-str-list
call :append-list-string
or ebx ebx
je :emit-assembly-data
cmpi ebx 4b 00 00 00
je :emit-assembly-header
cmpi ebx 4c 00 00 00
je :emit-assembly-header
call :append-operands
call :append-label-comment
jmp :emit-assembly-line
emit-assembly-data:
call :append-members
jmp :emit-assembly-line
emit-assembly-header:
movi edx 3b 00 00 00
cmpi ebx 4b 00 00 00
je :emit-assembly-header-bytes
movi edx 14 00 00 00
emit-assembly-header-bytes:
mov rbx rdi
addi rbx 30 00 00 00
call :append-hex-list
jmp :emit-assembly-line
emit-assembly-file:
movi ebx :file-comment-str
call :append-string
mov rbx rdi
addi rbx 01 00 00 00
call :append-string
jmp :emit-assembly-line
emit-assembly-label:
mov rbx rdi
addi rbx 11 00 00 00
call :append-string
movi ebx 3a 00 00 00
call :append-byte
jmp :emit-assembly-line
emit-assembly-resolved-label:
movi ebx :definition-comment-str
call :append-string
mov rbx rdi
addi rbx 11 00 00 00
call :append-string
emit-assembly-line:
movi ebx 0a 00 00 00
call :append-byte
pop rdx
pop rbx
ret
definition-comment-str:
db "# " 00

append-operands:
push rax
push rbx
push rcx
loadb ebx &rdi
add rbx rbx
movi eax :mnemonic-operand-list
add rax rbx
xor ecx ecx
append-operands-loop:
loadb ebx &rax
or ebx ebx
je :append-operands-done
call :append-operand
addi rax 01 00 00 00
addi rcx 01 00 00 00
cmpi rcx 02 00 00 00
jb :append-operands-loop
append-operands-done:
pop rcx
pop rbx
pop rax
ret

append-members:
push rbx
push rdx
mov rdx rdi
addi rdx 30 00 00 00
append-members-loop:
loadb ebx &rdx
or ebx ebx
je :append-members-done
movi ebx 20 00 00 00
call :append-byte
mov rbx rdx
addi rbx 11 00 00 00
call :append-string
push rsi
mov rsi rdx
call :advance-member
mov rdx rsi
pop rsi
jmp :append-members-loop
append-members-done:
pop rdx
pop rbx
ret

append-label-comment:
push rax
push rbx
push rdx
loadb eax &rdi+05
cmpi eax 02 00 00 00
jne :append-label-comment-done
movi ebx :reference-comment-str
call :append-string
call :append-value-operand
movi ebx :equals-str
call :append-string
mov rbx rdi
addi rbx 30 00 00 00
call :append-string
append-label-comment-done:
pop rdx
pop rbx
pop rax
ret
reference-comment-str:
db " #" 00
equals-str:
db " = " 00

append-operand:
cmpi ebx 20 00 00 00
jb :append-register-operand
je :append-memory-operand
cmpi ebx 60 00 00 00
jne :append-value-operand
push rbx
loadb ebx &rdi+01
cmpi ebx 01 00 00 00
pop rbx
jb :append-value-operand
ja :append-memory-operand
jmp :append-target-register

append-register-operand:
push rax
push rbx
push rdx
loadb edx &rdi+02
loadb eax &rdi+03
or rcx rcx
je :append-register-operand-name
push rax
call :first-operand-spec
cmpi eax 20 00 00 00
pop rax
jae :append-register-operand-name
loadb eax &rdi+04
cmpi ebx 0f 00 00 00
je :append-register-operand-name
movi edx 04 00 00 00
cmpi ebx 10 00 00 00
je :append-register-operand-name
movi edx 01 00 00 00
append-register-operand-name:
shl rdx 04
add rdx rax
movi ebx 20 00 00 00
call :append-byte
mov rbx rdx
movi edx :register-str-list
call :append-list-string
pop rdx
pop rbx
pop rax
ret

append-target-register:
push rbx
push rdx
movi ebx 20 00 00 00
call :append-byte
loadb ebx &rdi+03
movi edx :register-str-list
call :append-list-string
pop rdx
pop rbx
ret

append-memory-operand:
push rax
push rbx
push rdx
movi ebx :address-str
call :append-string
loadb ebx &rdi+04
movi edx :register-str-list
call :append-list-string
loadb eax &rdi+07
or eax eax
je :append-memory-operand-done
movi ebx 2b 00 00 00
call :append-byte
movi edx 01 00 00 00
cmpi eax 01 00 00 00
je :append-memory-operand-displacement
movi edx 04 00 00 00
append-memory-operand-displacement:
load rbx &rdi+08
call :append-hex-digits
append-memory-operand-done:
pop rdx
pop rbx
pop rax
ret
address-str:
db " &" 00

append-value-operand:
push rax
push rbx
push rdx
loadb eax &rdi+05
cmpi eax 01 00 00 00
je :append-value-operand-name
call :value-size
mov rdx rax
load rbx &rdi+08
push rbx
mov rbx rsp
call :append-hex-list
pop rbx
jmp :append-value-operand-done
append-value-operand-name:
movi ebx :reference-str
call :append-string
mov rbx rdi
addi rbx 30 00 00 00
call :append-string
append-value-operand-done:
pop rdx
pop rbx
pop rax
ret
reference-str:
db " :" 00

value-size:
push rbx
push rcx
loadb ebx &rdi
add rbx rbx
movi eax :mnemonic-operand-list
add rbx rax
loadb eax &rbx+01
or eax eax
jne :value-size-spec
loadb eax &rbx
value-size-spec:
mov rbx rax
movi eax 01 00 00 00
cmpi ebx 41 00 00 00
je :value-size-done
movi eax 04 00 00 00
cmpi ebx 42 00 00 00
jb :value-size-done
cmpi ebx 60 00 00 00
je :value-size-done
loadb ecx &rdi+02
call :immediate-size
value-size-done:
pop rcx
pop rbx
ret

append-hex-digits:
push rbx
push rdx
append-hex-digits-loop:
push rbx
andi ebx ff 00 00 00
call :append-hex-byte
pop rbx
shr rbx 08
subi rdx 01 00 00 00
jne :append-hex-digits-loop
pop rdx
pop rbx
ret

append-list-string:
push rbx
push rcx
push rdx
mov rcx rbx
append-list-string-find:
or rcx rcx
je :append-list-string-found
append-list-string-skip:
loadb ebx &rdx
addi rdx 01 00 00 00
or ebx ebx
jne :append-list-string-skip
subi rcx 01 00 00 00
jmp :append-list-string-find
append-list-string-found:
mov rbx rdx
call :append-string
pop rdx
pop rcx
pop rbx
ret
