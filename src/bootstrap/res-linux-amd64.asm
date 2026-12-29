# elf-header
db 7F 45 4C 46 02 01 01 00 00 00 00 00 00 00 00 00
db 02 00 3E 00 01 00 00 00 78 00 40 00 00 00 00 00
db 40 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
db 00 00 00 00 40 00 38 00 01 00 00 00 00 00 00 00
db 01 00 00 00 07 00 00 00 00 00 00 00 00 00 00 00
db 00 00 40 00 00 00 00 00 00 00 40 00 00 00 00 00
db FA 05 00 00 00 00 00 00 00 00 40 00 00 00 00 00
db 00 10 00 00 00 00 00 00

# entry
movi esi 00 00 50 00 # 00 00 50 00 = input

# read
xor eax eax
xor edi edi
movi edx 00 00 10 00
sys
add rsi rax
cmpi eax 00 00 00 00
jne E4 FF FF FF # E4 FF FF FF = read
movi ebx 10 00 70 00 # 10 00 70 00 = symbols
call 38 00 00 00 # 38 00 00 00 = walk
movi eax 08 00 70 00 # 08 00 70 00 = total
store &rax ebp
call 29 00 00 00 # 29 00 00 00 = walk
movi esi 00 00 60 00 # 00 00 60 00 = output
mov rdx rdi
sub rdx rsi
movi edi 01 00 00 00
movi eax 01 00 00 00
sys
xor edi edi
movi eax 3c 00 00 00
sys

# walk
movi esi 00 00 50 00 # 00 00 50 00 = input
movi edi 00 00 60 00 # 00 00 60 00 = output
movi ebp 78 00 00 00
addi rsi 03 00 00 00
movi eax 64 62 20 00
store &rdi eax
addi rdi 03 00 00 00
movi edx B6 05 40 00 # B6 05 40 00 = header-template

# header-block
loadb ecx &rdx
addi rdx 01 00 00 00
cmpi ecx 00 00 00 00
je 29 00 00 00 # 29 00 00 00 = header-address

# header-literal
loadb eax &rdx
addi rdx 01 00 00 00
call 39 04 00 00 # 39 04 00 00 = hex-byte
subi ecx 01 00 00 00
jne E9 FF FF FF # E9 FF FF FF = header-literal
loadb ecx &rdx
addi rdx 01 00 00 00
call A4 03 00 00 # A4 03 00 00 = data
jmp C5 FF FF FF # C5 FF FF FF = header-block

# header-address
push rsi
mov rsi rdi
subi rsi 27 00 00 00
xor edx edx
movi ecx 04 00 00 00

# header-address-byte
shl edx 04
loadb eax &rsi
call 3A 04 00 00 # 3A 04 00 00 = digit
add edx eax
shl edx 04
loadb eax &rsi+01
call 29 04 00 00 # 29 04 00 00 = digit
add edx eax
subi rsi 03 00 00 00
subi ecx 01 00 00 00
jne D1 FF FF FF # D1 FF FF FF = header-address-byte
pop rsi
movi eax 00 00 70 00 # 00 00 70 00 = load
store &rax edx
load eax &rax+08
call A3 03 00 00 # A3 03 00 00 = hex-dword
xor eax eax
call 9B 03 00 00 # 9B 03 00 00 = hex-dword
movi ecx 10 00 00 00
call 32 03 00 00 # 32 03 00 00 = data
movi eax 0a 00 00 00
call DA 03 00 00 # DA 03 00 00 = put

# line
loadb eax &rsi
cmpi eax 00 00 00 00
je 13 00 00 00 # 13 00 00 00 = walk-end
cmpi eax 20 00 00 00
ja 0A 00 00 00 # 0A 00 00 00 = statement
addi rsi 01 00 00 00
jmp DF FF FF FF # DF FF FF FF = line

# walk-end
ret

# statement
mov rdx rsi
push rdi
call 32 03 00 00 # 32 03 00 00 = copy
pop rax
loadb ecx &rsi+ff
cmpi ecx 3a 00 00 00
jne 13 00 00 00 # 13 00 00 00 = instruction
mov rdi rax
store &rbx rdx
store &rbx+08 rbp
addi rbx 10 00 00 00
jmp AE FF FF FF # AE FF FF FF = line

# instruction
load eax &rdx
andi eax ff ff 00 00
movi ecx 00 00 00 00
cmpi eax 64 62 00 00
je 72 00 00 00 # 72 00 00 00 = sized
movi ecx 01 00 00 00
cmpi eax 72 65 00 00
je 5E 00 00 00 # 5E 00 00 00 = sized
cmpi eax 63 61 00 00
je 51 00 00 00 # 51 00 00 00 = sized
cmpi eax 6a 6d 00 00
je 44 00 00 00 # 44 00 00 00 = sized
movi ecx 02 00 00 00
cmpi eax 73 79 00 00
je 30 00 00 00 # 30 00 00 00 = sized
andi eax ff 00 00 00
cmpi eax 6a 00 00 00
je 1F 00 00 00 # 1F 00 00 00 = sized
movi ecx 04 00 00 00
load eax &rdx+01
cmpi eax 6f 61 64 62
je 07 00 00 00 # 07 00 00 00 = sized
movi ecx 03 00 00 00

# sized
add rbp rcx
loadb eax &rdx+03
cmpi eax 69 00 00 00
jne 85 00 00 00 # 85 00 00 00 = operand
loadb eax &rdx
cmpi eax 6d 00 00 00
je 77 00 00 00 # 77 00 00 00 = operand
movi ecx 20 20 20 20
load eax &rdx+0c
or eax ecx
cmpi eax 30 30 20 30
jne 28 00 00 00 # 28 00 00 00 = immediate-negative
load eax &rdx+10
or eax ecx
cmpi eax 30 20 30 30
jne 48 00 00 00 # 48 00 00 00 = operand
loadb eax &rdx+09
cmpi eax 38 00 00 00
jae 39 00 00 00 # 39 00 00 00 = operand
jmp 30 00 00 00 # 30 00 00 00 = immediate-short

# immediate-negative
cmpi eax 66 66 20 66
jne 27 00 00 00 # 27 00 00 00 = operand
load eax &rdx+10
or eax ecx
cmpi eax 66 20 66 66
jne 13 00 00 00 # 13 00 00 00 = operand
loadb eax &rdx+09
cmpi eax 38 00 00 00
jb 04 00 00 00 # 04 00 00 00 = operand

# immediate-short
subi rbp 03 00 00 00

# operand
loadb eax &rsi
cmpi eax 20 00 00 00
ja 18 00 00 00 # 18 00 00 00 = token
call 4E 02 00 00 # 4E 02 00 00 = put
addi rsi 01 00 00 00
cmpi eax 20 00 00 00
je DF FF FF FF # DF FF FF FF = operand
jmp 61 FE FF FF # 61 FE FF FF = line

# token
cmpi eax 22 00 00 00
je A9 00 00 00 # A9 00 00 00 = string
cmpi eax 3a 00 00 00
je C3 00 00 00 # C3 00 00 00 = reference
push rax
call A4 01 00 00 # A4 01 00 00 = copy
pop rax
cmpi eax 26 00 00 00
jne 42 00 00 00 # 42 00 00 00 = value
mov rax rsi
sub rax rcx
load eax &rax+02
andi eax ff ff 00 00
cmpi eax 73 70 00 00
jne 04 00 00 00 # 04 00 00 00 = address-frame
addi rbp 01 00 00 00

# address-frame
cmpi ecx 04 00 00 00
jne 0D 00 00 00 # 0D 00 00 00 = address-displaced
cmpi eax 62 70 00 00
jne 78 FF FF FF # 78 FF FF FF = operand

# address-displaced
addi rbp 01 00 00 00
jmp 6F FF FF FF # 6F FF FF FF = operand

# value
cmpi ecx 02 00 00 00
jne 27 00 00 00 # 27 00 00 00 = register
loadb eax &rsi+fe
cmpi eax 72 00 00 00
je 18 00 00 00 # 18 00 00 00 = register
loadb eax &rsi+ff
cmpi eax 6c 00 00 00
je 09 00 00 00 # 09 00 00 00 = register
addi rbp 01 00 00 00
jmp 3E FF FF FF # 3E FF FF FF = operand

# register
loadb eax &rdx
cmpi eax 6a 00 00 00
jne 30 FF FF FF # 30 FF FF FF = operand
addi rbp 01 00 00 00
jmp 27 FF FF FF # 27 FF FF FF = operand

# string
addi rsi 01 00 00 00

# string-byte
loadb eax &rsi
addi rsi 01 00 00 00
cmpi eax 22 00 00 00
je 11 FF FF FF # 11 FF FF FF = operand
call 37 01 00 00 # 37 01 00 00 = hex-byte
addi rbp 01 00 00 00
jmp E0 FF FF FF # E0 FF FF FF = string-byte

# reference
addi rsi 01 00 00 00
addi rbp 04 00 00 00
call 3E 00 00 00 # 3E 00 00 00 = lookup
push rax
push rdi
call D1 00 00 00 # D1 00 00 00 = copy
pop rdi
pop rax
loadb ecx &rdx
cmpi ecx 6d 00 00 00
je 08 00 00 00 # 08 00 00 00 = absolute
sub eax ebp
jmp 0D 00 00 00 # 0D 00 00 00 = emit-reference

# absolute
movi ecx 00 00 70 00 # 00 00 70 00 = load
load ecx &rcx
add eax ecx

# emit-reference
call C7 00 00 00 # C7 00 00 00 = hex-dword
jmp B8 FE FF FF # B8 FE FF FF = operand

# lookup
push rdx
push rdi
movi ecx 10 00 70 00 # 10 00 70 00 = symbols

# lookup-symbol
cmp ecx ebx
jae 48 00 00 00 # 48 00 00 00 = lookup-end
push rsi
load rdi &rcx

# lookup-char
loadb eax &rsi
loadb edx &rdi
addi rsi 01 00 00 00
addi rdi 01 00 00 00
cmp eax edx
je E7 FF FF FF # E7 FF FF FF = lookup-char
pop rsi
cmpi edx 3a 00 00 00
jne 13 00 00 00 # 13 00 00 00 = lookup-next
cmpi eax 20 00 00 00
ja 09 00 00 00 # 09 00 00 00 = lookup-next
load eax &rcx+08
jmp 09 00 00 00 # 09 00 00 00 = lookup-end

# lookup-next
addi rcx 10 00 00 00
jmp AF FF FF FF # AF FF FF FF = lookup-symbol

# lookup-end
pop rdi
pop rdx
ret

# data
push rcx

# data-space
loadb eax &rsi
cmpi eax 20 00 00 00
ja 09 00 00 00 # 09 00 00 00 = data-token
addi rsi 01 00 00 00
jmp E9 FF FF FF # E9 FF FF FF = data-space

# data-token
call 1A 00 00 00 # 1A 00 00 00 = copy
movi eax 20 00 00 00
call 89 00 00 00 # 89 00 00 00 = put
pop rcx
subi ecx 01 00 00 00
jne C8 FF FF FF # C8 FF FF FF = data
ret

# copy
xor ecx ecx

# copy-char
loadb eax &rsi
cmpi eax 20 00 00 00
jbe 12 00 00 00 # 12 00 00 00 = copy-end
call 65 00 00 00 # 65 00 00 00 = put
addi rsi 01 00 00 00
addi ecx 01 00 00 00
jmp E0 FF FF FF # E0 FF FF FF = copy-char

# copy-end
ret

# hex-dword
movi ecx 04 00 00 00

# hex-dword-byte
push rax
call 12 00 00 00 # 12 00 00 00 = hex-byte
pop rax
shr eax 08
subi ecx 01 00 00 00
jne E7 FF FF FF # E7 FF FF FF = hex-dword-byte
ret

# hex-byte
push rax
shr eax 04
call 14 00 00 00 # 14 00 00 00 = hex-digit
pop rax
call 0C 00 00 00 # 0C 00 00 00 = hex-digit
movi eax 20 00 00 00
jmp 16 00 00 00 # 16 00 00 00 = put

# hex-digit
andi eax 0f 00 00 00
cmpi eax 0a 00 00 00
jb 04 00 00 00 # 04 00 00 00 = hex-digit-low
addi eax 07 00 00 00

# hex-digit-low
addi eax 30 00 00 00

# put
storeb &rdi al
addi rdi 01 00 00 00
ret

# digit
cmpi eax 40 00 00 00
jb 04 00 00 00 # 04 00 00 00 = digit-low
addi eax 09 00 00 00

# digit-low
andi eax 0f 00 00 00
ret

# header-template
db 05 7F 45 4C 46 02 01
db 01 01 02
db 07 00 00 00 00 00 00 00 04
db 04 01 00 00 00 08
db 10 40 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 04
db 0C 40 00 38 00 01 00 00 00 00 00 00 00 08
db 08 00 00 00 00 00 00 00 00 10
db 00
