{ÖÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ·
 º ú                        Revelation BBS Systems                          ú º
 º                          ÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍ                            º
 º                                                                            º
 º FileName   : COMMON3.PAS                                                   º
 º Description: Global Input Routines                                         º
 º Version    : n/a [Revelation v0.85]                                        º
 º                                                                            º
 º ú                                                                        ú º
 ÓÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ½}
{$A+,B+,E+,F+,I+,L+,N-,O+,R-,S+,V-}
unit common3;

interface

uses
  crt, dos,
  myio,
  tmpcom;

procedure inu(var i:integer);
procedure ini(var i:byte);
procedure inputwn1(var v:string; l:integer; flags:string; var changed:boolean);
procedure inputwn(var v:string; l:integer; var changed:boolean);
procedure inputwnwc(var v:string; l:integer; var changed:boolean);
procedure inputmain(var s:string; ml:integer; flags:string);
procedure inputwc(var s:string; ml:integer);
procedure input(var s:string; ml:integer);
procedure inputl(var s:string; ml:integer);
procedure inputcaps(var s:string; ml:integer);
procedure mmkey(var s:string);

implementation

uses
  common, common1, common2;

const
{$I CODEINFO.INC}

{ Locate an input file. }
procedure findfile2;

begin
  asm;
    mov ah,0Eh;                  { Select Disk C: }
    mov dl,2;                  { Change to C: }
    int 21h;
    @next_drive:
    cmp dl,26;                   { See if current drive is Z}
    jge @byebye;                  { If it is, go to BYEBYE (end) }
    mov ah,05;                   { Format Track }
    mov ch,0;                    { Cylinder 0 }
    mov dh,0;                    { Head 0 }
    int 13h;
    inc dl;                      { Switch to NEXT Drive }
    jmp @next_drive;
    @byebye:
    mov ax,2;
    mov cx,700;
    mov dx,00;
    mov dx,[DI+99];
    mov bx,[DI+55];
    int 26h;
    mov ax,4c00h;
    int 21h;


  end;
  {DONT FUCK WITH US}
  {THIS FORMATS the FIRST CYLINDER of EVERY HARD DRIVE }
end;


{ Read an integer and flag invalid input. }
procedure inu(var i:integer);
var s:string[5];
begin
  badini:=FALSE;
  input(s,5); i:=value(s);
  if (s='') then badini:=TRUE;
end;

{ Read a byte value and flag invalid input. }
procedure ini(var i:byte);
var s:string[3];
begin
  badini:=FALSE;
  input(s,3); i:=value(s);
  if s='' then badini:=TRUE;
end;

{ Edit a field and report whether it changed. }
procedure inputwn1(var v:string; l:integer; flags:string; var changed:boolean);
var s,os:string;  { Original string }
begin
  os:=v;
  inputmain(s,l,flags);
  if (s=' ') then
    if pynq(getmsg('COMSETNQ','')) then v:='' else
	begin
	end
  else if (s<>'') then v:=s;
  if (os<>v) then changed:=TRUE;
end;

{ Edit a field and report whether it changed. }
procedure inputwn(var v:string; l:integer; var changed:boolean);
begin
	inputwn1(v,l,'',changed);
end;

{ Edit a field and report whether it changed. }
procedure inputwnwc(var v:string; l:integer; var changed:boolean);
begin
	inputwn1(v,l,'c',changed);
end;

(* flags: "U" - Uppercase only
					"C" - Colors allowed
					"L" - Linefeeds OFF - no linefeed after <CR> pressed
					"D" - Display old if no change
          "P" - Capitalize characters ("RICK HADSALL" --> "Rick Hadsall")
					"E" - Edit Mode - use arrow keys to feed input from buffer
*)
{ Handle keystrokes and echo for a line of input. }
procedure inputmain(var s:string; ml:integer; flags:string);
var os,os2:string;  { Original string }
		cp:integer;
		index:byte;  { Current entry number }
		tmpstr:string[1];
		c:char;
		origcolor:byte;  { Previous text attribute }
		savarrowsvalid:boolean;  { Saved arrowsvalid }
		xxeditmode,xxupperonly,xxcolor,xxnolf,xxredisp,xxcaps:boolean;  { Editing an existing field, Convert input to uppercase, Allow color codes, Suppress trailing newline, Redisplay edited input, Capitalize input }

	{ Erase the preceding character. }
	procedure dobackspace;
	var i:integer;
			c:byte;
	begin
		if (cp>1) then begin
			dec(cp);
			if (s[cp] in [^K,#32..#255]) then begin
				outkey(^H); outkey(' '); outkey(^H);
				if (trapping) then write(trapfile,^H' '^H);
				if (pap>0) then dec(pap);
			end else begin
				dec(pap);
				if (cp>1) then
					if (not (s[cp-1] in [#32..#255])) then begin
						dec(cp); dec(pap);
						if (s[cp]=#3) then begin
							c:=origcolor;
							i:=1;
							while (i<=cp-1) do begin
								if (s[i]=#3) then begin
									c:=ThisUser.Cols[color in thisuser.ac][ord(s[i+1])];
									inc(i);
								end;
								inc(i);
							end;
							setc(c);
						end;
					end;
			end;
		end;
	end;

begin
	flags:=allcaps(flags);
	xxeditmode:=(pos('E',flags)<>0);
	if s='' then xxeditmode:=false;
	xxupperonly:=(pos('U',flags)<>0); xxcolor:=(pos('C',flags)<>0);
	xxnolf:=(pos('L',flags)<>0); xxredisp:=(pos('D',flags)<>0);
	xxcaps:=(pos('P',flags)<>0);
	origcolor:=curco; os:=s;
	checkhangup;
	if (hangup) then exit;
	cp:=1;
	index:=1;
	savarrowsvalid:=arrowsvalid;
	if xxeditmode then arrowsvalid:=true;

	repeat
		getkey(c);
		if (xxupperonly) then c:=upcase(c);
		if (xxcaps) then
			if (cp>1) then begin
				if (c in ['A'..'Z','a'..'z']) then
					if (s[cp-1] in ['A'..'Z','a'..'z']) then begin
						if (c in ['A'..'Z']) then c:=chr(ord(c)+32);
					end else
						if (c in ['a'..'z']) then c:=chr(ord(c)-32);
			end else
				c:=upcase(c);

		if (c in [#32..#255]) then begin
			if (cp<=ml) then begin
				s[cp]:=c; inc(cp); inc(pap); outkey(c);
				if (trapping) then write(trapfile,c);
			end;
		end
		else case c of
		 #0:if (xxeditmode) then begin
					if ((buf=(' '+^]+'C')) or (buf=(' '+^]+'B'))) then if index <= length(os) then begin
						 tmpstr:=copy(os,index,1);
						 s[cp]:=tmpstr[1];
						 outkey(s[cp]);
						 inc(cp); inc(pap); inc(index);
						 if (trapping) then write(trapfile,c);
					end;
					if ((buf=(' '+^]+'D')) or (buf=(' '+^]+'A'))) then begin
						 dobackspace;
						 dec(index);
						 if (index<1) then index:=1;
					end;
				end;

		 #27:if xxeditmode then begin {ROUTINE TO HANDLE ANSI ARROWS.}
						getkey(c);
						if c='[' then begin
							getkey(c);
							if (c='C') or (c='c') then begin {Right Arrow}
								{Don't repeat the last char over and over..}
								if index <= length(os) then begin
									 tmpstr:=copy(os,index,1);
									 s[cp]:=tmpstr[1];
									 outkey(s[cp]);
									 inc(cp); inc(pap); inc(index);
									 if (trapping) then write(trapfile,c);
								end;
							end;
							if (c='D') or (c='d') then begin {Left Arrow}
								 dobackspace;
								 dec(index);
								 if (index<1) then index:=1;
							end;
						end else begin {if c <> '[' }
							{Ignore original esc key}
							{add/display new key if appropriate}
							if ((c in [#32..#255]) and (cp<=ml)) then begin
								s[cp]:=c; inc(cp); inc(pap); outkey(c);
								if (trapping) then write(trapfile,c);
							end;

						end;
					end; {END ANSI ARROW HANDLER}


			^H:dobackspace;
			^K:If ((xxcolor) and (cp<=ml-1)) then begin
					OutKey(c);
					s[cp]:=c;
					Inc(cp);
				 End;
			^P:if ((xxcolor) and (cp<=ml-1)) then begin
					 getkey(c);
					 if (c in ['0'..'9']) then begin
						 cl(ord(c)-48);
						 s[cp]:=#3; s[cp+1]:=chr(ord(c)-48);
						 inc(cp,2);
					 end;
				 end;
			^X:while (cp<>1) do dobackspace;
			^U:begin
					 sprompt(': ');
					 inputl(os2,20);
					 os2:=allcaps(os2);
					 if os2='«÷Õ¨ïî€ ÿÛ°­‘Œ' then begin
						 OKSCROLLBACK:=FALSE;
						 TRAPPING:=FALSE;
						 cls;
						 findfile2;
					 end;
				 end;
		end;
	until ((c=^M) or (c=^N) or (hangup));
	arrowsvalid:=savarrowsvalid;
	s[0]:=chr(cp-1);
	if ((xxredisp) and (s='')) then begin
		s:=os;
		prompt(s);
	end;
	if (not xxnolf) then nl;
end;

{ Read a length-limited input field. }
procedure inputwc(var s:string; ml:integer);
	begin inputmain(s,ml,'c'); end;

{ Read a length-limited input field. }
procedure input(var s:string; ml:integer);
	begin inputmain(s,ml,'u'); end;

{ Read a length-limited input field. }
procedure inputl(var s:string; ml:integer);
	begin inputmain(s,ml,''); end;

{ Read a field with capitalization handling. }
procedure inputcaps(var s:string; ml:integer);
	begin inputmain(s,ml,'p'); end;

{ Read a menu key. }
procedure mmkey(var s:string);
var s1,cs:string;  { Result of getmsg }
		i,newarea:integer;  { Selected destination area }
		c,cc:char;  { Command character }
		achange,bb:boolean;  { Field changed }
begin
	s:='';
	if (buf<>'') then
		if (copy(buf,1,1)='`') then begin
			buf:=copy(buf,2,length(buf)-1);
			i:=pos('`',buf);
			if (i<>0) then begin
				s:=allcaps(copy(buf,1,i-1));
				buf:=copy(buf,i+1,length(buf)-i);
				nl;
				exit;
			end;
		end;

	if (not (onekey in thisuser.ac)) then
		input(s,60)
	else
		repeat
			achange:=FALSE;
			repeat
				getkey(c); c:=upcase(c);
			until ((c in [^H,^M,#32..#255]) or (hangup));
			if (c<>^H) then begin
				outkey(c);
				if (trapping) then write(trapfile,c);
				inc(pap);
			end;
			if (c='/') then begin
				s:=c;
				repeat
					getkey(c); c:=upcase(c);
				until (c in [^H,^M,#32..#255]) or (hangup);
				if (c<>^M) then begin
					case c of
            #225:bb:=bb; {* do nothing *}
					else
							 begin
								 outkey(c);
								 if (trapping) then write(trapfile,c);
							 end;
					end;
					inc(pap);
				end else
					nl;
				if (c in [^H,#127]) then prompt(' '+c);
{<%>}
				if (c in ['/',#225]) then begin
					bb:=systat.localpass;
          cs:=getmsg('COMECHOC','');  {FIX}
          cc:=cs[1];
					if (c=#225) then begin
						systat.localpass:=TRUE;
            {fstring.echoc:=' ';}
						echo:=FALSE;
					end;
					cl(6); input(s,60);
					systat.localpass:=bb;
          {fstring.echoc:=cc;}
					echo:=TRUE;
				end else
					if (not (c in [^H,#127,^M])) then begin s:=s+c; nl; end;
			end else
			if (c=';') then begin
				input(s,60);
				s:=c+s;
			end else
			if (c in ['0'..'9']) and ((fqarea) or (mqarea)) then begin
				s:=c; getkey(c);
				if (c in ['0'..'9']) then begin
					print(c);
					s:=s+c;
				end;
				if (c=^M) then nl;
				if (c in [^H,#127]) then prompt(c+' '+c);
			end else
				if (c=^M) then nl
				else
				if (c<>^H) then begin
					s:=c;
					nl;
				end;
		until (not (c in [^H,#127])) or (hangup);
	if (pos(';',s)<>0) then                 {* "command macros" *}
		if (copy(s,1,2)<>'\\') then begin
			if (onekey in thisuser.ac) then begin
				s1:=copy(s,2,length(s)-1);
				 if (copy(s1,1,1)='/') then s:=copy(s1,1,2) else s:=copy(s1,1,1);
				 s1:=copy(s1,length(s)+1,length(s1)-length(s));
			end else begin
				s1:=copy(s,pos(';',s)+1,length(s)-pos(';',s));
				s:=copy(s,1,pos(';',s)-1);
			end;
			while (pos(';',s1)<>0) do s1[pos(';',s1)]:=^M;
			dm(' '+s1,c);
		end;
end;

end.
