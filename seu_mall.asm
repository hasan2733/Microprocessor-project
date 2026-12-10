; Southeast Shopping Mall - Smart Super Shop Billing System
; 8086 Assembly for EMU8086 (DOS .COM program)
;
; Flow: category -> product -> quantity (1-5) -> more shopping / bill
;       -> optional SEU10 discount on bills of at least 50 Tk
;       -> optional lucky-number game.

org 100h

start:
    mov ah, 00h
    mov al, 03h                 ; clear screen / set text mode
    int 10h

    lea dx, msg_menu
    mov ah, 09h
    int 21h

    mov ah, 01h
    int 21h

    cmp al, '1'
    je stationary
    cmp al, '2'
    je dairy
    cmp al, '3'
    je chocolate
    cmp al, '4'
    je generate_bill
    jmp invalid

; ---------------- Stationery ----------------
stationary:
    lea dx, msg_stationary
    mov ah, 09h
    int 21h
    mov ah, 01h
    int 21h
    cmp al, '1'
    je pen
    cmp al, '2'
    je notebook
    cmp al, '3'
    je pencil
    cmp al, '4'
    je highlighter
    jmp invalid

pen:
    mov product_price, 02
    mov product_name, offset name_pen
    jmp quantity_input

notebook:
    mov product_price, 03
    mov product_name, offset name_notebook
    jmp quantity_input

pencil:
    mov product_price, 02
    mov product_name, offset name_pencil
    jmp quantity_input

highlighter:
    mov product_price, 03
    mov product_name, offset name_highlighter
    jmp quantity_input

; ---------------- Dairy ----------------
dairy:
    lea dx, msg_dairy
    mov ah, 09h
    int 21h
    mov ah, 01h
    int 21h
    cmp al, '1'
    je milk
    cmp al, '2'
    je cheese
    cmp al, '3'
    je butter
    jmp invalid

milk:
    mov product_price, 05
    mov product_name, offset name_milk
    jmp quantity_input

cheese:
    mov product_price, 06
    mov product_name, offset name_cheese
    jmp quantity_input

butter:
    mov product_price, 06
    mov product_name, offset name_butter
    jmp quantity_input

; ---------------- Chocolate ----------------
chocolate:
    lea dx, msg_chocolate
    mov ah, 09h
    int 21h
    mov ah, 01h
    int 21h
    cmp al, '1'
    je kitkat
    cmp al, '2'
    je dairymilk
    cmp al, '3'
    je kinderjoy
    cmp al, '4'
    je snickers
    jmp invalid

kitkat:
    mov product_price, 02
    mov product_name, offset name_kitkat
    jmp quantity_input

dairymilk:
    mov product_price, 03
    mov product_name, offset name_dairymilk
    jmp quantity_input

kinderjoy:
    mov product_price, 06
    mov product_name, offset name_kinderjoy
    jmp quantity_input

snickers:
    mov product_price, 05
    mov product_name, offset name_snickers
    jmp quantity_input

; ---------------- Quantity and cart ----------------
quantity_input:
    ; The cart arrays hold 10 entries. Never write past them.
    cmp item_count, 10
    jae cart_full

quantity_prompt:
    lea dx, msg_quantity
    mov ah, 09h
    int 21h
    mov ah, 01h
    int 21h
    sub al, 30h                 ; ASCII digit -> number
    cmp al, 1
    jb quantity_invalid         ; unsigned checks also reject non-digits
    cmp al, 5
    ja quantity_invalid
    mov item_quantity, al

    ; Store product name pointer: products is a word array.
    mov al, item_count
    mov ah, 0
    mov si, ax
    mov bx, si
    shl bx, 1
    mov ax, product_name
    mov products[bx], ax

    ; Store quantity: quantities is a byte array.
    mov al, item_quantity
    mov quantities[si], al
    inc item_count

    ; total is a word: 10 items x 6 Tk x quantity 5 can reach 300 Tk,
    ; which would overflow the original byte-sized total.
    mov al, product_price
    mov ah, 0
    mov bl, item_quantity
    mul bl                      ; AX = price x quantity
    add total, ax

more_shopping:
    lea dx, msg_more
    mov ah, 09h
    int 21h
    mov ah, 01h
    int 21h
    cmp al, '1'
    je start
    cmp al, '0'
    je generate_bill

    lea dx, msg_invalid
    mov ah, 09h
    int 21h
    jmp more_shopping           ; retry here instead of losing context

quantity_invalid:
    lea dx, msg_invalid
    mov ah, 09h
    int 21h
    jmp quantity_prompt

cart_full:
    lea dx, msg_cart_full
    mov ah, 09h
    int 21h
    jmp generate_bill

; ---------------- Bill ----------------
generate_bill:
    lea dx, msg_bill_header
    mov ah, 09h
    int 21h

    lea dx, msg_items
    mov ah, 09h
    int 21h

    cmp item_count, 0
    jne print_items
    lea dx, msg_no_items
    mov ah, 09h
    int 21h
    jmp done_print

print_items:
    mov cl, item_count
    mov ch, 0
    mov si, 0

print_loop:
    cmp si, cx
    je done_print
    mov bx, si
    shl bx, 1
    mov dx, [products+bx]
    mov ah, 09h
    int 21h

    lea dx, msg_qty_inline
    mov ah, 09h
    int 21h

    mov dl, quantities[si]
    add dl, 30h
    mov ah, 02h
    int 21h

    lea dx, msg_newline
    mov ah, 09h
    int 21h

    inc si
    jmp print_loop

done_print:
    lea dx, msg_total
    mov ah, 09h
    int 21h
    mov ax, total
    call print_number

    ; Discount is offered only when the total is at least 50 Tk.
    cmp total, 50
    jb no_discount

    lea dx, msg_code
    mov ah, 09h
    int 21h

    ; Read all five characters before comparing. The original code jumped
    ; away on the first mismatch, leaving the rest of a typed code buffered
    ; to be consumed as the next menu/game choice.
    mov si, 0
read_code_loop:
    cmp si, 5
    je check_code
    mov ah, 01h
    int 21h
    mov code_input[si], al
    inc si
    jmp read_code_loop

check_code:
    cmp code_input[0], 'S'
    jne no_discount
    cmp code_input[1], 'E'
    jne no_discount
    cmp code_input[2], 'U'
    jne no_discount
    cmp code_input[3], '1'
    jne no_discount
    cmp code_input[4], '0'
    jne no_discount

    mov ax, total
    mov dx, 0
    mov bx, 10
    div bx                      ; AX = 10% of total (integer Tk)
    mov discount, ax
    jmp final_amount

no_discount:
    mov discount, 0

final_amount:
    mov ax, total
    sub ax, discount
    mov final_bill, ax

    lea dx, msg_discount
    mov ah, 09h
    int 21h
    mov ax, discount
    call print_number

    lea dx, msg_final_amount
    mov ah, 09h
    int 21h
    mov ax, final_bill
    call print_number

; ---------------- Lucky game ----------------
game_menu:
    lea dx, msg_game
    mov ah, 09h
    int 21h
    mov ah, 01h
    int 21h
    cmp al, '1'
    je play_game
    cmp al, '0'
    je exit
    lea dx, msg_invalid
    mov ah, 09h
    int 21h
    jmp game_menu

play_game:
    lea dx, msg_guess
    mov ah, 09h
    int 21h
    mov ah, 01h
    int 21h
    cmp al, '1'
    jb guess_invalid
    cmp al, '9'
    ja guess_invalid
    mov bl, al                  ; BL = guessed digit

    mov ah, 2ch                 ; DOS time: DL = hundredths of a second
    int 21h
    mov al, dl
    mov ah, 0
    mov cl, 9
    div cl                      ; AH = remainder 0-8
    inc ah                      ; lucky number is now 1-9, as prompted
    add ah, 30h
    cmp bl, ah
    je reward
    jmp lose

guess_invalid:
    lea dx, msg_invalid
    mov ah, 09h
    int 21h
    jmp play_game

reward:
    lea dx, msg_reward
    mov ah, 09h
    int 21h
    cmp final_bill, 0
    je updated_bill             ; never let a 0 Tk bill underflow to 65535
    dec final_bill
    jmp updated_bill

lose:
    lea dx, msg_lose
    mov ah, 09h
    int 21h
    add final_bill, 2
    jmp updated_bill

updated_bill:
    lea dx, msg_updated
    mov ah, 09h
    int 21h
    mov ax, final_bill
    call print_number
    jmp exit

invalid:
    lea dx, msg_invalid
    mov ah, 09h
    int 21h
    lea dx, msg_press_key
    mov ah, 09h
    int 21h
    mov ah, 01h                 ; wait, otherwise start: clears the message
    int 21h
    jmp start

exit:
    mov ah, 4ch
    int 21h

; Print AX as a three-digit decimal number (000-999).
; The largest possible bill here is 300 Tk, so two digits were not enough.
print_number proc
    push bx
    push dx
    mov dx, 0
    mov bx, 100
    div bx                      ; AX = hundreds, DX = remainder
    push dx
    mov dl, al
    add dl, 30h
    mov ah, 02h
    int 21h
    pop ax                      ; AX = remainder (0-99)
    mov dx, 0
    mov bx, 10
    div bx                      ; AX = tens, DX = ones
    push dx
    mov dl, al
    add dl, 30h
    mov ah, 02h
    int 21h
    pop dx
    add dl, 30h
    mov ah, 02h
    int 21h
    pop dx
    pop bx
    ret
print_number endp

; ---------------- Variables ----------------
total         dw 0
discount      dw 0
final_bill    dw 0
product_price db 0
item_quantity db ?
product_name  dw ?
products      dw 10 dup(?)
quantities    db 10 dup(?)
item_count    db 0
code_input    db 5 dup(?)

; ---------------- Messages ----------------
msg_menu db 0dh,0ah
db '======================================',0dh,0ah
db '         Southeast Shopping Mall      ',0dh,0ah
db '             Tejgaon,Dhaka            ',0dh,0ah
db '======================================',0dh,0ah
db '**************************************',0dh,0ah
db '             WELCOME BACK             ',0dh,0ah
db '**************************************',0dh,0ah
db '1. Stationery',0dh,0ah
db '2. Dairy',0dh,0ah
db '3. Chocolate',0dh,0ah
db '4. Generate Bill',0dh,0ah
db '---------------------------------------',0dh,0ah
db 'Choice : $'

msg_stationary db 0dh,0ah
db '======================================',0dh,0ah
db '       Stationery Section             ',0dh,0ah
db '======================================',0dh,0ah
db '1. Pen         = 2 Tk',0dh,0ah
db '2. Notebook    = 3 Tk',0dh,0ah
db '3. Pencil      = 2 Tk',0dh,0ah
db '4. Highlighter = 3 Tk ',0dh,0ah
db '---------------------------------------',0dh,0ah
db 'Choice: $'

msg_dairy db 0dh,0ah
db '======================================',0dh,0ah
db '            Dairy Section             ',0dh,0ah
db '======================================',0dh,0ah
db '1. Milk   = 5 Tk',0dh,0ah
db '2. Cheese = 6 Tk',0dh,0ah
db '3. Butter = 6 Tk',0dh,0ah
db '---------------------------------------',0dh,0ah
db 'Choice: $'

msg_chocolate db 0dh,0ah
db '======================================',0dh,0ah
db '        Chocolate Section             ',0dh,0ah
db '======================================',0dh,0ah
db '1. Kitkat    = 2 Tk',0dh,0ah
db '2. DairyMilk = 3 Tk',0dh,0ah
db '3. KinderJoy = 6 TK',0dh,0ah
db '4. Snickers  = 5 Tk',0dh,0ah
db '---------------------------------------',0dh,0ah
db 'Choice: $'

msg_quantity db 0dh,0ah
db 'Quantity(1-5): $'

msg_more db 0dh,0ah
db 'More Shopping? 1=Yes 0=No : $'

msg_bill_header db 0dh,0ah
db 'Dear Customer -_- Thanks for shopping',0dh,0ah
db '=====================================',0dh,0ah
db '           Take Love                 ',0dh,0ah
db '             From                    ',0dh,0ah
db '          Abid Hasan                 ',0dh,0ah
db '          SEU CSE 65                 ',0dh,0ah
db '=====================================',0dh,0ah
db '          FINAL BILL             ',0dh,0ah
db '=====================================$'

msg_items db 0dh,0ah
db 'Purchased Items:',0dh,0ah
db '------------------------',0dh,0ah,'$'

msg_no_items db 'No items purchased.',0dh,0ah,'$'
msg_cart_full db 0dh,0ah,'Cart is full (10 items). Generating bill...$'
msg_total db 0dh,0ah,'Total Amount  : $'
msg_discount db 0dh,0ah,'Discount      : $'
msg_final_amount db 0dh,0ah,'Final Amount  : $'

msg_code db 0dh,0ah
db '--------------------------------------',0dh,0ah
db 'Apply Discount Code ',0dh,0ah
db 'Enter Code : $'

msg_game db 0dh,0ah
db '========================================',0dh,0ah
db '          ABID GAMBLING ZONE            ',0dh,0ah
db '========================================',0dh,0ah
db '[1] Play Game',0dh,0ah
db '[0] Exit',0dh,0ah
db 'Enter Choice : $'

msg_guess db 0dh,0ah,'Guess Number(1-9): $'
msg_reward db 0dh,0ah,'Correct! 1 Tk Reduced $'
msg_lose db 0dh,0ah,'Wrong Guess!Extra 2 Tk added with the bill :($'
msg_updated db 0dh,0ah,'Updated Bill: $'
msg_invalid db 0dh,0ah,'Invalid Input$'
msg_press_key db 0dh,0ah,'Press any key to return to the main menu...$'

name_pen db 'Pen$'
name_notebook db 'Notebook$'
name_pencil db 'Pencil$'
name_highlighter db 'Highlighter$'
name_milk db 'Milk$'
name_cheese db 'Cheese$'
name_butter db 'Butter$'
name_kitkat db 'Kitkat$'
name_dairymilk db 'DairyMilk$'
name_kinderjoy db 'KinderJoy$'
name_snickers db 'Snickers$'

msg_qty_inline db '  Qty: $'
msg_newline db 0dh,0ah,'$'
