print-graphemes:
push rax
push rbx
push rdx
push rsi
call :bytes-of-graphemes
mov rsi rbx
mov rbx rax
call :write-file
mov rsi rbx
call :free
pop rsi
pop rdx
pop rbx
pop rax
ret

print-view:
push rax
push rbx
push rdx
push rsi
call :fill-of-dynarray
cmp rcx rax
ja :index-out-of-bounds-fault
cmp rdx rcx
ja :index-out-of-bounds-fault
je :print-view-done
push rbx
mov rbx rdx
call :get-in-dynarray
mov rdx rcx
sub rdx rbx
mov rbx rax
pop rsi
call :write-file
print-view-done:
pop rsi
pop rdx
pop rbx
pop rax
ret

find-marker:
push rcx
push rdx
push rdi
call :fill-of-dynarray
mov rcx rax
load rdi &rsi+18
find-marker-loop:
cmp rdx rcx
jae :find-marker-missing
or rdx rdx
je :find-marker-compare
mov rax rdi
add rax rdx
loadb eax &rax+ff
cmpi eax 0a 00 00 00
jne :find-marker-next
find-marker-compare:
push rdx
push rsi
mov rsi rdi
add rsi rdx
mov rdx rdi
add rdx rcx
call :is-marker-line
pop rsi
pop rdx
or eax eax
jne :find-marker-found
find-marker-next:
addi rdx 01 00 00 00
jmp :find-marker-loop
find-marker-found:
mov rax rdx
jmp :find-marker-done
find-marker-missing:
mov rax rcx
find-marker-done:
pop rdi
pop rdx
pop rcx
ret

bytes-of-graphemes:
push rbx
push rcx
push rsi
push rdi
call :fill-of-dynarray
mov rcx rax
push rsi
mov rsi rax
shl rsi 02
call :alloc
pop rsi
mov rdi rax
push rax
xor ebx ebx
bytes-of-graphemes-loop:
cmp rbx rcx
jae :bytes-of-graphemes-done
call :get-in-dynarray
call :store-grapheme
addi rbx 01 00 00 00
jmp :bytes-of-graphemes-loop
bytes-of-graphemes-done:
mov rdx rdi
pop rax
sub rdx rax
pop rdi
pop rsi
pop rcx
pop rbx
ret

store-grapheme:
push rdx
load edx &rax
store-grapheme-loop:
storeb &rdi dl
addi rdi 01 00 00 00
shr rdx 08
jne :store-grapheme-loop
pop rdx
ret

is-marker-line:
push rbx
push rsi
push rbx
movi ebx :file-comment-str
call :skip-text
pop rbx
or eax eax
je :is-marker-line-done
call :skip-text
or eax eax
je :is-marker-line-done
xor eax eax
cmp rsi rdx
jae :is-marker-line-done
loadb ebx &rsi
cmpi ebx 0a 00 00 00
jne :is-marker-line-done
movi eax 01 00 00 00
is-marker-line-done:
pop rsi
pop rbx
ret

file-comment-str:
db "# file: " 00
