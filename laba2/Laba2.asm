section .data
result dd 0x0
a dd 5678901
c dd 7890123
d dd 8901234
four db 0x4
one_hundred_twenty_three dd 123
one dd 1
two dd 2
buffer times 12 db 0
minus db '-'

section .text
global _start
_start:
; Вычисление числителя: c + 4*d - 123
; 4*d
mov eax, [d]
mov ecx, [four]
movzx ecx, cl
mul ecx            ; EDX:EAX = 4*d
push edx           ; сохраняем старшую часть 4*d
push eax           ; сохраняем младшую часть 4*d
; c + 4*d
mov eax, [c]
mov ecx, eax       ; ECX = c
pop eax            ; EAX = младшая часть 4*d
pop edx            ; EDX = старшая часть 4*d
add eax, ecx       ; EAX = (4*d)_low + c
adc edx, 0         ; EDX = (4*d)_high + 0 + CF
push edx           ; сохраняем старшую часть (c + 4*d)
push eax           ; сохраняем младшую часть (c + 4*d)
; (c + 4*d) - 123
mov eax, [one_hundred_twenty_three]
mov ecx, eax       ; ECX = 123
pop eax            ; EAX = младшая часть (c + 4*d)
pop edx            ; EDX = старшая часть (c + 4*d)
sub eax, ecx       ; EAX = (c + 4*d)_low - 123
sbb edx, 0         ; EDX = (c + 4*d)_high - 0 - CF
push edx           ; сохраняем старшую часть числителя
push eax           ; сохраняем младшую часть числителя
; Вычисление знаменателя: 1 - a/2
; a/2
mov eax, [a]
mov ecx, [two]
cdq                ; расширяем EAX в EDX:EAX для деления
idiv ecx           ; EAX = a/2, EDX = остаток
; 1 - a/2
mov ecx, [one]
sub ecx, eax       ; ECX = 1 - a/2
push ecx           ; сохраняем знаменатель
; Деление числителя на знаменатель
; Числитель в стеке (64 бита), знаменатель в стеке (32 бита)
pop ebx            ; EBX = знаменатель
pop eax            ; EAX = младшая часть числителя
pop edx            ; EDX = старшая часть числителя

idiv ebx           ; EAX = частное, EDX = остаток

; Проверяем знак результата
test eax, eax
jns .convert_positive  ; если положительный, переходим к преобразованию

; Для отрицательного числа: выводим минус и преобразуем в положительное
push eax           ; сохраняем результат
; Выводим знак минуса
mov eax, 4
mov ebx, 1
mov ecx, minus
mov edx, 1
int 0x80
pop eax            ; восстанавливаем результат
neg eax            ; преобразуем в положительное число

.convert_positive:
; Преобразование числа в строку (оригинальный цикл без изменений)
mov edi, buffer + 11
mov byte [edi], 10
mov ecx, 10

.loop:
    dec edi
    xor edx, edx
    div ecx
    add dl, '0'
    mov [edi], dl
    test eax, eax
    jnz .loop

; Вывод результата
mov eax, 4
mov ebx, 1
mov ecx, edi
mov edx, buffer + 12
sub edx, ecx
int 0x80

; Завершение программы
mov eax, 1
xor ebx, ebx
int 0x80