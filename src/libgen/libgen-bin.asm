generate-binary:
push rbx
movi ebx :emit-binary
call :generate-code
call :append-binary-padding
pop rbx
ret

emit-binary:
push rax
push rbx
push rdx
push rsi
mov rsi rdx
call :encode-sememe
pop rsi
mov rbx rax
call :append-bytes
pop rdx
pop rbx
pop rax
ret

append-binary-padding:
push rbx
push rcx
push rsi
call :image-padding
mov rsi rax
xor ebx ebx
append-binary-padding-loop:
or rcx rcx
je :append-binary-padding-done
call :append-byte
subi rcx 01 00 00 00
jmp :append-binary-padding-loop
append-binary-padding-done:
mov rax rsi
pop rsi
pop rcx
pop rbx
ret

append-bytes:
push rbx
push rdx
add rdx rbx
append-bytes-loop:
cmp rbx rdx
jae :append-bytes-done
call :append-to-dynarray
addi rbx 01 00 00 00
jmp :append-bytes-loop
append-bytes-done:
pop rdx
pop rbx
ret
