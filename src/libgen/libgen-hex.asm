generate-hex:
push rbx
movi ebx :emit-hex
call :generate-code
call :append-hex-padding
pop rbx
ret

emit-hex:
push rax
loadb eax &rdi
cmpi eax fd 00 00 00
je :emit-hex-text
cmpi eax fe 00 00 00
emit-hex-text:
pop rax
je :emit-assembly
push rax
push rbx
push rdx
push rsi
mov rsi rdx
call :encode-sememe
pop rsi
mov rbx rax
call :append-hex-column
call :emit-assembly
call :append-hex-rows
pop rdx
pop rbx
pop rax
ret

append-hex-padding:
push rbx
push rcx
push rdx
push rsi
call :image-padding
mov rsi rax
or rcx rcx
je :append-hex-padding-done
xor edx edx
append-hex-padding-loop:
xor ebx ebx
call :append-hex-byte
addi rdx 01 00 00 00
movi ebx 20 00 00 00
cmpi edx 0a 00 00 00
jb :append-hex-padding-separate
movi ebx 0a 00 00 00
xor edx edx
append-hex-padding-separate:
call :append-byte
subi rcx 01 00 00 00
jne :append-hex-padding-loop
movi ebx 0a 00 00 00
call :append-byte
append-hex-padding-done:
mov rax rsi
pop rsi
pop rdx
pop rcx
pop rbx
ret

append-hex-column:
push rbx
push rcx
xor ecx ecx
append-hex-column-slot:
cmp rcx rdx
jae :append-hex-column-blank
push rbx
add rbx rcx
loadb ebx &rbx
call :append-hex-byte
pop rbx
jmp :append-hex-column-gap
append-hex-column-blank:
push rbx
movi ebx 20 00 00 00
call :append-byte
call :append-byte
pop rbx
append-hex-column-gap:
push rbx
movi ebx 20 00 00 00
call :append-byte
pop rbx
addi rcx 01 00 00 00
cmpi rcx 0a 00 00 00
jb :append-hex-column-slot
movi ebx 23 00 00 00
call :append-byte
movi ebx 20 00 00 00
call :append-byte
pop rcx
pop rbx
ret

append-hex-rows:
push rbx
push rdx
append-hex-rows-loop:
cmpi rdx 0a 00 00 00
jbe :append-hex-rows-done
addi rbx 0a 00 00 00
subi rdx 0a 00 00 00
call :append-hex-row
jmp :append-hex-rows-loop
append-hex-rows-done:
pop rdx
pop rbx
ret

append-hex-row:
push rbx
push rdx
cmpi rdx 0a 00 00 00
jbe :append-hex-row-bytes
movi edx 0a 00 00 00
append-hex-row-bytes:
push rbx
loadb ebx &rbx
call :append-hex-byte
pop rbx
addi rbx 01 00 00 00
subi rdx 01 00 00 00
call :append-hex-list
movi ebx 0a 00 00 00
call :append-byte
pop rdx
pop rbx
ret
