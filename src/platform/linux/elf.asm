convert-elf-header:
load rdx &rax+28
cmpi rdx 3b 00 00 00
jne :convert-header-size-fault
call :decode-data-record
load rdx &rax+4b
shr rdx 20
or rdx rdx
jne :convert-header-address-fault
movi edx 4b 00 00 00
storeb &rax dl
movi edx 03 00 00 00
store &rax+20 rdx
movi edx 78 00 00 00
store &rax+28 rdx
load rdx &rax+4b
ret

encode-elf-header:
push rax
push rbx
push rdx
movi ebx :elf-header-template
movi edx 78 00 00 00
call :memcpy
movi eax :elf-header-field-list
encode-elf-header-field:
loadb edx &rax+02
or edx edx
je :encode-elf-header-done
push rsi
loadb ebx &rax
add rsi rbx
loadb ebx &rax+01
add rbx rdi
call :memcpy
pop rsi
addi rax 03 00 00 00
jmp :encode-elf-header-field
encode-elf-header-done:
addi rsi 78 00 00 00
pop rdx
pop rbx
pop rax
ret
elf-header-template:
db 7F 45 4C 46 02 00 01 00 00 00 00 00 00 00 00 00
db 00 00 00 00 01 00 00 00 00 00 00 00 00 00 00 00
db 40 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
db 00 00 00 00 40 00 38 00 01 00 00 00 00 00 00 00
db 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
db 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
db 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
db 00 00 00 00 00 00 00 00
elf-header-field-list:
db 05 30 01
db 07 31 02
db 10 33 04
db 18 37 08
db 30 3F 04
db 40 43 08
db 50 4B 10
db 60 08 08
db 68 5B 10
db 00 00 00
