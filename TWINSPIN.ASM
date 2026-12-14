
;    ***************************
;    * twinspin.asm            *
;    * 1-player survival pong  *
;    ***************************


.model small

.data
;Variables
    x    db 21
    y    db 8
    vx db 1
    vy db 1
    time dw 8
    lives db 3
    rackup db 10
    rackdwn db 16
    score dw 0
    high_score dw 0
    bhigh db 0
    scoretext db "Score: $"
    hightext db "High score: $"
    newhightext db "New high score: $"
    overtxt db "G A M E  O V E R$"
    again db "Press R to play again or Esc to exit$"
;Game logo
	logo1 db " ______       _        ____     _    $"
	logo2 db "/_  __/    __(_)__    / __/__  (_)__ $"
	logo3 db " / / | |/|/ / / _ \  _\ \/ _ \/ / _ \$"
	logo4 db "/_/  |__,__/_/_//_/ /___/ .__/_/_//_/$"
	logo5 db "                       /_/           $"
	play db "Press any key to start$"
;difficulties
	diftxt db "Choose the difficulty$"
	eas db "Easy$"
	med db "Medium$"
	hrd db "Hard$"
	imp db "Impossible$"
	dif db 1
	dtime dw 3
	go db "GO!$"

.stack 100h

.code

start:
    mov ax,@data
    mov ds,ax
    ;Commands
    
    call hide_cursor
    
homescreen:
	call greenclear 
 
	call plogo
	call delay 
	
	mov al, 0
	call inp_key
	cmp al, 0
	jg difficulty
	
up_logo_border:
    cmp y, 0
    jg dn_logo_border
    mov y, 0
    neg vy
    jmp homescreen

dn_logo_border:
	mov al, y
	add al, 5
    cmp al, 24
    jl lt_logo_border
    mov y, 18
    neg vy
    jmp homescreen	

lt_logo_border:
	cmp x, 0
	jg rt_logo_border
	mov x, 0
	neg vx
	jmp homescreen
	
rt_logo_border:
	mov al, x
	add al, 37
	cmp al, 79
	jl homescreen
	mov x, 42
	neg vx
	jmp homescreen
	
difficulty:		;difficulty choice
	mov time, 3
	call whiteclear
	call fieldlayout 
	call horislayout
	
	mov ah, 2
	mov bx, 0
	mov dh, 7
	mov dl, 17
	int 10h
	
	mov ah, 9
	mov dx, offset eas
	int 21h
	
	mov ah, 2
	mov dh, 7
	mov dl, 57
	int 10h
	
	mov ah, 9
	mov dx, offset med
	int 21h
	
	mov ah, 2
	mov dh, 1
	mov dl, 29
	int 10h
	
	mov ah, 9
	mov dx, offset diftxt
	int 21h
	
	mov ah, 2
	mov dh, 19
	mov dl, 17
	int 10h
	
	mov ah, 9
	mov dx, offset hrd
	int 21h
	
	mov ah, 2
	mov dh, 19
	mov dl, 55
	int 10h
	
	mov ah, 9
	mov dx, offset imp
	int 21h
	
	call delay
	call difsel
	call delay
	
	
	call inp_key
	cmp al, 13
	je newgame
	cmp al, 'a'
	jne dc1
	cmp dif, 1
	je difficulty
	sub dif, 1
	jmp difficulty
dc1:
	cmp al, 'd'
	jne dc2
	cmp dif, 4
	je n15 
	add dif, 1
n15:
	jmp difficulty
dc2:
	cmp al, 'w'
	jne dc3
	cmp dif, 2
	jle n16
	sub dif, 2
n16:
	jmp difficulty
dc3:
	cmp al, 's'
	jne n17
	cmp dif, 3
	jge n17
	add dif, 2
n17:
	jmp difficulty

newgame:
;countdown
    call redclear
    mov time, 18
    mov ah, 2
    mov bx, 0
    mov dh, 12
    mov dl, 36
    int 10h
    
    mov ah, 2
    mov dx, '3'
    int 21h
    
    call delay
    call yellowclear
    call space
    
    mov ah, 2
    mov dx, '2'
    int 21h
    
    call delay
    call greenclear
    call space
    
    mov ah, 2
    mov dx, '1'
    int 21h
    
    call delay
    call redclear
    
    mov ah, 2
    mov bx, 0
    mov dh, 12
    mov dl, 37
    int 10h
    
    mov ah, 9
    mov dx, offset go
    int 21h
    
    call delay
    
;resetting values
    mov score, 0
    mov lives, 3
    mov bhigh, 0
    mov vx, 2
    mov vy, 1
    call whiteclear       
    call center
    
next:
	mov bx, dtime
    mov time, bx
    call point
    call out_ball
    call outlives
    call rack1
    call rack2
    call outscore
    call fieldlayout
    call delay
    call move_ball
    call whiteclear
    call inp_key	;checks keyboard without stop, key << al
    cmp al,27
    jne n1
    jmp fin
n1:
    cmp al,'w'
    jne n2
    jmp lbl_up
n2:
    cmp al, 's'
    jne n3
    jmp lbl_down
n3:

lt_border:
    cmp x, 2
    jne lt_rack
    sub lives, 1
    cmp lives, 0
    jne l1
    jmp gameover
l1: 
    call center
    jmp next
    
lt_rack:
    cmp x, 4
    jne rt_border
    mov al, rackup
    cmp y, al
    jl next
    mov al, rackdwn
    cmp y, al
    jg next
    add score, 1
    mov al, vx
    neg al	; |<
    mov vx, al
    jmp next

rt_border:
    cmp x, 78
    jne rt_rack
    sub lives, 1
    cmp lives, 0
    jne l2
    jmp gameover
l2: 
    call center
    jmp next
    
rt_rack:
    cmp x, 74
    jne up_border
    mov al, rackup
    cmp y, al
    jge n5
    jmp next
n5:
    mov al, rackdwn
    cmp y, al
    jle n6
    jmp next
n6:
    add score, 1
    mov al, vx
    neg al	; >|
    mov vx, al
    jmp next
    
up_border:
    cmp y, 2	;upper border
    jg dn_border	;			    ---
    mov y, 2
    mov dl, vy	;upper border reflection - /\
    neg dl
    mov vy, dl
    jmp next

dn_border:
    cmp y, 24
    jge n7
    jmp next
n7:
    mov y, 24
    mov dl, vy
    neg dl	; \/
    mov vy, dl	;----
    jmp next	
    
lbl_up:
	cmp rackup, 2
	jne n8
	jmp lt_border
n8:
	sub rackup, 1
	sub rackdwn, 1
	jmp lt_border
lbl_down:
	cmp rackdwn, 25
	jne n9
	jmp lt_border
n9:
	add rackup, 1
	add rackdwn, 1
	jmp lt_border
	
gameover:
	call redclear
	call outlives
	call outscore
	mov ah, 2
	mov bx, 0
	mov dh, 12
	mov dl, 32
	int 10h
	mov time, 4
	
;game over sequence	
	mov dx, 'G'
	call overprint
			
	mov dx, 'A'
	call overprint
	
	mov dx, 'M'
	call overprint
		
	mov dx, 'E'
	call overprint
	call space
		
	mov dx, 'O'
	call overprint
		
	mov dx, 'V'
	call overprint
	
	mov dx, 'E'
	call overprint
	
	mov dx, 'R'
	call overprint
		
	mov time, 8
	
overloop:
	call redclear
	
	call outscore
	call outlives
	call outagain
	
	call delay
	
	call outover
	
	call delay
	
	call inp_key
	cmp al, 27
	je fin
	cmp al, 'r'
	jne overloop
	jmp newgame
	
fin:
    mov ah,4ch
    int 21h

inp_key	proc
    mov ah, 6	;check without stop
    mov dl, 0ffh
    int 21h
    ret
inp_key	endp

;printing game logo + "press any key..."
plogo	proc
	mov ah, 2
	mov bx, 0
	mov dh, y
	mov dl, x
	push dx
	int 10h
	
	mov ah, 9
	mov dx, offset logo1
	int 21h
	
	mov ah, 2
	pop dx
	add dh, 1
	push dx
	int 10h
	
	mov ah, 9
	mov dx, offset logo2
	int 21h
	
	mov ah, 2
	pop dx
	add dh, 1
	push dx
	int 10h
	
	mov ah, 9
	mov dx, offset logo3
	int 21h
	
	mov ah, 2
	pop dx
	add dh, 1
	push dx
	int 10h
	
	mov ah, 9
	mov dx, offset logo4
	int 21h
	
	mov ah, 2
	pop dx
	add dh, 1
	push dx
	int 10h
	
	mov ah, 9
	mov dx, offset logo5
	int 21h
	
	mov ah, 2
	pop dx
	add dh, 1
	add dl, 7
	int 10h
	
	mov ah, 9
	mov dx, offset play
	int 21h
	
	mov dh, vx
	add x, dh
	
	mov dh, vy
	add y, dh
	
	ret
plogo	endp
;difficulty selection
difsel	proc
	cmp dif, 4
	jne dds1
	jmp difimp
	dds1:
	cmp dif, 3
	je difhrd
	cmp dif, 2
	je difmed
	
	mov dtime, 3
	mov time, 3
	mov rackup, 9
	mov rackdwn, 16
	
	mov dh, 7
	mov dl, 15
	call difpnt1
	mov dh, 7
	mov dl, 22
	call difpnt2
	jmp dif_f
	
difmed:
	mov dtime, 2
	mov time, 2
	mov rackup, 10
	mov rackdwn, 16
	
	mov dh, 7
	mov dl, 55
	call difpnt1
	mov dh, 7
	mov dl, 64
	call difpnt2
	jmp dif_f

difhrd:
	mov dtime, 1
	mov time, 1
	mov rackup, 10
	mov rackdwn, 16
	
	mov dh, 19
	mov dl, 15
	call difpnt1
	mov dh, 19
	mov dl, 22
	call difpnt2
	jmp dif_f
	
difimp:
	mov dtime, 1
	mov time, 1
	mov rackup, 11
	mov rackdwn, 15
	
	mov dh, 19
	mov dl, 53
	call difpnti
	mov dh, 19
	mov dl, 66
	call difpnti

dif_f:
	ret
difsel	endp

difpnt1	proc
	mov ah, 2
	mov bx, 0
	int 10h
	
	mov ah, 2
	mov dx, '>'
	int 21h
	
	ret
difpnt1	endp

difpnt2	proc
	mov ah, 2
	mov bx, 0
	int 10h
	
	mov ah, 2
	mov dx, '<'
	int 21h
	
	ret
difpnt2	endp

difpnti	proc
	mov ah, 2
	mov bx, 0
	int 10h
	
	mov ah, 2
	mov dx, '!'
	int 21h
	
	ret
difpnti	endp

point	proc
    mov ah,2
    mov bx, 0
    mov dh, y	;line     	start point
    mov dl, x	;column
    int 10h

    ret
point	endp
 

whiteclear	proc
    mov ah,6	;rectangle shift up
    mov al,25	;lines number for shift
    mov ch,0	;borders:
    mov cl,0
    mov dh,24
    mov dl,79
    mov bh,0001111b	;new attributes
    int 10h

    ret
whiteclear	endp

redclear	proc
    mov ah,6	;rectangle shift up
    mov al,25	;lines number for shift
    mov ch,0	;borders:
    mov cl,0
    mov dh,24
    mov dl,79
    mov bh,0000100b	;new attributes
    int 10h

    ret
redclear	endp

yellowclear	proc
    mov ah,6	;rectangle shift up
    mov al,25	;lines number for shift
    mov ch,0	;borders:
    mov cl,0
    mov dh,24
    mov dl,79
    mov bh,0001110b	;new attributes
    int 10h

    ret
yellowclear	endp

greenclear	proc
    mov ah,6	;rectangle shift up
    mov al,25	;lines number for shift
    mov ch,0	;borders:
    mov cl,0
    mov dh,24
    mov dl,79
    mov bh,0000010b	;new attributes
    int 10h

    ret
greenclear	endp

hide_cursor	proc
    mov ah,1	;set cursor shape
    mov ch,1	;hides it if ch>cl
    mov cl,0
    int 10h	
    ret
hide_cursor	endp

move_ball 	proc
    
    mov dh, y
    add dh, vy	;new point - y += vy
    mov y, dh
    
    mov dl, x
    add dl, vx	;	         x += vx
    mov x, dl
    
    

    ret
move_ball	endp

    
out_ball proc
    mov ah, 2
    mov dx, 'þ'
    int 21h
    ret
out_ball endp
    
delay	proc
    mov ah,0
    int 1ah	;dx<-ticks
    mov bx,dx	;save old tick
    add bx,time	;apply delay
repeat:
    int 1ah
    cmp dx,bx
    jl repeat
    
    ret
delay	endp

fieldlayout proc
	mov ah, 2
	mov bx, 0
	mov dh, 2
	mov dl, 39
	push dx
	int 10h
fl:
	mov dx, '|'
	int 21h
	pop dx
	add dh, 1
	int 10h
	cmp dh, 25
	je flf 
	push dx
	jmp fl
flf: 
	ret
fieldlayout endp

horislayout proc
	mov ah, 2
	mov bx, 0
	mov dh, 13
	mov dl, 0
	push dx
	int 10h
	
	hl:
		mov dx, 'Ä'
		int 21h
		pop dx
		add dl, 1
		int 10h
		cmp dl, 79
		je hlf  
		push dx
	jmp hl
hlf: 
	ret
horislayout endp

outlives     proc
    mov ah,2
    mov bx, 0
    mov dh, 1
    mov dl, 38
    int 10h
    mov cx, 3
    mov bl, lives
    
liv:
    cmp bl, 0
    jne liv1
    mov ah, 2
    mov dx, '*'
    int 21h
    jmp livf
    
liv1:
    mov ah, 2 
    mov dx, ''
    int 21h
    sub bl, 1
    
livf:
    
loop liv

    ret
outlives endp

out_rack proc
    mov ah, 2
    mov dx, 'Û'
    int 21h
    ret
out_rack endp

rack1 proc
    mov bl, rackup
    mov cl, rackdwn
    sub cl, bl
    mov ch, 0
    mov ah, 2
    mov bx, 0
    mov dh, rackup
    mov dl, 4
    push dx
    int 10h
r1:
    call out_rack
    mov ah, 2
    mov bx, 0
    pop dx
    add dh, 1
    push dx
    int 10h
loop r1
    pop dx
    ret
rack1 endp

rack2 proc
    mov bl, rackup
    mov cl, rackdwn
    sub cl, bl
    mov ch, 0
    mov ah, 2
    mov bx, 0
    mov dh, rackup
    mov dl, 75
    push dx
    int 10h
r2:
    call out_rack
    mov ah, 2
    mov bx, 0
    pop dx
    add dh, 1
    push dx
    int 10h
loop r2
    pop dx
    ret
rack2 endp

center proc
    mov x, 40
    mov y, 13
    ret
center endp

countscore proc
	mov bl, 0
	cmp cx, 10
    	jl ones2
tens:
    	cmp cx, 10; if score is between 10 and 99, count 10s and output
    	jl ones1
    	sub cx, 10
    	add bl, 1
    	jmp tens

ones1:
    	mov ah, 2
    	add bl, 48
    	mov dl, bl
    	int 21h
ones2:
 	mov ah, 2
    	mov dx, cx
	add dx, 48
        	int 21h
	
	ret
countscore endp

outscore proc
	mov ax, score
	mov bx, high_score
	cmp ax, bx
	jg nhs;		new high score
	cmp bhigh, 1;	continue writing new high score until game ends
	je nhs
	
	mov ah, 2
    	mov bx, 0
    	mov dh, 0
    	mov dl, 29
    	int 10h
    	
    	mov ah, 9
    	mov dx, offset scoretext
    	int 21h
    	
    	mov cx, score
    	call countscore
    	
    	call space
    	
    	mov ah, 9
    	mov dx, offset hightext
    	int 21h
    	
    	mov cx, high_score
    	call countscore
	jmp sfin
nhs:
	mov high_score, ax
	mov bhigh, 1
	
    	mov ah, 2
    	mov bx, 0
    	mov dh, 0
    	mov dl, 31
    	int 10h
    	
    	mov ah, 9
    	mov dx, offset newhightext
    	int 21h
    	
    	mov cx, score
    	call countscore
sfin:

    	ret
outscore endp

space proc
	mov ah, 2
	mov dx, 32
	int 21h
	ret
space endp

overprint proc
	mov ah, 2
	int 21h
	call space
	call delay
	ret
overprint endp

outover proc
	mov ah, 2
	mov bx, 0
	mov dh, 12
	mov dl, 31
	int 10h
	
	mov ah, 9
	mov dx, offset overtxt
	int 21h
	ret
outover endp

outagain proc
	mov ah, 2
	mov bx, 0
	mov dh, 14
	mov dl, 22
	int 10h
	
	mov ah, 9
	mov dx, offset again
	int 21h
	ret
outagain endp

end start