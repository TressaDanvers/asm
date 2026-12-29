encode-instruction:
cmpi ebx 03 00 00 00
jb :encode-bare
cmpi ebx 05 00 00 00
jb :encode-stack
je :encode-call
cmpi ebx 06 00 00 00
je :encode-jump
cmpi ebx 0f 00 00 00
jb :encode-group
je :encode-move-immediate
cmpi ebx 16 00 00 00
jb :encode-immediate
cmpi ebx 1d 00 00 00
jb :encode-registers
cmpi ebx 21 00 00 00
jb :encode-memory
cmpi ebx 2b 00 00 00
jb :encode-branch
cmpi ebx 3d 00 00 00
jb :encode-float
cmpi ebx 41 00 00 00
jb :encode-float-memory
jmp :encode-float

encode-bare:
push rax
push rbx
push rdx
call :opcode-entry
mov rbx rdx
call :write-optional-byte
mov rbx rax
call :write-byte
pop rdx
pop rbx
pop rax
ret

encode-stack:
push rax
push rbx
push rdx
call :opcode-entry
call :write-rex
loadb ebx &rdi+03
andi ebx 07 00 00 00
add rbx rax
call :write-byte
pop rdx
pop rbx
pop rax
ret

encode-call:
push rax
push rbx
push rdx
call :opcode-entry
mov rbx rax
call :write-byte
load rbx &rdi+08
movi edx 04 00 00 00
call :write-value
pop rdx
pop rbx
pop rax
ret

encode-jump:
push rax
push rbx
push rdx
loadb eax &rdi+01
or eax eax
je :encode-jump-relative
call :write-rex
movi ebx ff 00 00 00
call :write-byte
cmpi eax 01 00 00 00
jne :encode-jump-memory
loadb ebx &rdi+03
andi ebx 07 00 00 00
addi rbx e0 00 00 00
call :write-byte
jmp :encode-jump-done
encode-jump-memory:
movi ebx 20 00 00 00
call :write-address
jmp :encode-jump-done
encode-jump-relative:
movi ebx eb 00 00 00
movi edx 01 00 00 00
loadb eax &rdi+07
cmpi eax 01 00 00 00
je :encode-jump-distance
movi ebx e9 00 00 00
movi edx 04 00 00 00
encode-jump-distance:
call :write-byte
load rbx &rdi+08
call :write-value
encode-jump-done:
pop rdx
pop rbx
pop rax
ret

encode-group:
push rax
push rbx
push rdx
call :opcode-entry
mov rdx rbx
call :write-prefixes
movi ebx f7 00 00 00
cmpi rdx 0c 00 00 00
jb :encode-group-opcode
movi ebx d1 00 00 00
loadb edx &rdi+07
cmpi edx 01 00 00 00
je :encode-group-opcode
movi ebx c1 00 00 00
encode-group-opcode:
call :write-sized-opcode
mov rdx rbx
loadb ebx &rdi+03
andi ebx 07 00 00 00
add rbx rax
call :write-byte
cmpi rdx c1 00 00 00
jne :encode-group-done
load rbx &rdi+08
call :write-byte
encode-group-done:
pop rdx
pop rbx
pop rax
ret

encode-move-immediate:
push rax
push rbx
push rdx
call :write-prefixes
loadb eax &rdi+02
loadb ebx &rdi+07
or eax eax
jne :encode-move-immediate-sized
cmpi ebx 01 00 00 00
je :encode-move-immediate-double
movi edx 08 00 00 00
cmpi ebx 02 00 00 00
jne :encode-move-immediate-plain
movi ebx c7 00 00 00
call :write-byte
movi ebx c0 00 00 00
movi edx 04 00 00 00
jmp :encode-move-immediate-register
encode-move-immediate-sized:
cmpi eax 01 00 00 00
je :encode-move-immediate-double
movi edx 02 00 00 00
cmpi eax 02 00 00 00
je :encode-move-immediate-plain
movi ebx b0 00 00 00
movi edx 01 00 00 00
jmp :encode-move-immediate-register
encode-move-immediate-double:
movi edx 04 00 00 00
encode-move-immediate-plain:
movi ebx b8 00 00 00
encode-move-immediate-register:
loadb eax &rdi+03
andi eax 07 00 00 00
add rbx rax
call :write-byte
load rbx &rdi+08
call :write-value
pop rdx
pop rbx
pop rax
ret

encode-immediate:
push rax
push rbx
push rdx
call :opcode-entry
call :write-prefixes
push rax
movi ebx 80 00 00 00
movi edx 01 00 00 00
loadb eax &rdi+02
cmpi eax 03 00 00 00
je :encode-immediate-opcode
movi ebx 83 00 00 00
loadb eax &rdi+07
cmpi eax 01 00 00 00
je :encode-immediate-opcode
movi ebx 81 00 00 00
movi edx 04 00 00 00
loadb eax &rdi+02
cmpi eax 02 00 00 00
jne :encode-immediate-opcode
movi edx 02 00 00 00
encode-immediate-opcode:
pop rax
call :write-byte
loadb ebx &rdi+03
andi ebx 07 00 00 00
add rbx rax
call :write-byte
load rbx &rdi+08
call :write-value
pop rdx
pop rbx
pop rax
ret

encode-registers:
push rax
push rbx
push rdx
call :opcode-entry
call :write-prefixes
mov rbx rax
call :write-sized-opcode
loadb ebx &rdi+04
andi ebx 07 00 00 00
shl rbx 03
loadb eax &rdi+03
andi eax 07 00 00 00
add rbx rax
addi rbx c0 00 00 00
call :write-byte
pop rdx
pop rbx
pop rax
ret

encode-memory:
push rax
push rbx
push rdx
call :opcode-entry
call :write-prefixes
mov rbx rdx
call :write-optional-byte
mov rbx rax
call :write-sized-opcode
loadb ebx &rdi+03
andi ebx 07 00 00 00
shl rbx 03
call :write-address
pop rdx
pop rbx
pop rax
ret

encode-branch:
push rax
push rbx
push rdx
call :opcode-entry
movi edx 01 00 00 00
loadb ebx &rdi+07
cmpi ebx 01 00 00 00
je :encode-branch-opcode
movi ebx 0f 00 00 00
call :write-byte
addi rax 10 00 00 00
movi edx 04 00 00 00
encode-branch-opcode:
mov rbx rax
call :write-byte
load rbx &rdi+08
call :write-value
pop rdx
pop rbx
pop rax
ret

encode-float:
push rax
push rbx
push rdx
call :opcode-entry
mov rbx rdx
call :write-optional-byte
call :write-rex
movi ebx 0f 00 00 00
call :write-byte
mov rbx rax
call :write-byte
loadb ebx &rdi+03
andi ebx 07 00 00 00
shl rbx 03
loadb eax &rdi+04
andi eax 07 00 00 00
add rbx rax
addi rbx c0 00 00 00
call :write-byte
pop rdx
pop rbx
pop rax
ret

encode-float-memory:
push rax
push rbx
push rdx
call :opcode-entry
mov rbx rdx
call :write-optional-byte
call :write-rex
movi ebx 0f 00 00 00
call :write-byte
mov rbx rax
call :write-byte
loadb ebx &rdi+03
andi ebx 07 00 00 00
shl rbx 03
call :write-address
pop rdx
pop rbx
pop rax
ret

write-address:
push rax
push rbx
push rdx
loadb eax &rdi+04
andi eax 07 00 00 00
loadb edx &rdi+07
or edx edx
jne :write-address-modrm
cmpi eax 05 00 00 00
jne :write-address-modrm
movi edx 01 00 00 00
write-address-modrm:
add rbx rax
mov rax rdx
shl rax 06
add rbx rax
call :write-byte
loadb eax &rdi+04
andi eax 07 00 00 00
cmpi eax 04 00 00 00
jne :write-address-displacement
movi ebx 24 00 00 00
call :write-byte
write-address-displacement:
or edx edx
je :write-address-done
cmpi edx 02 00 00 00
jne :write-address-value
movi edx 04 00 00 00
write-address-value:
load rbx &rdi+08
call :write-value
write-address-done:
pop rdx
pop rbx
pop rax
ret

write-prefixes:
push rax
push rbx
loadb eax &rdi+02
cmpi eax 02 00 00 00
jne :write-prefixes-rex
movi ebx 66 00 00 00
call :write-byte
write-prefixes-rex:
pop rbx
pop rax
jmp :write-rex

write-rex:
push rax
push rbx
call :rex-of
or rax rax
je :write-rex-done
mov rbx rax
call :write-byte
write-rex-done:
pop rbx
pop rax
ret

write-sized-opcode:
push rax
push rbx
loadb eax &rdi+02
cmpi eax 03 00 00 00
jne :write-sized-opcode-byte
subi rbx 01 00 00 00
write-sized-opcode-byte:
call :write-byte
pop rbx
pop rax
ret

write-optional-byte:
or rbx rbx
jne :write-byte
ret

write-value:
push rbx
push rdx
write-value-loop:
call :write-byte
shr rbx 08
subi rdx 01 00 00 00
jne :write-value-loop
pop rdx
pop rbx
ret

write-byte:
storeb &rsi bl
addi rsi 01 00 00 00
ret

opcode-entry:
push rbx
add rbx rbx
movi edx :opcode-list
add rdx rbx
loadb eax &rdx+01
loadb edx &rdx
pop rbx
ret

opcode-list:
db 00 00 00 C3 0F 05 00 50 00 58 00 E8 00 E9
db 00 D0 00 E0 00 E8 00 F0 00 F8
db 00 E0 00 E8 00 F8
db 00 B8
db 00 F8 00 C0 00 C8 00 E0 00 E8 00 F0
db 00 89 00 01 00 29 00 21 00 09 00 31 00 39
db 00 8B 0F B6 00 89 00 89
db 00 74 00 75 00 7C 00 7D 00 7E 00 7F 00 72 00 73 00 76 00 77
db F3 10 F3 58 F3 5C F3 59 F3 5E
db F2 10 F2 58 F2 5C F2 59 F2 5E
db 00 2E 66 2E F2 5A F2 2C F3 5A F3 2C F2 2A F3 2A
db F3 10 F3 11 F2 10 F2 11
db F3 51 F2 51 F3 5D F2 5D F3 5F F2 5F
db 00 54 66 54 00 57 66 57
db 00 00
