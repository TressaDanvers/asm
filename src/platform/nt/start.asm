pe 64 86 00 14 00 00
  00 00 40 00 00 00 00 00
  00 00 04 00 03 00

entry:
mov rsi rsp
call :GetCommandLineA
mov rsi rax
call :parse-command-line
mov rsi rax
call :run
xor esi esi
jmp :exit

parse-command-line:
push rbx
push rcx
push rdx
push rsi
push rdi
call :string-size
mov rdx rax
shl rdx 03
addi rdx 10 00 00 00
push rsi
mov rsi rax
add rsi rdx
call :alloc
pop rsi
mov rdi rax
add rdx rax
xor ecx ecx
parse-command-line-argument:
call :skip-command-line-blanks
loadb eax &rsi
or eax eax
je :parse-command-line-done
mov rbx rcx
shl rbx 03
add rbx rdi
store &rbx+08 rdx
addi rcx 01 00 00 00
call :copy-command-line-argument
jmp :parse-command-line-argument
parse-command-line-done:
mov rbx rcx
shl rbx 03
add rbx rdi
xor eax eax
store &rbx+08 rax
store &rdi rcx
mov rax rdi
pop rdi
pop rsi
pop rdx
pop rcx
pop rbx
ret

copy-command-line-argument:
push rax
push rbx
push rcx
xor ecx ecx
copy-command-line-byte:
loadb eax &rsi
or eax eax
je :copy-command-line-argument-done
cmpi eax 22 00 00 00
je :copy-command-line-quote
or ecx ecx
jne :copy-command-line-store
cmpi eax 20 00 00 00
je :copy-command-line-argument-done
cmpi eax 09 00 00 00
je :copy-command-line-argument-done
copy-command-line-store:
storeb &rdx al
addi rdx 01 00 00 00
addi rsi 01 00 00 00
jmp :copy-command-line-byte
copy-command-line-quote:
movi ebx 01 00 00 00
xor ecx ebx
addi rsi 01 00 00 00
jmp :copy-command-line-byte
copy-command-line-argument-done:
xor eax eax
storeb &rdx al
addi rdx 01 00 00 00
pop rcx
pop rbx
pop rax
ret

skip-command-line-blanks:
push rax
skip-command-line-blank:
loadb eax &rsi
cmpi eax 20 00 00 00
je :skip-command-line-advance
cmpi eax 09 00 00 00
jne :skip-command-line-blanks-done
skip-command-line-advance:
addi rsi 01 00 00 00
jmp :skip-command-line-blank
skip-command-line-blanks-done:
pop rax
ret
