section .data
    data times 512 dw 0
    even_count dd 0
    odd_count dd 0
    big_count dd 0
    small_count dd 0
    divisor dd 2
    
    ; Заголовки для вывода
    even_msg db 'Четные числа:', 10 ; перевод строки аске Line Feed \n  
    even_msg_len equ $ - even_msg
    
    odd_msg db 'Нечетные числа:', 10
    odd_msg_len equ $ - odd_msg
    
    big_msg db 'Числа >=50000:', 10
    big_msg_len equ $ - big_msg
    
    small_msg db 'Числа <10000:', 10
    small_msg_len equ $ - small_msg
    
    newline db 10
    separator db ' '      ; разделитель
    buffer times 6 db 0   ; буфер для преобразования числа в строку

section .text
    global _start

_start:
    ; Инициализация указателей
    mov edi, data          ; четные числа (с 0 элемента)
    mov esi, data + 256    ; нечетные числа (с 128 элемента, 128*2=256)
    mov ebx, data + 512    ; >=50000 (с 256 элемента, 256*2=512)
    mov ecx, data + 768    ; <10000 (с 384 элемента, 384*2=768)
    mov ebp, [divisor]

main_loop:
    ; Генерация случайного числа
    rdrand eax
    and eax, 0xFFFF ; фильтрую исходное рандомное число под двух байтное

    ; Проверка четности
    push eax
    mov edx, 0
    div ebp
    cmp edx, 0
    pop eax
    jne .odd_number

    ; Четное число
    mov edx, [even_count]
    cmp edx, 127
    jae .check_big
    mov [edi + edx*2], ax
    inc dword [even_count]
    jmp .check_big

.odd_number:
    ; Нечетное число
    mov edx, [odd_count]
    cmp edx, 127
    jae .check_big
    mov [esi + edx*2], ax
    inc dword [odd_count]

.check_big:
    ; Проверка >=50000
    cmp ax, 50000
    jb .check_small
    mov edx, [big_count]
    cmp edx, 127
    jae .check_small
    mov [ebx + edx*2], ax
    inc dword [big_count]
    jmp .check_exit

.check_small:
    ; Проверка <10000
    cmp ax, 10000
    jae .check_exit
    mov edx, [small_count]
    cmp edx, 127
    jae .check_exit
    mov [ecx + edx*2], ax
    inc dword [small_count]

.check_exit:
    ; Проверка условий завершения
    cmp dword [even_count], 127
    jb main_loop
    cmp dword [odd_count], 127
    jb main_loop
    cmp dword [big_count], 127
    jb main_loop
    cmp dword [small_count], 127
    jb main_loop

; ==================== ВЫВОД МАССИВОВ ====================

; Вывод четных чисел
print_even:
    ; Вывод заголовка "Четные числа:"
    mov eax, 4            ; системный вызов sys_write (4)
    mov ebx, 1            ; файловый дескриптор stdout (1)
    mov ecx, even_msg     ; адрес строки с заголовком
    mov edx, even_msg_len ; длина строки заголовка
    int 0x80              ; вызов прерывания для вывода
    
    ; Проверка, есть ли четные числа
    cmp dword [even_count], 0  ; сравниваем счетчик четных чисел с 0
    je print_odd               ; если 0, переходим к выводу нечетных чисел
    
    ; Вывод массива четных чисел
    xor esi, esi               ; обнуляем индекс (ESI = 0)
    mov ecx, [even_count]      ; загружаем количество четных чисел в счетчик цикла
    
.print_even_loop:
    ; Загрузка текущего четного числа
    mov ax, [data + esi*2]     ; data[esi] - четные числа хранятся с 0 элемента
    push esi                   ; сохраняем индекс в стеке
    push ecx                   ; сохраняем счетчик цикла в стеке
    
    ; Преобразование числа в строку и вывод
    call print_number          ; вызов функции вывода числа
    
    ; Вывод разделителя (пробела)
    mov eax, 4            ; sys_write
    mov ebx, 1            ; stdout
    mov ecx, separator    ; адрес строки с разделителем
    mov edx, 1            ; длина разделителя (1 байт)
    int 0x80              ; выводим разделитель
    
    ; Восстановление регистров
    pop ecx               ; восстанавливаем счетчик цикла
    pop esi               ; восстанавливаем индекс
    
    ; Переход к следующему элементу
    inc esi               ; увеличиваем индекс
    loop .print_even_loop ; повторяем цикл, пока ECX != 0
    
    ; Перевод строки после массива
    mov eax, 4            ; sys_write
    mov ebx, 1            ; stdout
    mov ecx, newline      ; адрес строки с переводом строки
    mov edx, 1            ; длина (1 байт)
    int 0x80              ; выводим перевод строки

; ==================== ФУНКЦИЯ ВЫВОДА ЧИСЛА ====================
print_number:
    ; Инициализация для преобразования числа
    mov edi, buffer + 5   ; конец буфера
    mov byte [edi], 0 ; нулевой байт
    movzx eax, ax ;
    
.convert:
    dec edi
    xor edx, edx
    mov ebx, 10
    div ebx               ; делим на 10
    add dl, '0'           ; преобразуем цифру в символ
    mov [edi], dl         ; записываем в буфер
    test eax, eax
    jnz .convert

    ; Вычисляем длину строки
    mov ecx, buffer + 5
    sub ecx, edi          ; ecx = длина строки
    
    ; Вывод числа
    mov eax, 4            ; sys_write
    mov ebx, 1            ; stdout
    mov edx, ecx          ; длина строки
    mov ecx, edi          ; начало строки
    int 0x80
    
    ret

; ==================== ЗАВЕРШЕНИЕ ПРОГРАММЫ ====================
exit_program:
    ; Завершение программы
    mov eax, 1
    xor ebx, ebx
    int 0x80