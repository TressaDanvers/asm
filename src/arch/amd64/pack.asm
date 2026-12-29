pack-forms:
push rax
push rbx
push rdx
push rdi
call :find-header-sememe
mov rdx rax
xor ebx ebx
pack-forms-loop:
call :fill-of-dynarray
cmp rbx rax
jae :pack-forms-done
call :load-reference-in-dynarray
mov rdi rax
loadb eax &rdi
cmpi eax fd 00 00 00
jae :pack-forms-next
or eax eax
je :pack-forms-next
cmpi eax 4b 00 00 00
je :pack-forms-next
cmpi eax 4c 00 00 00
je :pack-forms-next
call :form-of-record
storeb &rdi+07 al
call :size-of-form
call :resize-sememe
pack-forms-next:
addi rbx 01 00 00 00
jmp :pack-forms-loop
pack-forms-done:
pop rdi
pop rdx
pop rbx
pop rax
ret

form-of-record:
push rbx
push rcx
loadb ecx &rdi
add rcx rcx
movi ebx :mnemonic-operand-list
add rbx rcx
loadb ecx &rbx
loadb ebx &rbx+01
cmpi ecx 20 00 00 00
je :form-of-record-converted
cmpi ebx 20 00 00 00
je :form-of-record-converted
cmpi ebx 41 00 00 00
je :form-of-record-shift
cmpi ebx 42 00 00 00
je :form-of-record-move
cmpi ebx 43 00 00 00
je :form-of-record-immediate
cmpi ecx 40 00 00 00
je :form-of-record-relative
cmpi ecx 60 00 00 00
je :form-of-record-jump
xor eax eax
jmp :form-of-record-done
form-of-record-jump:
loadb eax &rdi+01
cmpi eax 02 00 00 00
jne :form-of-record-relative
form-of-record-converted:
loadb eax &rdi+07
jmp :form-of-record-done
form-of-record-shift:
call :shift-form
jmp :form-of-record-done
form-of-record-move:
call :move-immediate-form
jmp :form-of-record-done
form-of-record-immediate:
call :immediate-form
jmp :form-of-record-done
form-of-record-relative:
call :relative-form
form-of-record-done:
pop rcx
pop rbx
ret

shift-form:
push rbx
xor eax eax
load rbx &rdi+08
cmpi rbx 01 00 00 00
jne :shift-form-done
movi eax 01 00 00 00
shift-form-done:
pop rbx
ret

move-immediate-form:
push rbx
xor eax eax
loadb ebx &rdi+02
or ebx ebx
jne :move-immediate-form-done
loadb ebx &rdi+05
or ebx ebx
jne :move-immediate-form-unsigned
load rbx &rdi+08
shr rbx 20
or rbx rbx
je :move-immediate-form-unsigned
load rbx &rdi+08
sar rbx 1f
cmpi rbx ff ff ff ff
jne :move-immediate-form-done
movi eax 02 00 00 00
jmp :move-immediate-form-done
move-immediate-form-unsigned:
movi eax 01 00 00 00
move-immediate-form-done:
pop rbx
ret

immediate-form:
push rbx
push rcx
xor eax eax
loadb ecx &rdi+02
cmpi ecx 03 00 00 00
je :immediate-form-done
loadb ebx &rdi+05
or ebx ebx
jne :immediate-form-done
load rbx &rdi+08
cmpi ecx 02 00 00 00
jne :immediate-form-wide
shl rbx 30
sar rbx 30
jmp :immediate-form-range
immediate-form-wide:
shl rbx 20
sar rbx 20
immediate-form-range:
addi rbx 80 00 00 00
cmpi rbx 00 01 00 00
jae :immediate-form-done
movi eax 01 00 00 00
immediate-form-done:
pop rcx
pop rbx
ret

relative-form:
push rbx
xor eax eax
loadb ebx &rdi+01
or ebx ebx
jne :relative-form-done
loadb ebx &rdi
cmpi ebx 05 00 00 00
je :relative-form-done
loadb ebx &rdi+05
or ebx ebx
jne :relative-form-short
load rbx &rdi+08
addi rbx 80 00 00 00
cmpi rbx 00 01 00 00
jae :relative-form-done
relative-form-short:
movi eax 01 00 00 00
relative-form-done:
pop rbx
ret

resize-sememe:
push rax
push rbx
push rsi
load rbx &rdi+28
store &rdi+28 rax
sub rax rbx
mov rbx rax
mov rsi rdx
call :add-to-file-size
pop rsi
pop rbx
pop rax
ret

size-of-form:
push rbx
loadb ebx &rdi
cmpi ebx 01 00 00 00
je :size-of-form-one
cmpi ebx 02 00 00 00
je :size-of-form-two
cmpi ebx 03 00 00 00
jb :size-of-form-one
cmpi ebx 05 00 00 00
jb :size-of-form-stack
je :size-of-form-five
cmpi ebx 06 00 00 00
je :size-of-form-jump
cmpi ebx 0c 00 00 00
jb :size-of-form-registers
cmpi ebx 0f 00 00 00
jb :size-of-form-shift
je :size-of-form-move
cmpi ebx 16 00 00 00
jb :size-of-form-immediate
cmpi ebx 1d 00 00 00
jb :size-of-form-registers
cmpi ebx 21 00 00 00
jb :size-of-form-memory
cmpi ebx 2b 00 00 00
jb :size-of-form-branch
cmpi ebx 3d 00 00 00
jb :size-of-form-float
cmpi ebx 41 00 00 00
jb :size-of-form-float-memory
size-of-form-float:
call :prefix-size
addi rax 04 00 00 00
cmpi ebx 35 00 00 00
je :size-of-form-unprefixed
cmpi ebx 47 00 00 00
je :size-of-form-unprefixed
cmpi ebx 49 00 00 00
je :size-of-form-unprefixed
jmp :size-of-form-done
size-of-form-unprefixed:
subi rax 01 00 00 00
jmp :size-of-form-done
size-of-form-one:
movi eax 01 00 00 00
jmp :size-of-form-done
size-of-form-two:
movi eax 02 00 00 00
jmp :size-of-form-done
size-of-form-stack:
call :prefix-size
addi rax 01 00 00 00
jmp :size-of-form-done
size-of-form-five:
movi eax 05 00 00 00
jmp :size-of-form-done
size-of-form-jump:
call :size-of-jump
jmp :size-of-form-done
size-of-form-registers:
call :prefix-size
addi rax 02 00 00 00
jmp :size-of-form-done
size-of-form-shift:
loadb ebx &rdi+07
cmpi ebx 01 00 00 00
je :size-of-form-registers
call :prefix-size
addi rax 03 00 00 00
jmp :size-of-form-done
size-of-form-move:
call :size-of-move-immediate
jmp :size-of-form-done
size-of-form-immediate:
call :size-of-immediate
jmp :size-of-form-done
size-of-form-memory:
call :prefix-size
addi rax 02 00 00 00
cmpi ebx 1e 00 00 00
jne :size-of-form-address
addi rax 01 00 00 00
size-of-form-address:
mov rbx rax
call :address-size
add rax rbx
jmp :size-of-form-done
size-of-form-float-memory:
call :address-size
mov rbx rax
call :prefix-size
add rax rbx
addi rax 04 00 00 00
jmp :size-of-form-done
size-of-form-branch:
movi eax 02 00 00 00
loadb ebx &rdi+07
cmpi ebx 01 00 00 00
je :size-of-form-done
movi eax 06 00 00 00
size-of-form-done:
pop rbx
ret

size-of-jump:
push rbx
movi eax 02 00 00 00
loadb ebx &rdi+01
cmpi ebx 01 00 00 00
je :size-of-jump-register
cmpi ebx 02 00 00 00
je :size-of-jump-memory
loadb ebx &rdi+07
cmpi ebx 01 00 00 00
je :size-of-jump-done
movi eax 05 00 00 00
jmp :size-of-jump-done
size-of-jump-register:
call :prefix-size
addi rax 02 00 00 00
jmp :size-of-jump-done
size-of-jump-memory:
call :address-size
mov rbx rax
call :prefix-size
add rax rbx
addi rax 02 00 00 00
size-of-jump-done:
pop rbx
ret

prefix-size:
push rbx
call :rex-of
or rax rax
je :prefix-size-operand
movi eax 01 00 00 00
prefix-size-operand:
loadb ebx &rdi+02
cmpi ebx 02 00 00 00
jne :prefix-size-done
addi rax 01 00 00 00
prefix-size-done:
pop rbx
ret

rex-of:
push rbx
call :register-extensions
mov rbx rax
call :wide-extension
or rax rbx
jne :rex-of-fixed
call :needs-low-byte-rex
or eax eax
je :rex-of-done
xor eax eax
rex-of-fixed:
addi eax 40 00 00 00
rex-of-done:
pop rbx
ret

register-extensions:
push rbx
push rcx
loadb ebx &rdi+04
loadb ecx &rdi+03
call :first-is-reg-field
or eax eax
je :register-extensions-ordered
mov rax rbx
mov rbx rcx
mov rcx rax
register-extensions-ordered:
andi ebx 08 00 00 00
shr rbx 01
shr rcx 03
mov rax rbx
or rax rcx
pop rcx
pop rbx
ret

first-is-reg-field:
loadb eax &rdi+01
cmpi eax 02 00 00 00
je :first-is-reg-field-yes
loadb eax &rdi
cmpi eax 1d 00 00 00
jae :first-is-reg-field-yes
xor eax eax
ret
first-is-reg-field-yes:
movi eax 01 00 00 00
ret

wide-extension:
push rbx
xor eax eax
loadb ebx &rdi+02
or ebx ebx
jne :wide-extension-done
loadb ebx &rdi
cmpi ebx 07 00 00 00
jb :wide-extension-done
cmpi ebx 0f 00 00 00
jne :wide-extension-set
loadb ebx &rdi+07
cmpi ebx 01 00 00 00
je :wide-extension-done
wide-extension-set:
movi eax 08 00 00 00
wide-extension-done:
pop rbx
ret

needs-low-byte-rex:
push rbx
xor eax eax
loadb ebx &rdi+02
cmpi ebx 03 00 00 00
jne :needs-low-byte-rex-done
loadb ebx &rdi+03
cmpi ebx 04 00 00 00
jae :needs-low-byte-rex-set
loadb ebx &rdi
cmpi ebx 16 00 00 00
jb :needs-low-byte-rex-done
cmpi ebx 1c 00 00 00
ja :needs-low-byte-rex-done
loadb ebx &rdi+04
cmpi ebx 04 00 00 00
jb :needs-low-byte-rex-done
needs-low-byte-rex-set:
movi eax 01 00 00 00
needs-low-byte-rex-done:
pop rbx
ret

size-of-move-immediate:
push rbx
call :prefix-size
loadb ebx &rdi+02
cmpi ebx 01 00 00 00
je :size-of-move-immediate-double
cmpi ebx 02 00 00 00
je :size-of-move-immediate-word
cmpi ebx 03 00 00 00
je :size-of-move-immediate-byte
loadb ebx &rdi+07
cmpi ebx 01 00 00 00
je :size-of-move-immediate-double
cmpi ebx 02 00 00 00
je :size-of-move-immediate-extended
addi rax 09 00 00 00
jmp :size-of-move-immediate-done
size-of-move-immediate-extended:
addi rax 06 00 00 00
jmp :size-of-move-immediate-done
size-of-move-immediate-double:
addi rax 05 00 00 00
jmp :size-of-move-immediate-done
size-of-move-immediate-word:
addi rax 03 00 00 00
jmp :size-of-move-immediate-done
size-of-move-immediate-byte:
addi rax 02 00 00 00
size-of-move-immediate-done:
pop rbx
ret

size-of-immediate:
push rbx
push rcx
call :prefix-size
addi rax 03 00 00 00
loadb ebx &rdi+07
cmpi ebx 01 00 00 00
je :size-of-immediate-done
loadb ecx &rdi+02
cmpi ecx 03 00 00 00
je :size-of-immediate-done
addi rax 01 00 00 00
cmpi ecx 02 00 00 00
je :size-of-immediate-done
addi rax 02 00 00 00
size-of-immediate-done:
pop rcx
pop rbx
ret

address-size:
push rbx
xor eax eax
loadb ebx &rdi+04
andi ebx 07 00 00 00
cmpi ebx 04 00 00 00
jne :address-size-short
movi eax 01 00 00 00
address-size-short:
loadb ebx &rdi+07
cmpi ebx 01 00 00 00
jne :address-size-long
addi rax 01 00 00 00
address-size-long:
cmpi ebx 02 00 00 00
jne :address-size-done
addi rax 04 00 00 00
address-size-done:
pop rbx
ret
