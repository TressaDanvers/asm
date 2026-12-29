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

find-elf-header-fault:
push rdx
load eax &rdi+35
andi rax ff ff 00 00
cmpi eax 3e 00 00 00
movi eax :machine-fault-str
jne :find-elf-header-fault-done
load eax &rdi+33
andi rax ff ff 00 00
subi rax 02 00 00 00
cmpi rax 01 00 00 00
movi eax :file-type-fault-str
ja :find-elf-header-fault-done
load eax &rdi+43
cmpi eax 01 00 00 00
movi eax :segment-type-fault-str
jne :find-elf-header-fault-done
load eax &rdi+47
andi rax 01 00 00 00
movi eax :segment-flags-fault-str
je :find-elf-header-fault-done
load rax &rdi+4b
andi rax ff 0f 00 00
movi eax :load-address-fault-str
jne :find-elf-header-fault-done
load eax &rdi+33
andi rax ff ff 00 00
load rdx &rdi+4b
or rdx rdx
jne :find-elf-header-fault-entry
cmpi eax 02 00 00 00
movi eax :load-address-fault-str
je :find-elf-header-fault-done
find-elf-header-fault-entry:
call :is-elf-entry-valid
or eax eax
movi eax :entry-point-fault-str
je :find-elf-header-fault-done
load rax &rdi+5b
load rdx &rdi+08
cmp rax rdx
movi eax :memory-size-fault-str
jb :find-elf-header-fault-done
xor eax eax
find-elf-header-fault-done:
pop rdx
ret
file-type-fault-str:
db "file type fault: " 00
segment-type-fault-str:
db "segment type fault: " 00
segment-flags-fault-str:
db "segment flags fault: " 00

is-elf-entry-valid:
push rdx
load rax &rdi+37
or rax rax
jne :is-elf-entry-valid-range
load eax &rdi+33
andi rax ff ff 00 00
cmpi eax 03 00 00 00
je :is-elf-entry-valid-yes
is-elf-entry-valid-range:
load rax &rdi+37
load rdx &rdi+4b
sub rax rdx
subi rax 78 00 00 00
load rdx &rdi+08
subi rdx 78 00 00 00
cmp rax rdx
jae :is-elf-entry-valid-no
is-elf-entry-valid-yes:
movi eax 01 00 00 00
pop rdx
ret
is-elf-entry-valid-no:
xor eax eax
pop rdx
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
