convert-pe-header:
load rdx &rax+28
cmpi rdx 14 00 00 00
jne :convert-header-size-fault
call :decode-data-record
load rdx &rax+36
shr rdx 20
or rdx rdx
jne :convert-header-address-fault
movi edx 4c 00 00 00
storeb &rax dl
movi edx 03 00 00 00
store &rax+20 rdx
movi edx 00 06 00 00
store &rax+28 rdx
load rdx &rax+36
addi rdx 00 0e 00 00
ret

add-import-symbols:
push rax
push rbx
push rcx
push rsi
push rdi
movi ebx :import-name-list
movi edi 00 02 00 00
add-import-symbol:
loadb eax &rbx
or eax eax
je :add-import-symbols-done
mov rsi rbx
call :string-size
mov rcx rax
subi rcx 01 00 00 00
movi esi 03 00 00 00
call :new-symbol
store &rax+01 rdi
push rbx
mov rbx rax
mov rsi rdx
call :append-reference-to-dynarray
mov rdx rsi
pop rbx
add rbx rcx
addi rbx 01 00 00 00
addi rdi 07 00 00 00
jmp :add-import-symbol
add-import-symbols-done:
pop rdi
pop rsi
pop rcx
pop rbx
pop rax
ret
import-name-list:
db "ExitProcess" 00
db "GetStdHandle" 00
db "GetCommandLineA" 00
db "CreateFileA" 00
db "ReadFile" 00
db "WriteFile" 00
db "CloseHandle" 00
db "GetFileSizeEx" 00
db "SetFilePointerEx" 00
db "CreateDirectoryA" 00
db "GetProcessHeap" 00
db "HeapAlloc" 00
db "HeapFree" 00
db "HeapReAlloc" 00
db "GetLastError" 00
db 00

set-import-targets:
push rax
push rbx
push rcx
xor ecx ecx
set-import-target:
call :fill-of-dynarray
cmp rcx rax
jae :set-import-targets-done
mov rbx rcx
call :load-reference-in-dynarray
addi rcx 01 00 00 00
loadb ebx &rax
cmpi ebx 03 00 00 00
jne :set-import-target
load rbx &rax+01
add rbx rdx
store &rax+09 rbx
jmp :set-import-target
set-import-targets-done:
pop rcx
pop rbx
pop rax
ret

image-padding:
push rax
xor ecx ecx
call :find-header-sememe
or rax rax
je :image-padding-done
loadb ecx &rax
cmpi ecx 4c 00 00 00
je :image-padding-measure
xor ecx ecx
jmp :image-padding-done
image-padding-measure:
load rcx &rax+08
not rcx
addi rcx 01 00 00 00
andi rcx ff 01 00 00
image-padding-done:
pop rax
ret

find-pe-header-fault:
push rdx
load eax &rdi+30
andi rax ff ff 00 00
cmpi eax 64 86 00 00
movi eax :machine-fault-str
jne :find-pe-header-fault-done
load eax &rdi+42
andi rax ff ff 00 00
subi rax 02 00 00 00
cmpi rax 01 00 00 00
movi eax :subsystem-fault-str
ja :find-pe-header-fault-done
load rax &rdi+36
andi rax ff ff 00 00
movi eax :load-address-fault-str
jne :find-pe-header-fault-done
load rax &rdi+36
or rax rax
movi eax :load-address-fault-str
je :find-pe-header-fault-done
load eax &rdi+32
subi rax 00 14 00 00
load rdx &rdi+08
subi rdx 00 06 00 00
cmp rax rdx
movi eax :entry-point-fault-str
jae :find-pe-header-fault-done
load eax &rdi+3e
load rdx &rdi+08
subi rdx 00 02 00 00
cmp rax rdx
movi eax :memory-size-fault-str
jb :find-pe-header-fault-done
xor eax eax
find-pe-header-fault-done:
pop rdx
ret
subsystem-fault-str:
db "subsystem fault: " 00

encode-pe-header:
push rbx
push rdx
call :clear-pe-header
movi ebx :pe-header-template
movi edx 70 01 00 00
call :memcpy
push rsi
addi rsi 00 02 00 00
call :write-import-section
pop rsi
call :copy-pe-header-fields
call :encode-pe-sizes
addi rsi 00 06 00 00
pop rdx
pop rbx
ret

copy-pe-header-fields:
push rax
push rbx
push rdx
movi eax :pe-header-field-list
copy-pe-header-field:
load ebx &rax
or ebx ebx
je :copy-pe-header-fields-done
mov rdx rbx
shr rdx 18
push rsi
push rbx
andi rbx ff ff 00 00
add rsi rbx
pop rbx
shr rbx 10
andi rbx ff 00 00 00
add rbx rdi
call :memcpy
pop rsi
addi rax 04 00 00 00
jmp :copy-pe-header-field
copy-pe-header-fields-done:
pop rdx
pop rbx
pop rax
ret
pe-header-field-list:
db 44 00 30 02
db 68 00 32 04
db 70 00 36 08
db 50 01 3E 04
db 9C 00 42 02
db 00 00 00 00

encode-pe-sizes:
push rax
push rbx
load rax &rdi+08
addi rax ff 01 00 00
andi rax 00 fe ff ff
subi rax 00 02 00 00
mov rbx rsi
addi rbx 58 01 00 00
store &rbx eax
load eax &rdi+3e
addi rax ff 1f 00 00
andi rax 00 f0 ff ff
mov rbx rsi
addi rbx 90 00 00 00
store &rbx eax
pop rbx
pop rax
ret

clear-pe-header:
push rax
push rbx
push rdx
xor eax eax
mov rbx rsi
mov rdx rsi
addi rdx 00 06 00 00
clear-pe-header-byte:
storeb &rbx al
addi rbx 01 00 00 00
cmp rbx rdx
jb :clear-pe-header-byte
pop rdx
pop rbx
pop rax
ret

pe-header-template:
db 4D 5A 00 00 00 00 00 00 00 00 00 00 00 00 00 00
db 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
db 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
db 00 00 00 00 00 00 00 00 00 00 00 00 40 00 00 00
db 50 45 00 00 00 00 01 00 00 00 00 00 00 00 00 00
db 00 00 00 00 F0 00 23 00 0B 02 00 00 00 00 00 00
db 00 00 00 00 00 00 00 00 00 00 00 00 00 10 00 00
db 00 00 00 00 00 00 00 00 00 10 00 00 00 02 00 00
db 06 00 00 00 00 00 00 00 06 00 00 00 00 00 00 00
db 00 00 00 00 00 02 00 00 00 00 00 00 00 00 00 00
db 00 00 80 00 00 00 00 00 00 10 00 00 00 00 00 00
db 00 00 10 00 00 00 00 00 00 10 00 00 00 00 00 00
db 00 00 00 00 10 00 00 00 00 00 00 00 00 00 00 00
db 00 00 00 00 28 00 00 00 00 00 00 00 00 00 00 00
db 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
db 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
db 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
db 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
db 00 00 00 00 00 00 00 00 00 00 00 00 80 00 00 00
db 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
db 00 00 00 00 00 00 00 00 2E 72 61 73 6D 00 00 00
db 00 00 00 00 00 10 00 00 00 00 00 00 00 02 00 00
db 00 00 00 00 00 00 00 00 00 00 00 00 60 00 00 E0

write-import-section:
push rax
push rbx
push rcx
push rdx
push rsi
push rdi
mov rdi rsi
movi ebx :import-thunks
movi edx :import-thunks-end
sub rdx rbx
call :memcpy
mov rax rdx
addi rax 07 00 00 00
andi rax f8 ff ff ff
add rsi rax
call :write-import-names
movi eax :import-address-table
sub rax rbx
mov rbx rsi
mov rsi rdi
add rsi rax
movi edx 80 00 00 00
call :memcpy
mov rcx rsi
mov rsi rbx
addi rsi 80 00 00 00
call :write-import-descriptor
pop rdi
pop rsi
pop rdx
pop rcx
pop rbx
pop rax
ret

write-import-names:
push rax
push rbx
push rdx
push rsi
movi ebx :import-name-list
mov rdx rsi
addi rdx b6 00 00 00
write-import-name:
mov rax rdx
call :convert-to-rva
store &rsi rax
addi rsi 08 00 00 00
addi rdx 02 00 00 00
write-import-name-byte:
loadb eax &rbx
storeb &rdx al
addi rbx 01 00 00 00
addi rdx 01 00 00 00
or eax eax
jne :write-import-name-byte
mov rax rdx
sub rax rdi
andi eax 01 00 00 00
add rdx rax
loadb eax &rbx
or eax eax
jne :write-import-name
pop rsi
pop rdx
pop rbx
pop rax
ret

write-import-descriptor:
push rax
push rbx
push rdx
push rsi
mov rax rbx
call :convert-to-rva
store &rsi eax
mov rax rsi
addi rax 28 00 00 00
call :convert-to-rva
store &rsi+0c eax
mov rax rcx
call :convert-to-rva
store &rsi+10 eax
mov rbx rdi
subi rbx d8 00 00 00
store &rbx eax
mov rax rsi
call :convert-to-rva
mov rbx rdi
subi rbx 30 01 00 00
store &rbx eax
addi rsi 28 00 00 00
movi ebx :kernel32-dll-str
movi edx 0d 00 00 00
call :memcpy
pop rsi
pop rdx
pop rbx
pop rax
ret
kernel32-dll-str:
db "KERNEL32.dll" 00

convert-to-rva:
sub rax rdi
addi rax 00 10 00 00
ret

import-thunks:
call :call-import
ret
db 00
call :call-import
ret
db 08
call :call-import
ret
db 10
call :call-import
ret
db 18
call :call-import
ret
db 20
call :call-import
ret
db 28
call :call-import
ret
db 30
call :call-import
ret
db 38
call :call-import
ret
db 40
call :call-import
ret
db 48
call :call-import
ret
db 50
call :call-import
ret
db 58
call :call-import
ret
db 60
call :call-import
ret
db 68
call :call-import
ret
db 70
db 00 00 00 00 00 00 00

call-import:
mov rax rsp
call :find-import-slot
import-address-table:
db 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
db 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
db 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
db 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
db 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
db 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
db 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
db 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
find-import-slot:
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
call :jump-to-import
load rdx &rsp+50
load rcx &rsp+48
load rsp &rsp+40
ret

jump-to-import:
jmp rax
import-thunks-end:
