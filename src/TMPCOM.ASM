code segment word public
assume cs:code, ds:data

public  cominstall,comflushrx,comflushtx
public  compurgetx,comrx,comdeinstall,comcarrier;comrxempty
public  comtxready,comtxempty,comtx,comlowerdtr
public  comraisedtr,ansiwrt


data    segment
        extrn  usefossil:byte;
        extrn  fosport:word;
data    ends




;----------------------------------------------------------------------------
;function cominstall(dofossil:boolean; portnum:word)
;----------------------------------------------------------------------------
cominstall proc far
                mov bx,sp
                mov al,ss:[bx+6]
                cmp al,01h
                jne com_inst1
                mov dx,fosport
                mov ah,04h
                int 14h
                cmp ax,1954h
                jne com_inst1
                mov dx,fosport
                mov ax,0FF0h
                int 14h
                mov al,01h
                jmp com_inst2
com_inst1:      mov al,00h
com_inst2:      ret
cominstall endp

;-----------------------------------------------------------------------------
;procedure comdeinstall
;-----------------------------------------------------------------------------
comdeinstall proc far
                mov usefossil,00h
                mov dx,fosport
                mov ah,05h
                int 14h
                ret
comdeinstall endp

;-----------------------------------------------------------------------------
;function comcarrier:boolean
;-----------------------------------------------------------------------------
comcarrier proc far
                mov dx,fosport
                mov ah,03h
                int 14h
                and ax,0080h
                cmp ax,00h
                je com_carrier2
                mov al,01h
                jmp com_carrier1
com_carrier2:   mov al,00h
com_carrier1:   ret
comcarrier endp

;-----------------------------------------------------------------------------
;function comtxempty:boolean
;-----------------------------------------------------------------------------
comtxempty proc far
                mov dx,fosport
                mov ah,03h
                int 14h
                and ax,4000h
                cmp ax,00h
                je  com_tx_empty2
                mov al,01h
                jmp com_tx_empty1
com_tx_empty2:  mov al,00h
com_tx_empty1:  ret
comtxempty endp

;  { this function returns TRUE if the receive buffer is empty. }
;-----------------------------------------------------------------------------
;function comrxempty:boolean;
;-----------------------------------------------------------------------------
comrxempty proc far
                mov dx,fosport
                mov ah,0Ch
                int 14h
                cmp ax,0FFFFh
                jne com_rx_empty2
                mov al,1
                jmp com_rx_empty1
com_rx_empty2:  mov al,0
com_rx_empty1:  ret
comrxempty endp

;-----------------------------------------------------------------------------
;procedure comflushrx;
;-----------------------------------------------------------------------------
comflushrx proc far
                mov dx,fosport
                mov ah,0Ah
                int 14h
                ret
comflushrx endp

;----------------------------------------------------------------------------
;procedure comflushtx;
;----------------------------------------------------------------------------
comflushtx proc far
                mov dx,fosport
                mov ah,08h
                int 14h
                ret
comflushtx endp

;----------------------------------------------------------------------------
;procedure com_purge_tx;
;----------------------------------------------------------------------------
compurgetx proc far
                mov dx,fosport
                mov ah,09h
                int 14h
                ret
compurgetx endp


;-----------------------------------------------------------------------------
;function comrx:char;
;-----------------------------------------------------------------------------
comrx proc far
                call comrxempty
                cmp  al,0
                jne  com_rx2
                mov  dx,fosport
                mov  ah,02h
                int  14h
                jmp  com_rx1
com_rx2:        mov  al,0
com_rx1:        ret
comrx endp

;----------------------------------------------------------------------------
;function comtxready: Boolean;
;----------------------------------------------------------------------------
comtxready proc far
                mov al,1
                ret
comtxready endp



;  { send a character.  Waits until the transmit buffer isn't full,
;    then puts the character into it.  The interrupt driver will
;    send the character once the character is at the head of the
;    transmit queue and a transmit interrupt occurs. }

;-----------------------------------------------------------------------------
;procedure comtx(ch:char);
;-----------------------------------------------------------------------------
comtx proc far
                mov bx,sp               ;Set The Stack Frame
                mov al,ss:[bx+4]        ;GET CH:CHAR value
                mov dx,fosport
                mov ah,01h
                int 14h
                ret
comtx endp


;  { lower (deactivate) the DTR line.  Causes most modems to hang up. }
;-----------------------------------------------------------------------------
;procedure comlowerdtr;
;-----------------------------------------------------------------------------
comlowerdtr proc far
                mov dx,fosport
                mov al,00h
                mov ah,06h
                int 14h
                ret
comlowerdtr endp

;  { raise (activate) the DTR line. }
;-----------------------------------------------------------------------------
;procedure comraise_dtr;
;-----------------------------------------------------------------------------
comraisedtr proc far
                mov dx,fosport
                mov al,01h
                mov ah,06h
                int 14h
                ret
comraisedtr endp

;-----------------------------------------------------------------------------
;Procedure ansiwrt(mych:char)
;-----------------------------------------------------------------------------
ansiwrt proc far
                mov bx,sp
                mov al,ss:[bx+4]
                mov ah,19
                int 14h
                ret
ansiwrt endp

code ends
     end

