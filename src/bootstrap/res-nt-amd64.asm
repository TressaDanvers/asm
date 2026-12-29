# pe-header
db 4D 5A 00 00 00 00 00 00 00 00 00 00 00 00 00 00
db 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
db 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
db 00 00 00 00 00 00 00 00 00 00 00 00 40 00 00 00
db 50 45 00 00 64 86 01 00 00 00 00 00 00 00 00 00
db 00 00 00 00 F0 00 23 00 0B 02 00 00 00 00 00 00
db 00 00 00 00 00 00 00 00 00 14 00 00 00 10 00 00
db 00 00 40 00 00 00 00 00 00 10 00 00 00 02 00 00
db 06 00 00 00 00 00 00 00 06 00 00 00 00 00 00 00
db 00 10 40 00 00 02 00 00 00 00 00 00 03 00 00 00
db 00 00 80 00 00 00 00 00 00 10 00 00 00 00 00 00
db 00 00 10 00 00 00 00 00 00 10 00 00 00 00 00 00
db 00 00 00 00 10 00 00 00 00 00 00 00 00 00 00 00
db F0 11 00 00 28 00 00 00 00 00 00 00 00 00 00 00
db 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
db 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
db 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
db 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
db 00 00 00 00 00 00 00 00 78 10 00 00 80 00 00 00
db 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
db 00 00 00 00 00 00 00 00 2E 72 61 73 6D 00 00 00
db 00 00 40 00 00 10 00 00 00 0C 00 00 00 02 00 00
db 00 00 00 00 00 00 00 00 00 00 00 00 60 00 00 E0
db 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
db 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
db 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
db 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
db 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
db 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
db 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
db 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
db 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00

# import-thunks
# ExitProcess
call 6B 00 00 00 # 6B 00 00 00 = call-import
ret
db 00
# GetStdHandle
call 64 00 00 00 # 64 00 00 00 = call-import
ret
db 08
# GetCommandLineA
call 5D 00 00 00 # 5D 00 00 00 = call-import
ret
db 10
# CreateFileA
call 56 00 00 00 # 56 00 00 00 = call-import
ret
db 18
# ReadFile
call 4F 00 00 00 # 4F 00 00 00 = call-import
ret
db 20
# WriteFile
call 48 00 00 00 # 48 00 00 00 = call-import
ret
db 28
# CloseHandle
call 41 00 00 00 # 41 00 00 00 = call-import
ret
db 30
# GetFileSizeEx
call 3A 00 00 00 # 3A 00 00 00 = call-import
ret
db 38
# SetFilePointerEx
call 33 00 00 00 # 33 00 00 00 = call-import
ret
db 40
# CreateDirectoryA
call 2C 00 00 00 # 2C 00 00 00 = call-import
ret
db 48
# GetProcessHeap
call 25 00 00 00 # 25 00 00 00 = call-import
ret
db 50
# HeapAlloc
call 1E 00 00 00 # 1E 00 00 00 = call-import
ret
db 58
# HeapFree
call 17 00 00 00 # 17 00 00 00 = call-import
ret
db 60
# HeapReAlloc
call 10 00 00 00 # 10 00 00 00 = call-import
ret
db 68
# GetLastError
call 09 00 00 00 # 09 00 00 00 = call-import
ret
db 70
db 00 00 00 00 00 00 00

# call-import
mov rax rsp
call 80 00 00 00 # 80 00 00 00 = find-import-slot

# import-address-table
db 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
db 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
db 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
db 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
db 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
db 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
db 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
db 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00

# find-import-slot
andi rsp f0 ff ff ff
subi rsp 60 00 00 00
store &rsp+40 rax
store &rsp+48 rcx
store &rsp+50 rdx
load rdx &rax+f8
load rax &rax
load rax &rax
shr rax 08
andi rax ff 00 00 00
add rdx rax
load rax &rdx
load rcx &rsi+20
store &rsp+20 rcx
load rcx &rsi+28
store &rsp+28 rcx
load rcx &rsi+30
store &rsp+30 rcx
load rcx &rsi
load rdx &rsi+08
load r8 &rsi+10
load r9 &rsi+18
call 10 00 00 00 # 10 00 00 00 = jump-to-import
load rdx &rsp+50
load rcx &rsp+48
load rsp &rsp+40
ret

# jump-to-import
jmp rax
db 00 00 00 00 00

# import-lookup-table
db 26 12 00 00 00 00 00 00 # ExitProcess
db 34 12 00 00 00 00 00 00 # GetStdHandle
db 44 12 00 00 00 00 00 00 # GetCommandLineA
db 56 12 00 00 00 00 00 00 # CreateFileA
db 64 12 00 00 00 00 00 00 # ReadFile
db 70 12 00 00 00 00 00 00 # WriteFile
db 7C 12 00 00 00 00 00 00 # CloseHandle
db 8A 12 00 00 00 00 00 00 # GetFileSizeEx
db 9A 12 00 00 00 00 00 00 # SetFilePointerEx
db AE 12 00 00 00 00 00 00 # CreateDirectoryA
db C2 12 00 00 00 00 00 00 # GetProcessHeap
db D4 12 00 00 00 00 00 00 # HeapAlloc
db E0 12 00 00 00 00 00 00 # HeapFree
db EC 12 00 00 00 00 00 00 # HeapReAlloc
db FA 12 00 00 00 00 00 00 # GetLastError
db 00 00 00 00 00 00 00 00

# import-descriptor
db 70 11 00 00 # lookup table
db 00 00 00 00 00 00 00 00 # time stamp and forwarder chain
db 18 12 00 00 # dll name
db 78 10 00 00 # address table
db 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 # end of descriptors
db 00 00 00 00

# kernel32-dll-str
db 4B 45 52 4E 45 4C 33 32 2E 64 6C 6C 00 00 # KERNEL32.dll

# import-names
db 00 00 45 78 69 74 50 72 6F 63 65 73 73 00 # ExitProcess
db 00 00 47 65 74 53 74 64 48 61 6E 64 6C 65 00 00 # GetStdHandle
db 00 00 47 65 74 43 6F 6D 6D 61 6E 64 4C 69 6E 65 # GetCommandLineA
db 41 00
db 00 00 43 72 65 61 74 65 46 69 6C 65 41 00 # CreateFileA
db 00 00 52 65 61 64 46 69 6C 65 00 00 # ReadFile
db 00 00 57 72 69 74 65 46 69 6C 65 00 # WriteFile
db 00 00 43 6C 6F 73 65 48 61 6E 64 6C 65 00 # CloseHandle
db 00 00 47 65 74 46 69 6C 65 53 69 7A 65 45 78 00 # GetFileSizeEx
db 00 00 53 65 74 46 69 6C 65 50 6F 69 6E 74 65 72 # SetFilePointerEx
db 45 78 00 00
db 00 00 43 72 65 61 74 65 44 69 72 65 63 74 6F 72 # CreateDirectoryA
db 79 41 00 00
db 00 00 47 65 74 50 72 6F 63 65 73 73 48 65 61 70 # GetProcessHeap
db 00 00
db 00 00 48 65 61 70 41 6C 6C 6F 63 00 # HeapAlloc
db 00 00 48 65 61 70 46 72 65 65 00 00 # HeapFree
db 00 00 48 65 61 70 52 65 41 6C 6C 6F 63 00 # HeapReAlloc
db 00 00 47 65 74 4C 61 73 74 45 72 72 6F 72 00 00 # GetLastError
db 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
db 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
db 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
db 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
db 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
db 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
db 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
db 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
db 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
db 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
db 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
db 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
db 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
db 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
db 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
db 00 00 00 00 00 00

# entry
movi ebx F6 FF FF FF
push rbx
mov rsi rsp
call F5 FB FF FF # F5 FB FF FF = GetStdHandle
pop rbx
mov rbp rax
movi edi 00 00 50 00 # 00 00 50 00 = input

# read
xor eax eax
push rax
push rax
mov rax rsp
addi rax 08 00 00 00
push rax
movi eax 00 00 10 00
push rax
push rdi
push rbp
mov rsi rsp
call D2 FB FF FF # D2 FB FF FF = ReadFile
load eax &rsp+28
addi rsp 30 00 00 00
add rdi rax
cmpi eax 00 00 00 00
jne BF FF FF FF # BF FF FF FF = read
movi ebx 10 00 70 00 # 10 00 70 00 = symbols
call BA 00 00 00 # BA 00 00 00 = seed-imports
call 04 01 00 00 # 04 01 00 00 = walk
movi eax 08 00 70 00 # 08 00 70 00 = total
store &rax ebp
call F5 00 00 00 # F5 00 00 00 = walk

# pad
movi eax 0a 00 00 00
call A5 06 00 00 # A5 06 00 00 = put
mov rcx rbp
not rcx
addi rcx 01 00 00 00
andi ecx ff 01 00 00
je 2C 00 00 00 # 2C 00 00 00 = write
movi eax 64 62 20 00
store &rdi eax
addi rdi 03 00 00 00

# pad-byte
xor eax eax
call 42 06 00 00 # 42 06 00 00 = hex-byte
subi ecx 01 00 00 00
jne EE FF FF FF # EE FF FF FF = pad-byte
movi eax 0a 00 00 00
call 62 06 00 00 # 62 06 00 00 = put

# write
movi ebx F5 FF FF FF
push rbx
mov rsi rsp
call 26 FB FF FF # 26 FB FF FF = GetStdHandle
pop rbx
mov rbp rax
movi esi 00 00 60 00 # 00 00 60 00 = output
mov rdx rdi
sub rdx rsi
xor eax eax
push rax
push rax
mov rax rsp
addi rax 08 00 00 00
push rax
push rdx
push rsi
push rbp
mov rsi rsp
call 0B FB FF FF # 0B FB FF FF = WriteFile
xor eax eax
push rax
mov rsi rsp
call DA FA FF FF # DA FA FF FF = ExitProcess

# seed-imports
movi edx 26 12 40 00 # 26 12 40 00 = import-names
movi eax 00 02 00 00
movi ecx 0F 00 00 00

# seed-import
addi rdx 02 00 00 00
store &rbx rdx
store &rbx+08 rax
addi rbx 10 00 00 00

# seed-name
loadb ebp &rdx
addi rdx 01 00 00 00
cmpi ebp 00 00 00 00
jne EE FF FF FF # EE FF FF FF = seed-name
mov rbp rdx
andi ebp 01 00 00 00
add rdx rbp
addi rax 07 00 00 00
subi ecx 01 00 00 00
jne C7 FF FF FF # C7 FF FF FF = seed-import
ret

# walk
movi esi 00 00 50 00 # 00 00 50 00 = input
movi edi 00 00 60 00 # 00 00 60 00 = output
movi ebp 00 06 00 00
addi rsi 02 00 00 00
movi eax 64 62 20 00
store &rdi eax
addi rdi 03 00 00 00
movi edx 00 00 78 00 # 00 00 78 00 = pe-values
movi ecx 14 00 00 00

# pe-value
call A7 04 00 00 # A7 04 00 00 = pe-token
subi ecx 01 00 00 00
jne F1 FF FF FF # F1 FF FF FF = pe-value

# load-address
movi eax 06 00 78 00 # 06 00 78 00 = image-base
load ecx &rax
addi ecx 00 0e 00 00
movi eax 00 00 70 00 # 00 00 70 00 = load
store &rax ecx

# header-copy
push rsi
movi esi 00 00 40 00
movi edx 00 00 79 00
movi ecx 70 01 00 00
call AB 04 00 00 # AB 04 00 00 = copy-bytes
movi esi 00 10 40 00 # 00 10 40 00 = import-thunks
movi edx 00 02 79 00
movi ecx 0A 03 00 00
call 91 04 00 00 # 91 04 00 00 = copy-bytes
movi esi 70 11 40 00 # 70 11 40 00 = import-lookup-table
movi edx 78 02 79 00
movi ecx 80 00 00 00
call 77 04 00 00 # 77 04 00 00 = copy-bytes

# header-values
movi esi 00 00 78 00
movi edx 44 00 79 00
movi ecx 02 00 00 00
call 5D 04 00 00 # 5D 04 00 00 = copy-bytes
movi esi 02 00 78 00
movi edx 68 00 79 00
movi ecx 04 00 00 00
call 43 04 00 00 # 43 04 00 00 = copy-bytes
movi esi 06 00 78 00
movi edx 70 00 79 00
movi ecx 08 00 00 00
call 29 04 00 00 # 29 04 00 00 = copy-bytes
movi esi 0E 00 78 00
movi edx 50 01 79 00
movi ecx 04 00 00 00
call 0F 04 00 00 # 0F 04 00 00 = copy-bytes
movi esi 12 00 78 00
movi edx 9C 00 79 00
movi ecx 02 00 00 00
call F5 03 00 00 # F5 03 00 00 = copy-bytes

# raw-size
movi eax 08 00 70 00 # 08 00 70 00 = total
load ecx &rax
addi ecx ff 01 00 00
andi ecx 00 fe ff ff
subi ecx 00 02 00 00
movi eax 58 01 79 00
store &rax ecx

# image-size
movi eax 0e 00 78 00
load ecx &rax
addi ecx ff 1f 00 00
andi ecx 00 f0 ff ff
movi eax 90 00 79 00
store &rax ecx

# header-emit
movi esi 00 00 79 00 # 00 00 79 00 = header
movi ecx 00 06 00 00

# header-byte
loadb eax &rsi
call F2 03 00 00 # F2 03 00 00 = hex-byte
addi rsi 01 00 00 00
subi ecx 01 00 00 00
jne E9 FF FF FF # E9 FF FF FF = header-byte
movi eax 0a 00 00 00
call 0E 04 00 00 # 0E 04 00 00 = put
pop rsi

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
call 63 03 00 00 # 63 03 00 00 = copy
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
call 7F 02 00 00 # 7F 02 00 00 = put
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
call D5 01 00 00 # D5 01 00 00 = copy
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
call 68 01 00 00 # 68 01 00 00 = hex-byte
addi rbp 01 00 00 00
jmp E0 FF FF FF # E0 FF FF FF = string-byte

# reference
addi rsi 01 00 00 00
addi rbp 04 00 00 00
call 3E 00 00 00 # 3E 00 00 00 = lookup
push rax
push rdi
call 02 01 00 00 # 02 01 00 00 = copy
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
call F8 00 00 00 # F8 00 00 00 = hex-dword
jmp B8 FE FF FF # B8 FE FF FF = operand

# lookup
push rdx
push rdi
movi ecx 10 00 70 00 # 10 00 70 00 = symbols

# lookup-symbol
cmp ecx ebx
jae 52 00 00 00 # 52 00 00 00 = lookup-end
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
je 0A 00 00 00 # 0A 00 00 00 = lookup-found
cmpi edx 00 00 00 00
jne 13 00 00 00 # 13 00 00 00 = lookup-next

# lookup-found
cmpi eax 20 00 00 00
ja 09 00 00 00 # 09 00 00 00 = lookup-next
load eax &rcx+08
jmp 09 00 00 00 # 09 00 00 00 = lookup-end

# lookup-next
addi rcx 10 00 00 00
jmp A5 FF FF FF # A5 FF FF FF = lookup-symbol

# lookup-end
pop rdi
pop rdx
ret

# pe-token
loadb eax &rsi
cmpi eax 20 00 00 00
ja 09 00 00 00 # 09 00 00 00 = pe-digits
addi rsi 01 00 00 00
jmp E9 FF FF FF # E9 FF FF FF = pe-token

# pe-digits
call C7 00 00 00 # C7 00 00 00 = digit
shl eax 04
storeb &rdx al
loadb eax &rsi+01
call B6 00 00 00 # B6 00 00 00 = digit
push rbx
loadb ebx &rdx
add eax ebx
pop rbx
storeb &rdx al
addi rdx 01 00 00 00
addi rsi 02 00 00 00
ret

# copy-bytes
loadb eax &rsi
storeb &rdx al
addi rsi 01 00 00 00
addi rdx 01 00 00 00
subi ecx 01 00 00 00
jne E7 FF FF FF # E7 FF FF FF = copy-bytes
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

# section-padding
db 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
db 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
db 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
db 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
db 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
db 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
db 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
db 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
db 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
db 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
db 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
db 00 00 00 00
