decode-at:
push rbx
push rcx
push rsi
push rdi
load rcx &rsi+08
sub rcx rbx
load rdi &rsi
add rdi rbx
subi rsp 20 00 00 00
mov rsi rsp
xor eax eax
store &rsp rax
store &rsp+08 rax
store &rsp+10 rax
store &rsp+18 rax
movi edx 10 00 00 00
cmp rcx rdx
jae :decode-at-window
mov rdx rcx
decode-at-window:
mov rbx rdi
call :memcpy
call :decode-instruction
or rax rax
je :decode-at-done
cmp rdx rcx
jbe :decode-at-done
mov rsi rax
call :free
xor eax eax
decode-at-done:
addi rsp 20 00 00 00
pop rdi
pop rsi
pop rcx
pop rbx
ret

decode-instruction:
push rbx
push rcx
push rsi
push rdi
push rbp
mov rbp rsi
movi esi 30 00 00 00
call :new-sememe
mov rdi rax
mov rsi rbp
call :take-prefix
mov rcx rax
call :take-rex
mov rbx rax
call :take-map
mov rdx rax
call :find-opcode-entry
or rax rax
je :decode-instruction-reject
mov rdx rbx
mov rbx rax
loadb eax &rbx+06
storeb &rdi al
loadb eax &rbx+07
andi eax 7F 00 00 00
storeb &rdi+07 al
call :decode-width
loadb ecx &rsi
addi rsi 01 00 00 00
loadb eax &rbx+05
or eax eax
je :decode-instruction-register
call :decode-modrm
jmp :decode-instruction-immediate
decode-instruction-register:
loadb eax &rbx+02
cmpi eax F8 00 00 00
jne :decode-instruction-immediate
andi ecx 07 00 00 00
storeb &rdi+03 cl
decode-instruction-immediate:
call :apply-rex
call :decode-immediate
mov rdx rsi
sub rdx rbp
mov rsi rbp
call :verify-instruction
or rax rax
je :decode-instruction-reject
mov rax rdi
jmp :decode-instruction-done
decode-instruction-reject:
mov rsi rdi
call :free
xor eax eax
decode-instruction-done:
pop rbp
pop rdi
pop rsi
pop rcx
pop rbx
ret

decode-width:
push rax
loadb eax &rbx+06
cmpi eax 2b 00 00 00
jb :decode-width-integer
cmpi eax 4a 00 00 00
ja :decode-width-integer
call :first-operand-spec
cmpi eax 10 00 00 00
je :decode-width-float
cmpi eax 20 00 00 00
je :decode-width-float
movi eax 01 00 00 00
jmp :decode-width-store
decode-width-float:
movi eax 04 00 00 00
jmp :decode-width-store
decode-width-integer:
call :first-operand-spec
cmpi eax 01 00 00 00
je :decode-width-quad
loadb eax &rbx+07
andi eax 80 00 00 00
jne :decode-width-byte
mov rax rdx
andi eax 08 00 00 00
movi eax 00 00 00 00
jne :decode-width-store
movi eax 01 00 00 00
cmpi ecx 66 00 00 00
jne :decode-width-store
movi eax 02 00 00 00
jmp :decode-width-store
decode-width-byte:
movi eax 03 00 00 00
jmp :decode-width-store
decode-width-quad:
xor eax eax
decode-width-store:
storeb &rdi+02 al
pop rax
ret

decode-modrm:
push rax
push rcx
push rdx
loadb eax &rdi
cmpi eax 06 00 00 00
jne :decode-modrm-fields
loadb eax &rsi
shr eax 06
cmpi eax 03 00 00 00
movi eax 02 00 00 00
jne :decode-modrm-kind
movi eax 01 00 00 00
decode-modrm-kind:
storeb &rdi+01 al
decode-modrm-fields:
loadb eax &rsi
addi rsi 01 00 00 00
mov ecx eax
andi ecx 07 00 00 00
mov edx eax
shr edx 03
andi edx 07 00 00 00
shr eax 06
cmpi eax 03 00 00 00
jne :decode-modrm-memory
loadb eax &rbx+04
cmpi eax FF 00 00 00
jne :decode-modrm-single
loadb eax &rdi
cmpi eax 2b 00 00 00
jae :decode-modrm-float
storeb &rdi+03 cl
storeb &rdi+04 dl
jmp :decode-modrm-done
decode-modrm-float:
storeb &rdi+03 dl
storeb &rdi+04 cl
jmp :decode-modrm-done
decode-modrm-single:
storeb &rdi+03 cl
jmp :decode-modrm-done
decode-modrm-memory:
push rax
loadb eax &rbx+04
cmpi eax FF 00 00 00
pop rax
jne :decode-modrm-address
storeb &rdi+03 dl
decode-modrm-address:
call :decode-address
decode-modrm-done:
pop rdx
pop rcx
pop rax
ret

decode-address:
push rax
push rbx
storeb &rdi+04 cl
storeb &rdi+07 al
cmpi ecx 04 00 00 00
jne :decode-address-displacement
addi rsi 01 00 00 00
decode-address-displacement:
or eax eax
je :decode-address-done
cmpi eax 01 00 00 00
movi ebx 01 00 00 00
je :decode-address-value
movi ebx 04 00 00 00
decode-address-value:
call :take-signed
store &rdi+08 rax
or rax rax
jne :decode-address-done
cmpi ecx 05 00 00 00
jne :decode-address-done
cmpi ebx 01 00 00 00
jne :decode-address-done
xor eax eax
storeb &rdi+07 al
decode-address-done:
pop rbx
pop rax
ret

decode-immediate:
push rax
push rbx
push rcx
push rdx
loadb ecx &rdi
add rcx rcx
movi eax :mnemonic-operand-list
add rax rcx
loadb ecx &rax
loadb edx &rax+01
cmpi ecx 40 00 00 00
je :decode-immediate-sized
cmpi ecx 60 00 00 00
jne :decode-immediate-value
loadb eax &rdi+01
or eax eax
je :decode-immediate-sized
jmp :decode-immediate-done
decode-immediate-value:
cmpi edx 41 00 00 00
jb :decode-immediate-done
cmpi edx 43 00 00 00
ja :decode-immediate-done
cmpi edx 41 00 00 00
jne :decode-immediate-sized
loadb eax &rdi+07
cmpi eax 01 00 00 00
jne :decode-immediate-sized
movi eax 01 00 00 00
jmp :decode-immediate-store
decode-immediate-sized:
call :value-size
mov rdx rax
mov rbx rax
loadb eax &rdi+07
cmpi eax 01 00 00 00
jne :decode-immediate-wide
movi ebx 01 00 00 00
jmp :decode-immediate-read
decode-immediate-wide:
cmpi eax 02 00 00 00
jne :decode-immediate-read
movi ebx 04 00 00 00
decode-immediate-read:
cmpi ecx 40 00 00 00
je :decode-immediate-relative
cmpi ecx 60 00 00 00
je :decode-immediate-relative
cmp rbx rdx
jb :decode-immediate-extended
call :take-value
jmp :decode-immediate-store
decode-immediate-extended:
call :take-signed
call :truncate-value
jmp :decode-immediate-store
decode-immediate-relative:
call :take-signed
decode-immediate-store:
store &rdi+08 rax
decode-immediate-done:
pop rdx
pop rcx
pop rbx
pop rax
ret

verify-instruction:
push rbx
push rcx
push rdx
push rsi
call :check-operand-class
or rax rax
je :verify-instruction-done
call :form-of-record
loadb ebx &rdi+07
cmp eax ebx
jne :verify-instruction-reject
mov rcx rsi
mov rbx rdx
subi rsp 20 00 00 00
mov rsi rsp
call :encode-sememe
xor eax eax
cmp rdx rbx
jne :verify-instruction-release
mov rbx rcx
call :bytes-equal
verify-instruction-release:
addi rsp 20 00 00 00
jmp :verify-instruction-done
verify-instruction-reject:
xor eax eax
verify-instruction-done:
pop rsi
pop rdx
pop rcx
pop rbx
ret

take-prefix:
loadb eax &rsi
cmpi eax 66 00 00 00
je :take-prefix-found
cmpi eax F2 00 00 00
je :take-prefix-found
cmpi eax F3 00 00 00
je :take-prefix-found
xor eax eax
ret
take-prefix-found:
addi rsi 01 00 00 00
ret

take-rex:
loadb eax &rsi
cmpi eax 40 00 00 00
jb :take-rex-missing
cmpi eax 50 00 00 00
jae :take-rex-missing
addi rsi 01 00 00 00
ret
take-rex-missing:
xor eax eax
ret

take-map:
loadb eax &rsi
cmpi eax 0F 00 00 00
jne :take-map-primary
addi rsi 01 00 00 00
movi eax 01 00 00 00
ret
take-map-primary:
xor eax eax
ret

find-opcode-entry:
push rbx
push rdi
movi ebx :opcode-entries
find-opcode-entry-loop:
loadb eax &rbx
cmpi eax FF 00 00 00
je :find-opcode-entry-missing
cmp eax edx
jne :find-opcode-entry-next
loadb eax &rsi
loadb edi &rbx+02
and eax edi
loadb edi &rbx+01
cmp eax edi
jne :find-opcode-entry-next
loadb eax &rbx+03
cmpi eax FF 00 00 00
je :find-opcode-entry-width-prefix
cmp eax ecx
jne :find-opcode-entry-next
jmp :find-opcode-entry-mode
find-opcode-entry-width-prefix:
cmpi ecx F2 00 00 00
je :find-opcode-entry-next
cmpi ecx F3 00 00 00
je :find-opcode-entry-next
find-opcode-entry-mode:
loadb edi &rbx+05
or edi edi
je :find-opcode-entry-found
loadb eax &rsi+01
shr eax 06
cmpi edi 01 00 00 00
jne :find-opcode-entry-memory
cmpi eax 03 00 00 00
jne :find-opcode-entry-next
jmp :find-opcode-entry-extension
find-opcode-entry-memory:
cmpi edi 02 00 00 00
jne :find-opcode-entry-extension
cmpi eax 03 00 00 00
je :find-opcode-entry-next
find-opcode-entry-extension:
loadb edi &rbx+04
cmpi edi FF 00 00 00
je :find-opcode-entry-found
loadb eax &rsi+01
shr eax 03
andi eax 07 00 00 00
cmp eax edi
jne :find-opcode-entry-next
find-opcode-entry-found:
mov rax rbx
jmp :find-opcode-entry-done
find-opcode-entry-next:
addi rbx 08 00 00 00
jmp :find-opcode-entry-loop
find-opcode-entry-missing:
xor eax eax
find-opcode-entry-done:
pop rdi
pop rbx
ret
opcode-entries:
db 00 C3 FF FF FF 00 01 00
db 01 05 FF FF FF 00 02 00
db 00 50 F8 FF FF 00 03 00
db 00 58 F8 FF FF 00 04 00
db 00 E8 FF FF FF 00 05 00
db 00 E9 FF FF FF 00 06 00
db 00 EB FF FF FF 00 06 01
db 00 FF FF FF 04 03 06 00
db 01 84 FF FF FF 00 21 00
db 00 74 FF FF FF 00 21 01
db 01 85 FF FF FF 00 22 00
db 00 75 FF FF FF 00 22 01
db 01 8C FF FF FF 00 23 00
db 00 7C FF FF FF 00 23 01
db 01 8D FF FF FF 00 24 00
db 00 7D FF FF FF 00 24 01
db 01 8E FF FF FF 00 25 00
db 00 7E FF FF FF 00 25 01
db 01 8F FF FF FF 00 26 00
db 00 7F FF FF FF 00 26 01
db 01 82 FF FF FF 00 27 00
db 00 72 FF FF FF 00 27 01
db 01 83 FF FF FF 00 28 00
db 00 73 FF FF FF 00 28 01
db 01 86 FF FF FF 00 29 00
db 00 76 FF FF FF 00 29 01
db 01 87 FF FF FF 00 2a 00
db 00 77 FF FF FF 00 2a 01
db 00 F7 FF FF 02 01 07 00
db 00 F6 FF FF 02 01 07 80
db 00 F7 FF FF 04 01 08 00
db 00 F6 FF FF 04 01 08 80
db 00 F7 FF FF 05 01 09 00
db 00 F6 FF FF 05 01 09 80
db 00 F7 FF FF 06 01 0a 00
db 00 F6 FF FF 06 01 0a 80
db 00 F7 FF FF 07 01 0b 00
db 00 F6 FF FF 07 01 0b 80
db 00 C1 FF FF 04 01 0c 00
db 00 C0 FF FF 04 01 0c 80
db 00 D1 FF FF 04 01 0c 01
db 00 D0 FF FF 04 01 0c 81
db 00 C1 FF FF 05 01 0d 00
db 00 C0 FF FF 05 01 0d 80
db 00 D1 FF FF 05 01 0d 01
db 00 D0 FF FF 05 01 0d 81
db 00 C1 FF FF 07 01 0e 00
db 00 C0 FF FF 07 01 0e 80
db 00 D1 FF FF 07 01 0e 01
db 00 D0 FF FF 07 01 0e 81
db 00 B8 F8 FF FF 00 0f 00
db 00 B0 F8 FF FF 00 0f 80
db 00 C7 FF FF 00 01 0f 02
db 00 80 FF FF 07 01 10 80
db 00 81 FF FF 07 01 10 00
db 00 83 FF FF 07 01 10 01
db 00 80 FF FF 00 01 11 80
db 00 81 FF FF 00 01 11 00
db 00 83 FF FF 00 01 11 01
db 00 80 FF FF 01 01 12 80
db 00 81 FF FF 01 01 12 00
db 00 83 FF FF 01 01 12 01
db 00 80 FF FF 04 01 13 80
db 00 81 FF FF 04 01 13 00
db 00 83 FF FF 04 01 13 01
db 00 80 FF FF 05 01 14 80
db 00 81 FF FF 05 01 14 00
db 00 83 FF FF 05 01 14 01
db 00 80 FF FF 06 01 15 80
db 00 81 FF FF 06 01 15 00
db 00 83 FF FF 06 01 15 01
db 00 89 FF FF FF 01 16 00
db 00 88 FF FF FF 01 16 80
db 00 01 FF FF FF 01 17 00
db 00 00 FF FF FF 01 17 80
db 00 29 FF FF FF 01 18 00
db 00 28 FF FF FF 01 18 80
db 00 21 FF FF FF 01 19 00
db 00 20 FF FF FF 01 19 80
db 00 09 FF FF FF 01 1a 00
db 00 08 FF FF FF 01 1a 80
db 00 31 FF FF FF 01 1b 00
db 00 30 FF FF FF 01 1b 80
db 00 39 FF FF FF 01 1c 00
db 00 38 FF FF FF 01 1c 80
db 00 8B FF FF FF 02 1d 00
db 00 8A FF FF FF 02 1d 80
db 01 B6 FF FF FF 02 1e 00
db 00 89 FF FF FF 02 1f 00
db 00 88 FF FF FF 02 1f 80
db 01 10 FF F3 FF 01 2b 00
db 01 58 FF F3 FF 01 2c 00
db 01 5C FF F3 FF 01 2d 00
db 01 59 FF F3 FF 01 2e 00
db 01 5E FF F3 FF 01 2f 00
db 01 10 FF F2 FF 01 30 00
db 01 58 FF F2 FF 01 31 00
db 01 5C FF F2 FF 01 32 00
db 01 59 FF F2 FF 01 33 00
db 01 5E FF F2 FF 01 34 00
db 01 2E FF 00 FF 01 35 00
db 01 2E FF 66 FF 01 36 00
db 01 5A FF F2 FF 01 37 00
db 01 2C FF F2 FF 01 38 00
db 01 5A FF F3 FF 01 39 00
db 01 2C FF F3 FF 01 3a 00
db 01 2A FF F2 FF 01 3b 00
db 01 2A FF F3 FF 01 3c 00
db 01 10 FF F3 FF 02 3d 00
db 01 11 FF F3 FF 02 3e 00
db 01 10 FF F2 FF 02 3f 00
db 01 11 FF F2 FF 02 40 00
db 01 51 FF F3 FF 01 41 00
db 01 51 FF F2 FF 01 42 00
db 01 5D FF F3 FF 01 43 00
db 01 5D FF F2 FF 01 44 00
db 01 5F FF F3 FF 01 45 00
db 01 5F FF F2 FF 01 46 00
db 01 54 FF 00 FF 01 47 00
db 01 54 FF 66 FF 01 48 00
db 01 57 FF 00 FF 01 49 00
db 01 57 FF 66 FF 01 4a 00
db FF 00 00 00 00 00 00 00

apply-rex:
push rax
push rcx
push rsi
mov rcx rdi
addi rcx 03 00 00 00
mov rsi rdi
addi rsi 04 00 00 00
call :first-is-reg-field
or eax eax
je :apply-rex-base
addi rcx 01 00 00 00
subi rsi 01 00 00 00
apply-rex-base:
mov rax rdx
andi eax 01 00 00 00
je :apply-rex-register
loadb eax &rcx
addi eax 08 00 00 00
storeb &rcx al
apply-rex-register:
mov rax rdx
andi eax 04 00 00 00
je :apply-rex-done
loadb eax &rbx+05
or eax eax
je :apply-rex-done
loadb eax &rbx+04
cmpi eax FF 00 00 00
jne :apply-rex-done
loadb eax &rsi
addi eax 08 00 00 00
storeb &rsi al
apply-rex-done:
pop rsi
pop rcx
pop rax
ret

take-signed:
call :take-value
cmpi ebx 01 00 00 00
jne :take-signed-long
shl rax 38
sar rax 38
ret
take-signed-long:
cmpi ebx 04 00 00 00
jne :take-signed-done
shl rax 20
sar rax 20
take-signed-done:
ret

truncate-value:
cmpi edx 04 00 00 00
jne :truncate-value-short
shl rax 20
shr rax 20
ret
truncate-value-short:
cmpi edx 02 00 00 00
jne :truncate-value-done
shl rax 30
shr rax 30
truncate-value-done:
ret

check-operand-class:
push rbx
push rcx
loadb ecx &rdi
add rcx rcx
movi ebx :mnemonic-operand-list
add rbx rcx
loadb eax &rbx
cmpi eax 20 00 00 00
jne :check-operand-class-spec
loadb eax &rbx+01
check-operand-class-spec:
or eax eax
je :check-operand-class-pass
cmpi eax 20 00 00 00
jae :check-operand-class-pass
loadb ecx &rdi+02
check-operand-class-shift:
or ecx ecx
je :check-operand-class-bit
shr rax 01
subi rcx 01 00 00 00
jmp :check-operand-class-shift
check-operand-class-bit:
andi eax 01 00 00 00
jmp :check-operand-class-done
check-operand-class-pass:
movi eax 01 00 00 00
check-operand-class-done:
pop rcx
pop rbx
ret

take-value:
push rbx
push rdx
xor eax eax
take-value-loop:
subi rbx 01 00 00 00
jl :take-value-done
mov rdx rsi
add rdx rbx
loadb edx &rdx
shl rax 08
or rax rdx
jmp :take-value-loop
take-value-done:
pop rdx
pop rbx
add rsi rbx
ret

bytes-equal:
push rcx
push rdx
bytes-equal-loop:
or rdx rdx
je :bytes-equal-pass
subi rdx 01 00 00 00
mov rcx rsi
add rcx rdx
loadb eax &rcx
mov rcx rbx
add rcx rdx
loadb ecx &rcx
cmp eax ecx
jne :bytes-equal-differ
jmp :bytes-equal-loop
bytes-equal-pass:
movi eax 01 00 00 00
jmp :bytes-equal-done
bytes-equal-differ:
xor eax eax
bytes-equal-done:
pop rdx
pop rcx
ret
