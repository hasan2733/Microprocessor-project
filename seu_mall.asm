
; You may customize this and other start-up templates; 
; The location of this template is c:\emu8086\inc\0_com_template.txt

org 100h 

;Main Menu   

start:  

mov ah,00h
mov al,03h    ; this block use for clear screen
int 10h      

lea dx,msg_menu
mov ah,09h       ;this block use for show main menu
int 21h

mov ah,01h
int 21h       ; take input as character then compare it and navigate appropriate department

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
mov ah,09h                ;this block use for show the items in the sationary section
int 21h

mov ah,01h       ; take input as character then compare it and select the product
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
mov product_name,offset name_pen     ;product price , product name , and navigate to take quantity
jmp quantity_input

notebook:
mov product_price, 03 
mov product_name,offset name_notebook   ;product price , product name , and navigate to take quantity
jmp quantity_input

pencil:
mov product_price, 02 
mov product_name,offset name_pencil      ;product price , product name , and navigate to take quantity
jmp quantity_input

highlighter:
mov product_price, 03 
mov product_name,offset name_highlighter    ;product price , product name , and navigate to take quantity
jmp quantity_input



;Dairy

dairy:
lea dx,msg_dairy  ;this block use for show the items in the dairy section
mov ah,09h
int 21h

mov ah,01h     ; take input as character then compare it and select the product
int 21h

cmp al,'1'
je milk

cmp al,'2'
je cheese

cmp al,'3'
je butter

jmp invalid

milk:
mov product_price,05  
mov product_name,offset name_milk    ;product price , product name , and navigate to take quantity
jmp quantity_input  

cheese:
mov product_price,06  
mov product_name,offset name_cheese      ;product price , product name , and navigate to take quantity
jmp quantity_input  

butter:
mov product_price,06 
mov product_name,offset name_butter        ;product price , product name , and navigate to take quantity
jmp quantity_input 


;Chocolate

chocolate:

lea dx,msg_chocolate          ;this block use for show the items in the chocolate section
mov ah,09h
int 21h

mov ah,01h             ; take input as character then compare it and select the product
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
mov product_name,offset name_kitkat       ;product price , product name , and navigate to take quantity
jmp quantity_input 

dairymilk:
mov product_price,03  
mov product_name,offset name_dairymilk          ;product price , product name , and navigate to take quantity
jmp quantity_input

kinderjoy:
mov product_price,06  
mov product_name,offset name_kinderjoy            ;product price , product name , and navigate to take quantity
jmp quantity_input

snickers:
mov product_price,05 
mov product_name,offset name_snickers        ;product price , product name , and navigate to take quantity
jmp quantity_input 

;quantity input

quantity_input:

lea dx,msg_quantity
mov ah,09h                ; show msg ,asked quantity
int 21h

mov ah,01h             ;take input as character
int 21h

sub al,30h         ; convert character to number

cmp al,1
jl invalid
                    ; condition it forced the user giving the quantity between 1 to 5
cmp al,5
jg invalid

mov item_quantity,al         ;move  the value of quantity to corresponding varriable

; store product name

mov si,0
mov al,item_count           ;convert the item count in the to index to store the product and quantity
mov ah,0
mov si,ax

mov bx,si
shl bx,1   ; left shift (bx) cause product is array in word so it take 2 byte

mov ax,product_name
mov products[bx],ax ; move the product name in the products array index 

; store quantity

mov al,item_quantity
mov quantities[si],al   ; store quantity corresponding of that product

inc item_count   ; increase item count

;total calculation

mov al,product_price
mov ah,0h

mov bl,item_quantity

mul bl           ; subtotal price 

add total,al     ; add with the total variable  

;more shopping

lea dx,msg_more
mov ah,09h        ; msg display , is the user want to buy more ?
int 21h

mov ah,01h    ; taking input if 1 then buy more product otherwise generate bill
int 21h

cmp al,'1'
je start

cmp al,'0'
je generate_bill

jmp invalid

;bill generation
 
generate_bill:

lea dx,msg_bill_header    ; generate msg for bill
mov ah,09h
int 21h

;product

lea dx,msg_items
mov ah,09h          ; print a text like showing the product below
int 21h

mov cl,item_count
mov ch,0

mov si,0

print_loop:

cmp si,cx
je done_print

mov bx,si
shl bx,1

mov dx,[products+bx] ; print product name from the array

mov ah,09h
int 21h

lea dx,msg_qty_inline
mov ah,09h
int 21h

mov dl,quantities[si]    ; print corresponding products from the array
add dl,30h

mov ah,02h
int 21h

lea dx,msg_newline
mov ah,09h
int 21h

inc si              ; increase si
jmp print_loop

done_print:

;total bill print 

lea dx,msg_total    ; show total bill label
mov ah,09h
int 21h

mov al,total
mov ah,0h

mov bl,10         ; mechanism for showing number upto 2 digit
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

cmp total,50            ;if they buy upto 50 then they asked for the coupon code
jl no_discount

lea dx,msg_code                     ; discount code : SEU10 , 10% flat discount from desh neta 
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

lea dx,msg_discount        ; printing updated final bill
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
mov ah,09h                   ; Optinal Game
int 21h  

mov ah,01h
int 21h

cmp al,'1'
je play_game

jmp exit

;game

play_game:

lea dx,msg_guess         ; asked the user guessed number 1 to 9
mov ah,09h
int 21h

mov ah,01h
int 21h

mov bl,al

mov ah,2ch
int 21h      ; return current time of the system (ch - hours 0 to 23) ,(cl - min 0 to 59), (dh second 0 to 59) ,(dl hundreds of sec 0 to 99)

mov al,dl
mov ah,0h
mov cl,10   ; taking the hundrends of the second divide by 10 generate random number
div cl

add ah,30h

cmp bl,ah     ; compare user input and genrated random number if equal then user will receive 1 tk discount otherwise 2 tk penalty
je reward

jmp lose

reward: 

lea dx,msg_reward
mov ah,09h
int 21h

mov al,final_bill
sub al,game_reward

mov final_bill,al

jmp updated_bill     ; navigate to updated bill  after reward

lose:

lea dx,msg_lose
mov ah,09h
int 21h

mov al, final_bill
add al,02h

mov final_bill,al

jmp updated_bill    ; navigate to updated bill  after reward ;


updated_bill:

lea dx,msg_updated
mov ah,09h
int 21h

mov al,final_bill     ; updated bill also capaable of showing up to 2 digit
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
lea dx,msg_invalid   ;if invalid any where
mov ah,09h
int 21h  

jmp start


;Exit Programm
exit:

mov ah,4ch
int 21h           ; exit the program
      
      
      
;======Variables========

total db 0h
discount db 0h
final_bill db 0h
product_price db 0h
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
