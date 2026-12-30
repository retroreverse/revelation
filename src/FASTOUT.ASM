;------------------------------------------------------------------------------
;------------------FASTOUT.ASM----By-The-Master--------------------------------
;-------------------------1/18/92----------------------------------------------
code segment word public
assume cs:code, ds:data

public altkeydown,restorescreen,savescren
public getxy,setxy,putc,scroll,reverse,conceal

data    segment
        extrn  Directvideo:byte
        extrn  Windmin:word
        extrn  Windmax:word
        extrn  Textattr:byte
        extrn  Checksnow:byte
        extrn  video_buff : word
        extrn  snow_check  :byte;
data    ends

;------------------------------------------------------------------------------
;procedure getxy(var x,y:integer);
;------------------------------------------------------------------------------
getxy proc far
                push bp
                mov  bp,sp
                mov  ax,0300h
                xor  bx,bx
                int  10h
                mov  ax,0000h
                mov  al,dl
                les  di,[BP+10]
                stosw
                mov  al,dh
                les  di,[BP+6]
                stosw
                pop  bp
                ret
getxy           endp

;-----------------------------------------------------------------------------
;procedure setxy(x,y:integer);
;-----------------------------------------------------------------------------
setxy proc far
                push      bp
                mov       bp,sp
                mov       bx,[BP+8]
                mov       ax,[BP+6]
                mov       cx,WindMin
                mov       dx,WindMax
                mov       bh,al
                cmp       bl,cl
                jae       C0
                mov       bl,cl
                jmp       C1
             C0:cmp       bl,dl
                jbe       C1
                mov       bl,dl
             C1:cmp       bh,ch
                jae       C2
                mov       bh,ch
                jmp       C3
             C2:cmp       bh,dh
                jbe       C3
                mov       bh,dh
             C3:mov       dx,bx
                xor       bx,bx
                mov       ax,0200h
                int       10h
                pop       bp
                ret
setxy           endP

;----------------------------------------------------------------------------
;procedure putc(c:char);
;----------------------------------------------------------------------------
putc proc far
                push  bp
                mov   bp,sp
                mov   al,DirectVideo
                cmp   al,1
                jne   BIOS
                mov   ax,0040h
                mov   es,ax
                mov   bx,word ptr[es: 0050h]
                mov   ax,word ptr[es: 004Ah]
                xor   cx,cx
                mov   cl,bh
                mul   cx
                xor   bh,bh
                add   ax,bx
                shl   ax,1
                mov   di,ax
                mov   al,byte ptr[es: 0049h]
                cmp   al,7
                jne   COLO
                mov   ax,0B000h
                jmp   MONO
        COLO:   mov   ax,0B800h
        MONO:   mov   es,ax
                mov   al,[BP+6]
                mov   ah,TextAttr
                mov   bl,CheckSnow
                cmp   bl,1
                jmp    SLOW
                stosw
                jmp   EXIT
        SLOW:   mov   bx,ax
                mov   dx,03DAh
        HORZ:   in    al,dx
                rcr   al,1
                jc    HORZ
                cli
        VERT:   in    al,dx
                and   al,9
                jnz   VERT
                mov   ax,bx
                stosw
                sti
                jmp   EXIT
        BIOS:   mov   ah,09h
                mov   al,[BP+6]
                mov   bh,0
                mov   bl,TextAttr
                mov   cx,0001h
                int   10h
        EXIT:   pop   bp
                ret
putc            endp

;-----------------------------------------------------------------------------
;procedure scroll
;-----------------------------------------------------------------------------
scroll proc far
                mov       al,DirectVideo
                mov       cx,WindMin
                mov       dx,WindMax
                cmp       al,1
                je        DIRECT
                jmp       BIOSX
       DIRECT:  push      ds
                xor       ax,ax
                mov       es,ax
                mov       bx,[es: 044Ah]
                mov       al,dh
                sub       al,ch
                push      ax
                mov       al,dl
                sub       al,cl
                inc       al
                push      ax
                mov       al,ch
                mul       bx
                xor       ch,ch
                add       ax,cx
                shl       ax,1
                mov       di,ax
                shl       bx,1
                add       ax,bx
                mov       si,ax
                mov       cx,0B000h
                mov       al,[es: 0449h]
                cmp       al,7
                je        MONOX
                add       cx,0800h
       MONOX:   mov       es,cx
                cld
                pop       cx
                pop       dx
                shr       bx,1
                sub       bx,cx
                shl       bx,1
                mov       al,CheckSnow
                mov       ax,es
                mov       ds,ax
                cmp       al,1
                jne       FASTX
       SLOW0:   push      dx
                push      cx
       SLOW1:   mov       dx,03DAh
       HORZX:   in        al,dx
                rcr       al,1
                jc        HORZX
                cli
       VERTX:   in        al,dx
                and       al,9
                jnz       VERTX
                movsw
                sti
                loop      SLOW1
                pop       cx
                pop       dx
                add       si,bx
                add       di,bx
                dec       dx
                jz        FILL
                jmp       short SLOW0
       FASTX:   push      cx
                rep movsw
                pop       cx
                add       di,bx
                add       si,bx
                dec       dx
                jnz       FASTX
       FILL:    pop       ds
                mov       ah,TextAttr
                mov       al,' '
                mov       bl,CheckSnow
                cmp       bl,1
                jne       FAST1
                mov       bx,ax
                mov       dx,03DAh
       HORZ1:   in        al,dx
                rcr       al,1
                jc        HORZ1
                cli
       VERT1:   in        al,dx
                and       al,9
                jnz       VERT1
                stosw
                sti
                loop      HORZ1
                jmp       DONE
       FAST1:   rep stosw
                jmp       DONE
       BIOSX:   mov       ax,0601h
                mov       bh,TextAttr
                int       10h
       DONE:    ret
scroll          endp

;-----------------------------------------------------------------------------
;procedure reverse;
;-----------------------------------------------------------------------------
reverse proc far
                mov       al,TextAttr
                mov       bl,al
                and       bl,7
                mov       cx,4
                shl       bl,cl
                mov       bh,al
                mov       cx,4
                shr       bh,cl
                and       bh,7
                and       al,136
                or        bl,bh
                or        al,bl
                mov       TextAttr,al
                ret
reverse         endp

;-----------------------------------------------------------------------------
;procedure conceal
;-----------------------------------------------------------------------------
conceal proc far
                mov al,TextAttr
                and al,112
                mov bl,al
                mov cx,4
                shr bl,cl
                or  al,bl
                mov TextAttr,al
                ret
conceal         endp

;-------------------------------------------------------------------------------
;procedure restorescreen(box :pointer; x,y,xx,y :byte;);
;-------------------------------------------------------------------------------
;
restorescreen proc far
                push bp                         ;save bp
                mov  bp,sp                      ;set stack frame
                mov  bl,snow_check              ;grab snow_check
                push ds                         ;save ds
                cld                             ;set direction flag
                mov  ax,video_buff              ;fetch video address
                mov  es,ax                      ;es points to screen
                lds  si,dword ptr[bp+14]        ;ds:si pts to byte array
                mov  [bp+14],bl                 ;save snow_check on stack
                sub  ax,ax                      ;
                mov  al,[bp+10]                 ;y in ax
                dec  ax                         ;count y from 0
                mov  dl,160                     ;160 bytes per y
                mul  dl                         ;ax times 160
                sub  dx,dx                      ;
                mov  dl,[bp+12]                 ;x in dx
                dec  dx                         ;count cols from 0
                shl  dx,1                       ;double for attributes
                add  ax,dx                      ;offset of topleft corner
                mov  bx,ax                      ;move scrn ptr to bx
                mov  dh,[bp+8]                  ;xx in bx
                mov  dl,[bp+6]                  ;y in dx
                sub  cx,cx                      ;clear cx
restorescrl1:   mov  di,bx                      ;set es:di scrn ptr
                mov  cl,dh                      ;xx counter
                push dx                         ;save xx,y ctrs
restorescrl2:   cmp  byte ptr[bp+14],0          ;protect against snow?
                je   restorescrl5               ;jump ahead if not
                mov  dx,3dah                    ;status byte address
restorescrl3:   in   al,dx                      ;get status byte
                test al,1                       ;test bit
                jnz  restorescrl3               ;loop till 0
                cli                             ;disable interrupts
restorescrl4:   in   al,dx                      ;get status byte
                test al,1                       ;test bit
                jz   restorescrl4               ;loop till 1
restorescrl5:   movsw                           ;transfer char to scrn
                loop restorescrl2               ;go do next in y
                pop  dx                         ;restore xx,y ctrs
                add  bx,160                     ;forward ptr to next y
                dec  dl                         ;dec y counter
                jnz  restorescrl1               ;loop if another line
restorescrl6:   sti                             ;reenable interrupts
                pop  ds                         ;restore ds
                pop  bp                         ;restore bp
                ret  12
restorescreen endp


;-------------------------------------------------------------------------------
;procedure savescren(box :pointer; x,y,xx,y :byte;);
;-------------------------------------------------------------------------------
;
savescren proc far
                push bp                         ;save bp
                mov  bp,sp                      ;set stack frame
                push ds                         ;ds changed
                mov  bl,snow_check              ;getch snow_check
                mov  ax,video_buff              ;fetch video address
                mov  ds,ax                      ;ds points to buffer
                les  di,dword ptr[bp+14]        ;es:di pts to box
                sub  ax,ax                      ;
                mov  al,[bp+10]                 ;y in ax
                dec  ax                         ;count y from 0
                mov  dl,160                     ;160 bytes per y
                mul  dl                         ;ax times 160
                sub  dx,dx                      ;
                mov  dl,[bp+12]                 ;x in dx
                dec  dx                         ;count cols from 0
                shl  dx,1                       ;double for attributes
                add  ax,dx                      ;offset of topleft corner
                mov  dh,[bp+8]                  ;xx to dh
                mov  dl,[bp+6]                  ;y to dl
                sub  cx,cx                      ;clear cx
                cld                             ;set direction flag
savescrl1:      mov  si,ax                      ;set ds:si scrn ptr
                mov  cl,dh                      ;xx counter
                push dx                         ;save xx, y ctrs
                push ax                         ;save line start ptr
savescrl2:      or   bl,bl                      ;protect against snow?
                je   savescrl5                  ;jump ahead if not
                mov  dx,3dah                    ;status byte address
savescrl3:      in   al,dx                      ;get status byte
                test al,1                       ;test bit
                jnz  savescrl3                  ;loop till 0
                cli                             ;disable interrupts
savescrl4:      in   al,dx                      ;get status byte
                test al,1                       ;test bit
                jz   savescrl4                  ;loop till 1
savescrl5:      movsw                           ;move word to buffer
                loop savescrl2                  ;go do next in y
                pop  ax                         ;restore line start ptr
                pop  dx                         ;restore xx,y ctrs
                add  ax,160                     ;forward ptr to next y
                dec  dl                         ;dec y counter
                jnz  savescrl1                  ;loop if another line
savescrl6:      sti                             ;reenable interrupts
                pop  ds                         ;restore ds
                pop  bp                         ;restore bp
                ret  12
savescren endp

;-------------------------------------------------------------------------------
;function altkeydown: boolean;
;-------------------------------------------------------------------------------
;
altkeydown proc far
                mov  ah,2                       ;bios kybd status func
                int  16h                        ;call the interrupt
                mov  bl,1                       ;true value
                test al,8                       ;test bit 3
                jnz  altkeydownl1               ;jump if true
                mov  bl,0                       ;false value
altkeydownl1:   mov  al,bl                      ;place value for return
                ret
altkeydown endp

CODE            ENDS
                END
