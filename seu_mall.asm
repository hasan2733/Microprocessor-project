
; You may customize this and other start-up templates; 
; The location of this template is c:\emu8086\inc\0_com_template.txt

org 100h 

;Main Menu   

start:  

mov ah,00h
mov al,03h
int 10h

lea dx,msg_menu
mov ah,09h
int 21h

mov ah,01h
int 21h

cmp al,'1'
je stationary

cmp al,'2'
je dairy

cmp al,'3'
je chocolate

cmp al,'4'
je generate_bill

jmp invalid


;Stationary

stationary:

lea dx,msg_stationary
mov ah,09h
int 21h

mov ah,01h
int 21h

cmp al,'1'
je pen

cmp al,'2'
je notebook

cmp al,'3'
je pencil

cmp al,'4'
je highlighter

jmp invalid


pen:
mov product_price,02  
mov product_name,offset name_pen
jmp quantity_input

notebook:
mov product_price, 10 
mov product_name,offset name_notebook
jmp quantity_input

pencil:
mov product_price, 03 
mov product_name,offset name_pencil
jmp quantity_input

highlighter:
mov product_price, 03 
mov product_name,offset name_highlighter
jmp quantity_input



;Dairy

dairy:
lea dx,msg_dairy
mov ah,09h
int 21h

mov ah,01h
int 21h

cmp al,'1'
je milk

cmp al,'2'
je cheese

cmp al,'3'
je butter

jmp invalid

milk:
mov product_price,10  
mov product_name,offset name_milk
jmp quantity_input  

cheese:
mov product_price,12  
mov product_name,offset name_cheese
jmp quantity_input  

butter:
mov product_price,12 
mov product_name,offset name_butter
jmp quantity_input 


;Chocolate

chocolate:

lea dx,msg_chocolate
mov ah,09h
int 21h

mov ah,01h
int 21h

cmp al,'1'
je kitkat

cmp al,'2'
je dairymilk

cmp al,'3'
je kinderjoy

cmp al,'4'
je snickers

jmp invalid

kitkat:
mov product_price,02 
mov product_name,offset name_kitkat
jmp quantity_input 

dairymilk:
mov product_price,10  
mov product_name,offset name_dairymilk
jmp quantity_input

kinderjoy:
mov product_price,10  
mov product_name,offset name_kinderjoy
jmp quantity_input

snickers:
mov product_price,05 
mov product_name,offset name_snickers
jmp quantity_input 

;quantity input

quantity_input:

lea dx,msg_quantity
mov ah,09h
int 21h

mov ah,01h
int 21h

sub al,30h

cmp al,1
jl invalid

cmp al,5
jg invalid

mov quantity,al  
mov item_quantity,al  

; store product name

mov si,0
mov al,item_count
mov ah,0
mov si,ax

mov bx,si
shl bx,1

mov ax,product_name
mov products[bx],ax

; store quantity

mov al,item_quantity
mov quantities[si],al

inc item_count

;subtotal calculation

mov al,product_price
mov ah,0h

mov bl,quantity

mul bl

mov subtotal,al
add total,al

;more shopping

lea dx,msg_more
mov ah,09h
int 21h

mov ah,01h
int 21h

cmp al,'1'
je start

cmp al,'0'
je generate_bill

jmp invalid

;bill generation
 
generate_bill:

lea dx,msg_bill_header
mov ah,09h
int 21h

;product

lea dx,msg_items
mov ah,09h
int 21h

mov cl,item_count
mov ch,0

mov si,0

print_loop:

cmp si,cx
je done_print

mov bx,si
shl bx,1

mov dx,[products+bx]

mov ah,09h
int 21h

lea dx,msg_qty_inline
mov ah,09h
int 21h

mov dl,quantities[si]
add dl,30h

mov ah,02h
int 21h

lea dx,msg_newline
mov ah,09h
int 21h

inc si
jmp print_loop

done_print:

;total bill print 

lea dx,msg_total
mov ah,09h
int 21h

mov al,total
mov ah,0h

mov bl,10
div bl

mov bh,ah

mov ah,02h
mov dl,al
add dl,30h
int 21h

mov ah,02h
mov dl,bh
add dl,30h
int 21h  


;discount

cmp total,50
jl no_discount

lea dx,msg_code
mov ah,09h
int 21h

;S
mov ah,01h
int 21h
cmp al,'S'
jne no_discount

;E
mov ah,01h
int 21h
cmp al,'E'
jne no_discount

;U
mov ah,01h
int 21h
cmp al,'U'
jne no_discount

;1
mov ah,01h
int 21h
cmp al,'1'
jne no_discount

;0
mov ah,01h
int 21h
cmp al,'0'
jne no_discount

;add discount

mov al,total
mov ah,0h

mov bl, 10
div bl
mov discount,al

jmp final_amount

no_discount:
mov discount,0h

;final bill

final_amount:
mov al,total
sub al,discount

mov final_bill,al

lea dx,msg_discount
mov ah,09h
int 21h

mov al,discount
mov ah,0h

mov bl,10
div bl

mov bh,ah

mov ah,02h
mov dl,al
add dl,30h
int 21h  

mov ah,02h
mov dl,bh
add dl,30h
int 21h 

lea dx,msg_final_amount
mov ah,09h
int 21h

mov al,final_bill
mov ah,0h

mov bl,10
div bl

mov bh,ah

mov ah,02h
mov dl,al
add dl,30h
int 21h

mov ah,02h
mov dl,bh
add dl,30h
int 21h 

;Game Section

lea dx,msg_game
mov ah,09h
int 21h  

mov ah,01h
int 21h

cmp al,'1'
je play_game

jmp exit

;game

play_game:

lea dx,msg_guess
mov ah,09h
int 21h

mov ah,01h
int 21h

mov bl,al

mov ah,2ch
int 21h

mov al,dl
mov ah,0h
mov cl,10
div cl

add ah,30h

cmp bl,ah
je reward

jmp lose

reward: 

lea dx,msg_reward
mov ah,09h
int 21h

mov al,final_bill
sub al,game_reward

mov final_bill,al

jmp updated_bill

lose:

lea dx,msg_lose
mov ah,09h
int 21h

mov al, final_bill
add al,02h

mov final_bill,al

jmp updated_bill


updated_bill:

lea dx,msg_updated
mov ah,09h
int 21h

mov al,final_bill
mov ah,0h

mov bl,10
div bl

mov bh,ah

mov ah,02h
mov dl,al
add dl,30h
int 21h

mov ah,02h
mov dl,bh
add dl,30h
int 21h 

jmp exit

;Invaild

invalid:
lea dx,msg_invalid
mov ah,09h
int 21h  

jmp start


;Exit Programm
exit:

mov ah,4ch
int 21h
      
      
      
;======Variables========

total db 0h
discount db 0h
final_bill db 0h
product_price db 0h
quantity db 0h
subtotal db 0h
game_reward db 01h   
selected_product db ?
item_quantity db ?  
product_name dw ?  
products dw 10 dup(?)
quantities db 10 dup(?)

item_count db 0

;=========Massages========

msg_menu db 0dh,0ah
db '======================================',0dh,0ah
db '         Southeast Shopping Mall      ',0dh,0ah
db '             Tejgaon,Dhaka            ',0dh,0ah
db '======================================',0dh,0ah
db '                                      ',0dh,0ah
db '**************************************',0dh,0ah
db '             WELCOME BACK             ',0dh,0ah  
db '**************************************',0dh,0ah
db '1. Stationary',0dh,0ah
db '2. Dairy',0dh,0ah
db '3. Chocolate',0dh,0ah
db '4. Generate Bill',0dh,0ah  
db '---------------------------------------',0dh,0ah
db 'Choice : $'


msg_stationary db 0dh,0ah  
db '======================================',0dh,0ah
db '       Stationary Section             ',0dh,0ah
db '======================================',0dh,0ah
db '1. Pen         = 2 Tk',0dh,0ah
db '2. Notebook    = 10 Tk',0dh,0ah  
db '3. Pencil      = 3 Tk',0dh,0ah
db '4. Highlighter = 3 Tk ',0dh,0ah
db '---------------------------------------',0dh,0ah  
db 'Choice: $'

msg_dairy db 0dh,0ah  
db '======================================',0dh,0ah
db '            Dairy Section             ',0dh,0ah
db '======================================',0dh,0ah
db '1. Milk   = 10 Tk',0dh,0ah   
db '2. Cheese = 12 Tk',0dh,0ah
db '3. Butter = 12 Tk',0dh,0ah  
db '---------------------------------------',0dh,0ah
db 'Choice: $'

msg_chocolate db 0dh,0ah 
db '======================================',0dh,0ah
db '        Chocolate Section             ',0dh,0ah
db '======================================',0dh,0ah
db '1. Kitkat    = 02 Tk',0dh,0ah
db '2. DairyMilk = 10 Tk',0dh,0ah
db '3. KinderJoy = 10 TK',0dh,0ah
db '4. Snickers  = 05 Tk',0dh,0ah  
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

msg_total db 0dh,0ah
db 'Total Amount  : $'

msg_discount db 0dh,0ah
db 'Discount      : $'

msg_final_amount db 0dh,0ah
db 'Final Amount  : $'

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

msg_guess db 0dh,0ah  
db '                       ',0dh,0ah
db 'Guess Number(1-9): $'

msg_reward db 0dh,0ah 
db '                       ',0dh,0ah
db 'Correct! 1 Tk Reduced $'


msg_lose db 0dh,0ah 
db '                       ',0dh,0ah
db 'Wrong Guess!Extra 2 Tk added with the bill :($'

msg_updated db 0dh,0ah 
db '                       ',0dh,0ah
db 'Updated Bill: $'

msg_invalid db 0dh,0ah 
db '                       ',0dh,0ah
db 'Invalid Input$'   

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
msg_items db 0dh,0ah
db 'Purchased Items:',0dh,0ah
db '------------------------',0dh,0ah,'$'

msg_qty_inline db '  Qty: $'

msg_newline db 0dh,0ah,'$'
