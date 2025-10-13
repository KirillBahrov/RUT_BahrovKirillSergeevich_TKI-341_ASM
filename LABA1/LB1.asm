section .data
    num1 dd 3933384589     
    num2 dd 971413658     
    num3 dw 48330         
    num4 dw 22467         
    num5 db 162           
    num6 db 5            

section .text
    global _start

_start:
    ; Загрузка исходных значений в регистры
    MOV EAX, [num1]   
    MOV EBX, [num2]   
    MOV DI,  [num3]   
    MOV SI,  [num4]   
    MOV CH,  [num5]   
    MOV CL,  [num6]             

    ; Пункт 7: Обмен EAX и EBX 4-мя способами
    ; Способ 1: Через временный регистр EDX
    MOV EDX, EAX
    MOV EAX, EBX
    MOV EBX, EDX
    
    ; Восстановление значений
    MOV EAX, [num1]
    MOV EBX, [num2]
    
    ; Способ 2: Арифметический (сложение/вычитание)
    ADD EAX, EBX
    SUB EBX, EAX
    ADD EAX, EBX
    NEG EBX
    
    ; Восстановление значений
    MOV EAX, [num1]
    MOV EBX, [num2]
    
    ; Способ 3: Через стек
    PUSH EAX
    PUSH EBX
    POP EAX
    POP EBX
    
    ; Восстановление значений
    MOV EAX, [num1]
    MOV EBX, [num2]
    
    ; Способ 4: Команда XCHG
    XCHG EAX, EBX

    ; Пункт 8: Обмен DI и SI 4-мя способами
    ; Восстановление значений
    MOV DI, [num3]
    MOV SI, [num4]
    
    ; Способ 1: Через временный регистр DX
    MOV DX, DI
    MOV DI, SI
    MOV SI, DX
    
    ; Восстановление значений
    MOV DI, [num3]
    MOV SI, [num4]
    
    ; Способ 2: Арифметический (XOR)
    XOR DI, SI
    XOR SI, DI
    XOR DI, SI
    
    ; Восстановление значений
    MOV DI, [num3]
    MOV SI, [num4]
    
    ; Способ 3: Через стек
    PUSH DI
    PUSH SI
    POP DI
    POP SI
    
    ; Восстановление значений
    MOV DI, [num3]
    MOV SI, [num4]
    
    ; Способ 4: Команда XCHG
    XCHG DI, SI

    ; Пункт 9: Обмен CH и CL 4-мя способами
    ; Восстановление значений
    MOV CH, [num5]
    MOV CL, [num6]
    
    ; Способ 1: Через временный регистр DL
    MOV DL, CH
    MOV CH, CL
    MOV CL, DL
    
    ; Восстановление значений
    MOV CH, [num5]
    MOV CL, [num6]
    
    ; Способ 2: Арифметический (XOR)
    XOR CH, CL
    XOR CL, CH
    XOR CH, CL
    
    ; Восстановление значений
    MOV CH, [num5]
    MOV CL, [num6]
    
    ; Способ 3: Через стек (используем AX)
    PUSH AX
    MOV AL, CH
    MOV CH, CL
    MOV CL, AL
    POP AX
    
    ; Восстановление значений
    MOV CH, [num5]
    MOV CL, [num6]
    
    ; Способ 4: Команда XCHG
    XCHG CH, CL

    ; Пункт 10: Переслать числа из пункта 8 в 16-разрядные РОН без потери знака
    ; После выполнения пункта 8 у нас в DI и SI находятся обмененные значения
    MOV AX, DI      ; пересылка DI в AX
    MOV BX, SI      ; пересылка SI в BX
    ; Можно использовать и другие 16-битные регистры: CX, DX

    ; Пункт 11: Переслать числа из пункта 9 в 32-разрядные РОН расширенные нулем
    ; После выполнения пункта 9 у нас в CH и CL находятся обмененные значения
    MOVZX EAX, CH   ; расширение нулем CH в EAX
    MOVZX EBX, CL   ; расширение нулем CL в EBX
    ; Можно использовать и другие 32-битные регистры: ECX, EDX

    ; Завершение программы
    MOV EAX, 1
    XOR EBX, EBX
    INT 0x80