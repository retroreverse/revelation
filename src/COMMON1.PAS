{ÖÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ·
 º ú                        Revelation BBS Systems                          ú º
 º                          ÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍ                            º
 º                                                                            º
 º FileName   : COMMON1.PAS                                                   º
 º Description: More Global Routines                                          º
 º Version    : n/a [Revelation v0.85]                                        º
 º                                                                            º
 º ú                                                                        ú º
 ÓÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ½}
{$A+,B+,E+,F+,I+,L+,N-,O+,R-,S+,V-}
unit common1;

interface

uses
  crt, dos,
  myio,
  tmpcom,tpansi;

function checkpw:boolean;
procedure cline(var s:string; dd:string);
procedure pausescr;
procedure wait(b:boolean);
(*procedure fix_window;*)
procedure inittrapfile;
procedure chatfile(b:boolean);
procedure local_input1(var i:string; ml:integer; tf:boolean);
procedure local_input(var i:string; ml:integer);
procedure local_inputl(var i:string; ml:integer);
procedure local_onek(var c:char; ch:string);
function chinkey:char;
procedure inli1(var s:string);
Procedure SplitChat(LocTop, LocLeft,
                    RemTop, RemLeft,
                    MaxLines, InpLen : Byte;
                    Regular: Boolean);

procedure chat;
Procedure SysOpShell(takeuser:boolean);
procedure globat(i:integer);
procedure exiterrorlevel;
procedure showsysfunc;
procedure readinzscanm;
procedure savezscanm;
procedure readinzscanf;
procedure savezscanf;
procedure redrawforansi;

implementation

uses
	common, common2, common3;

{ Check the supplied password. }
function checkpw:boolean;
var s:string[20];
begin
 checkpw:=TRUE;
 If (systat.systempw<>'') then begin
	dosansion:=FALSE;
  prfmsg('COMSYPW','');

	echo:=false;
	input(s,20);
	echo:=TRUE;

	if (s<>systat.systempw) then
	begin
		checkpw:=FALSE;
		if (incom) and (s<>'') then sysoplog('*** Wrong SysOp Password = '+s+' ***');
	end;
 End;
end;


{ Process a chat line. }
procedure cline(var s:string; dd:string);
var i,u:integer;
    sx,sy,sz:byte;  { Saved cursor position, Data length }
    b,savwindowon:boolean;  { Saved cwindowon }
begin
  sx:=wherex; sy:=wherey; sz:=textattr;
  savwindowon:=cwindowon;

  if (not cwindowon) then begin
    cwindowon:=TRUE;
    schangewindow(TRUE,1);
  end;
  commandline('');
  window(1,1,80,25);

  if (systat.istopwindow) then
    gotoxy(2,getwindysize(systat.curwindow))
  else
    gotoxy(2,26-getwindysize(systat.curwindow));
  tc(15); textbackground(1); write(dd+' ');
  tc(14); local_inputl(s,78-wherex);

  inuserwindow;
  gotoxy(sx,sy); textattr:=sz;
  if (not savwindowon) then sclearwindow;
end;

{ Pause output until the caller responds. }
procedure pausescr; {FIX} {FIX AFTER .MSG TO STRING}
var ddt,dt1,dt2:datetimerec;  { Calendar and clock fields }
    i,x:integer;
    s:string[3];
    c:char;
    bb:byte;
begin
  nosound;
  bb:=curco;
  cl(8);
  x:=lenn(getmsg('COMPAUSE','')); prfmsg('COMPAUSE',''); lil:=0;

  getkey(c);

  if ((okansi) and (not hangup)) then begin
    s:=cstr(x);
    if (outcom) then begin
      if (okavatar) then pr1(^Y^H+chr(x)+^Y+' '+chr(x)+^Y^H+chr(x))
      else begin
        pr1(#27+'['+s+'D');
        for i:=1 to x do pr1(' ');
        pr1(#27+'['+s+'D');
      end;
    end;
    if (wantout) then begin
      for i:=1 to x do write(^H);
      for i:=1 to x do write(' ');
      for i:=1 to x do write(^H);
    end;
  end else begin
    for i:=1 to x do outkey(^H);
    for i:=1 to x do outkey(' ');
    for i:=1 to x do outkey(^H);
    if (trapping) then begin
      for i:=1 to x do write(trapfile,^H);
      for i:=1 to x do write(trapfile,' ');
      for i:=1 to x do write(trapfile,^H);
    end;
  end;
  if (not hangup) then setc(bb);
end;

{ Show or erase the wait prompt. }
procedure wait(b:boolean); {FIX} {AGAIN, FIX AFTER MSG->STR}
const lastc:byte=0;
var c,len:integer;  { Data length }
begin
  if (b) then begin
    lastc:=curco;
    prfmsg('COMWAIT','');
  end else begin
    len:=Length(StripColor(getmsg('COMWAIT','')));
    for c:=1 to len do prompt(^H);
    for c:=1 to len do prompt(' ');
    for c:=1 to len do prompt(^H);
    setc(lastc);
  end;
end;

(*procedure fix_window;
var wind:windowrec;
    x,y,i,z:integer;
begin
  if (useron) then begin
    x:=wherex; y:=wherey;
    if (not systat.istopwindow) then begin
      if (systat.bwindow) then begin
        window(1,1,80,25);
        gotoxy(1,25);
        if (y>=22) then for i:=1 to 4-(25-y) do writeln;
        if (y>=22) then dec(y,4-(25-y));
      end;
      gotoxy(x,y);
    end else begin
      if (systat.bwindow) then begin
        window(1,1,80,25);
        savescreen(wind,1,1,80,y);
        if (y>=22) then z:=25-y else z:=5;
        if (z>=2) then movewindow(wind,1,z);
        if (z<=4) then y:=(y-z)+1;
        if (y>=22) then y:=21;
        if (y<=0) then y:=1;
        gotoxy(x,y);
      end;
    end;
    if (systat.bwindow) then topscr;
  end;
end;*)

{ Prepare the session capture file. }
procedure inittrapfile;
begin
  if (systat.globaltrap) or (thisuser.trapactivity) then trapping:=TRUE
    else trapping:=FALSE;
  if (trapping) then begin
    if (thisuser.trapseperate) then
      assign(trapfile,LogPath+'TRAP'+cstr(usernum)+'.MSG')
    else
      assign(trapfile,LogPath+'TRAP.MSG');
    {$I-} append(trapfile); {$I+}
    if (ioresult<>0) then begin
      rewrite(trapfile);
      writeln(trapfile);
    end;
    writeln(trapfile,'***** User Audit - '+nam+' on at '+date+' '+time+' *****');
  end;
end;

{ Control logging of chat text. }
procedure chatfile(b:boolean);
var
    s:string[91];
    cr:boolean;
begin
  s:='CHAT';
  IF (thisuser.chatseperate) THEN s:=s+cstr(usernum);
  s:=LogPath+s+'.MSG';
  if (not b) then begin
    if (cfo) then begin
      commandline('Chat Capture OFF (Recorded in "'+s+'")');
      cfo:=FALSE;
      if (textrec(cf).mode<>fmclosed) then close(cf);
    end;
  end else begin
    cfo:=TRUE;
    if (textrec(cf).mode=fmoutput) then close(cf);
    assign(cf,s);
    cr:=FALSE;
    {$I-} reset(cf); {$I+}
    if (ioresult<>0) then
      rewrite(cf)
    else begin
      close(cf);
      append(cf);
    end;
    writeln(cf,^M^J^M^J+dat+^M^J+'Recorded with user: '+nam+^M^J+'------------------------------------'+^M^J);
    commandline('Chat Capture ON ("'+s+'")');
  end;
end;

{ Read a line from the local console. }
procedure local_input1(var i:string; ml:integer; tf:boolean);
var r:real;
    cp:integer;
    cc:char;  { Command character }
begin
  cp:=1;
  repeat
    cc:=readkey;
    if (not tf) then cc:=upcase(cc);
    if (cc in [#32..#255]) then
      if (cp<=ml) then begin
        i[cp]:=cc;
        inc(cp);
        write(cc);
      end
      else
    else
      case cc of
        ^H:if (cp>1) then begin
            cc:=^H;
            write(^H' '^H);
            dec(cp);
          end;
    ^U,^X:while (cp<>1) do begin
            dec(cp);
            write(^H' '^H);
          end;
      end;
  until (cc in [^M,^N]);
  i[0]:=chr(cp-1);
  if (wherey<=hi(windmax)-hi(windmin)) then writeln;
end;

{ Read a line from the local console. }
procedure local_input(var i:string; ml:integer);  (* Input uppercase only *)
begin
  local_input1(i,ml,FALSE);
end;

{ Read a line from the local console. }
procedure local_inputl(var i:string; ml:integer);   (* Input lower & upper case *)
begin
  local_input1(i,ml,TRUE);
end;

{ Read one of the permitted local keys. }
procedure local_onek(var c:char; ch:string);                    (* 1 key input *)
begin
  repeat c:=upcase(readkey) until (pos(c,ch)>0);
  writeln(c);
end;

{ Poll for a pending input character. }
function chinkey:char;
var c:char;
begin
  c:=#0; chinkey:=#0;
  RemoteInput:=FALSE;
  if (keypressed) then begin
    c:=readkey;
    if (not wcolor) then cl(systat.sysopcolor);
    wcolor:=TRUE;
    if (c=#0) then
      if (keypressed) then begin
        c:=readkey;
        skey1(c);
        if (c=#68) then c:=#1 else c:=#0;
        if (buf<>'') then begin
          c:=buf[1];
          buf:=copy(buf,2,length(buf)-1);
        end;
      end;
    chinkey:=c;
  end else
    if (not com_rx_empty) and (incom) then begin
      c:=cinkey;
      if (wcolor) then cl(systat.usercolor);
      wcolor:=FALSE;
      RemoteInput:=TRUE;
      chinkey:=c;
    end;
end;

{ Read a chat line. }
procedure inli1(var s:string);             (* Input routine for chat *)
var cv,cc,cp,g,i:integer;  { Loop index, Command character }
    c,c1:char;
begin
  cp:=1;
  s:='';
  if (ll<>'') then begin
    prompt(ll);
    s:=ll; ll:='';
    cp:=length(s)+1;
  end;
  repeat
    getkey(c); checkhangup;
    case ord(c) of
      32..255:if (cp<79) then begin
                s[cp]:=c; pap:=cp; inc(cp);
                outkey(c);
                if (trapping) then write(trapfile,c);
              end;
      16:if okansi then begin
           getkey(c1);
           cl(ord(c1)-48);
         end;
      27:if (cp<79) then begin
           s[cp]:=c; inc(cp);
           outkey(c);
           if (trapping) then write(trapfile,c);
         end;
      8:if (cp>1) then begin
          dec(cp); pap:=cp;
          prompt(^H' '^H);
        end;
      24:begin
           for cv:=1 to cp-1 do prompt(^H' '^H);
           cp:=1;
           pap:=0;
         end;
       7:if (outcom) then sendcom1(^G);
      23:if cp>1 then
           repeat
             dec(cp); pap:=cp;
             prompt(^H' '^H);
           until (cp=1) or (s[cp]=' ');
       9:begin
           cv:=5-(cp mod 5);
           if (cp+cv<79) then
             for cc:=1 to cv do begin
               s[cp]:=' ';
               inc(cp); pap:=cp;
               prompt(' ');
             end;
         end;
  end;
  until ((c=^M) or (cp=79) or (hangup) or (not ch));
  if (not ch) then begin c:=#13; ch:=FALSE; end;
  s[0]:=chr(cp-1);
  if (c<>^M) then begin
    cv:=cp-1;
    while (cv>0) and (s[cv]<>' ') and (s[cv]<>^H) do dec(cv);
    if (cv>(cp div 2)) and (cv<>cp-1) then begin
      ll:=copy(s,cv+1,cp-cv);
      for cc:=cp-2 downto cv do prompt(^H);
      for cc:=cp-2 downto cv do prompt(' ');
      s[0]:=chr(cv-1);
    end;
  end;
  nl;
end;

Type
 InpRec = Array[1..25] Of String[79];
Var
 LocArrowStr,
 RemArrowStr   : String[3];  { Remote navigation sequence }
 ArrowWasRem,
 WasRem        : Boolean;  { Previously remote }

 { Paint the split chat background. }
 Procedure SetupChatBGround(Regular: Boolean);
 Begin
  Cls;
  If Regular Then PrintF('CHAT_REG')
  Else PrintF('CHAT_VER');
 End;

 { Append one character to the message. }
 Procedure DoChar(Key: Char; Var X,Y:Byte; LocTop,LocLeft,RemTop,RemLeft,{Top,Left,}MaxLines,Len,Col: Byte; Var Inp:InpRec;
                  Var ArrowStr: String; Regular: Boolean);
 Var WorkStr : String;  { Work str text }
     Tmp     : Integer;

  { Switch chat cursor positions. }
  Procedure GoSwitchXY(WorkX, WorkY: Byte);
  Begin
   If RemoteInput Then Begin
    RemoteXY((LocLeft - 1) + WorkX, (LocTop - 1) + WorkY);
    GotoXY((RemLeft - 1) + WorkX, (RemTop - 1) + WorkY);
   End
   Else Begin
    GotoXY((LocLeft - 1) + WorkX, (LocTop - 1) + WorkY);
    RemoteXY((RemLeft - 1) + WorkX, (RemTop - 1) + WorkY);
   End;
  End;

  { Position the cursor. }
  Procedure SetXY;
  Begin
   GoSwitchXY(X, Y);
   cl(Col);
  End;

  { Clear the display. }
  Procedure Clr(ClrLen: Byte);
  Var TmpX : Byte;
  Begin
   If (Len >= 79) Then ClrE
   Else For TmpX := 1 To ClrLen Do prompt(' ');
  End;

  { Clear the active window. }
  Procedure ClrWindow;
  Var TmpY : Byte;
  Begin
   For TmpY := 1 to MaxLines Do Begin
    GoSwitchXY(1, TmpY);
    Clr(Len);
   End;
  End;

  { Keep the position within bounds. }
  Procedure CheckBounds;
  Var TmpY : Byte;
  Begin
   If Y > MaxLines Then Begin
    ClrWindow;
    cl(Col);

    For TmpY := 1 to (MaxLines Div 2) + 1 Do Begin
     GoSwitchXY(1, TmpY);
     Inp[TmpY] := Inp[TmpY + (MaxLines Div 2)];
     prompt(Inp[TmpY + (MaxLines Div 2)]);
    End;

    Y := TmpY;

    For TmpY := Y + 1 to 25 Do Inp[TmpY] := '';
   End;
  End;

 Begin
  If (ArrowStr = ^[) And (Key = '[') And (ArrowWasRem = RemoteInput) Then Begin
   ArrowStr := ^['[';
  End
  Else If (ArrowStr = ^['[') And (Key In ['A'..'D']) And (ArrowWasRem = RemoteInput) Then Begin
   Case Key Of
    'C':If X <= Length(Inp[Y]) Then Begin
         Inc(X);
         SetXY;
        End;
    'D':If X > 1 Then Begin
         Dec(X);
         SetXY;
        End;
   End;
   ArrowStr := '';
  End
  Else Begin
   If (ArrowWasRem = RemoteInput) Then ArrowStr := '';

   Case Key Of
    #27:Begin
         ArrowStr := ^[;
         ArrowWasRem := RemoteInput;
        End;
    #32..#255:If Not ((Length(Inp[Y]) >= Len) And (X <= Len)) Then Begin
         SetXY;
         If Length(Inp[Y]) < Len Then Begin
          Inc(X);
         End
         Else Begin
          Inc(Y);
          Inp[Y] := '';

          X := Length(Inp[Y - 1]);
          While (X > 1) And (Inp[Y - 1, X] <> ' ') Do Dec(X);

          If X >= (Len Div 2) Then Begin
           WorkStr := Copy(Inp[Y - 1], X + 1, Length(Inp[Y - 1]) - X + 1);
           Inp[Y - 1, 0] := Chr(X);

           Inp[Y] := WorkStr;
           For Tmp := 1 to Length(WorkStr) Do prompt(^H' '^H);
          End
          Else WorkStr := '';

          CheckBounds;
          X := 1;
          SetXY;
          prompt(WorkStr);
          X := Length(WorkStr) + 1;
          Inc(X);
         End;

         If X - 1 > Length(Inp[Y]) Then Begin
          Inp[Y] := Inp[Y] + Key;
          prompt(Key);
         End
         Else Begin
          Insert(Key, Inp[Y], X - 1);
          Dec(X); SetXY; Inc(X);
          prompt(Copy(Inp[Y], X - 1, Length(Inp[Y]) - (X - 1) + 1));
          SetXY;
         End;

        End
        Else Begin
         If RemoteInput Then prompt(^G)
         Else Begin
          Tmp := 500;
          Repeat
           Dec(Tmp); Sound(Tmp); Delay(2);
          Until Tmp = 400;
          NoSound;
         End;
        End;
     ^H:If X > 1 Then Begin
         SetXY;
         Dec(X);

         If X + 1 > Length(Inp[Y]) Then Begin
          Delete(Inp[Y], Length(Inp[Y]), 1);
          prompt(^H' '^H);
         End
         Else Begin
          Delete(Inp[Y], X, 1);
          If X > 1 Then Begin
           Dec(X); SetXY; Inc(X);
          End
          Else SetXY; 
          prompt(Copy(Inp[Y], X - 1, Length(Inp[Y]) - (X - 1) + 1)+' ');
          SetXY;
         End;

        End;
     ^I:Begin
         Buf := '     ';
        End;
     ^M:Begin
         Inc(Y); X := 1;
         Inp[Y] := '';
         CheckBounds;
         Inp[Y] := '';
         SetXY;
         If AllCaps(Inp[Y - 1]) = 'EXIT' Then Ch := FALSE;

         If AllCaps(Inp[Y - 1]) = 'HANGUP' Then Hangup := TRUE;

         If AllCaps(Inp[Y - 1]) = 'REDRAW' Then Begin
          SetupChatBGround(Regular);
          SetXY;
         End;

         If AllCaps(Inp[Y - 1]) = 'CLEAR' Then Begin
          For Tmp := 1 to 25 Do Inp[Tmp] := '';
          X := 1; Y := 1;
          ClrWindow;
          SetXY;
         End;

         If AllCaps(Inp[Y - 1]) = 'PAGE' Then Begin
          prompt(^G);
          For Tmp := 650 to 700 Do Begin
           Sound(Tmp); Delay(4); NoSound;
          End;
          prompt(^G);
          Repeat
           Dec(Tmp); Sound(Tmp); Delay(2);
          Until Tmp = 200;
          prompt(^G);
          NoSound;
         End;

         If AllCaps(Inp[Y - 1]) = 'HELP' Then Begin
          For Tmp := 1 To 5 Do Begin
           Case Tmp Of
            1:WorkStr := 'EXIT   : Exit Chat';
            2:WorkStr := 'CLEAR  : Clear Window';
            3:WorkStr := 'PAGE   : Activate Page';
            4:WorkStr := 'HANGUP : Disconnect';
            5:WorkStr := 'REDRAW : Redraw Screen';
           End;
           CheckBounds;
           SetXY;
           Inp[Y] := WorkStr;
           prompt(WorkStr);
           Inc(Y);
          End;
          CheckBounds;
          SetXY;
         End;

        End;
     ^X:Begin
         X := Length(Inp[Y]) + 1;
         SetXY;
         Inp[Y] := '';
         While X > 1 Do Begin
          Dec(X);
          prompt(^H' '^H);
         End;
        End;

   End;
  End;

  WasRem := RemoteInput;
 End;

{ Handle split-screen chat. }
Procedure DoSplitChat(LocTop, LocLeft,
                      RemTop, RemLeft,
                      MaxLines, InpLen : Byte;
                      Regular: Boolean);

Var InpKey       : Char;  { Argument to GetKey }
    LocInp,
    RemInp       : InpRec;  { Record for rem inp }
    InUserWindow : Boolean;  { User window active }
    b,
    LocX,
    LocY,
    RemX,
    RemY         : Byte;  { Argument to DoChar }

Begin
 LocX := 1; LocY := 1; RemX := 1; RemY := 1;
 LocArrowStr := ''; RemArrowStr := ''; ArrowWasRem := FALSE; InUserWindow := FALSE;
 RemoteInput := FALSE; WasRem := FALSE;
 For b := 1 to 25 Do LocInp[b] := '';
 For b := 1 to 25 Do RemInp[b] := '';

 SetupChatBGround(Regular);

 cl(2);

 Buf := ' '^H;

 Repeat
  GetKey(InpKey);

  If Not RemoteInput And (InpKey = ^J) Then InUserWindow := Not InUserWindow;
  If InUserWindow Then RemoteInput := TRUE;

  If Not RemoteInput Then Begin
   DoChar(InpKey, LocX, LocY, LocTop, LocLeft, RemTop, RemLeft, MaxLines, InpLen, Systat.SysOpColor,
   LocInp, LocArrowStr, Regular);
  End
  Else Begin
   DoChar(InpKey, RemX, RemY, LocTop, LocLeft, RemTop, RemLeft, MaxLines, InpLen, Systat.UserColor,
   RemInp, LocArrowStr, Regular);
  End;

 Until (Not ch) or (Hangup);

 Cls;
 NL;
End;


{ Run the interactive chat loop. }
Procedure SplitChat(LocTop, LocLeft,
                    RemTop, RemLeft,
                    MaxLines, InpLen : Byte;
                    Regular: Boolean);
Var
 ChatStart,ChatEnd,TChatted:DateTimeRec;  { Calendar and clock fields }
 SavEcho,SavPrintingFile:Boolean;  { Saved echo, Saved printingfile }
 SavPap:Integer;  { Saved pap }
 s:String;


Begin
 NoSound;
 ChatActivated:=FALSE;
 GetDateTime(ChatStart);
  savprintingfile:=printingfile;
  savpap:=pap; ch:=TRUE; chatcall:=FALSE; savecho:=echo; echo:=TRUE;
  if (systat.autochatopen) then chatfile(TRUE)
     else if (thisuser.chatauto) then chatfile(TRUE);
  nl;
  thisuser.ac:=thisuser.ac-[alert];
  if (chatr<>'') then begin
    commandline(chatr); print(' '); chatr:='';
  end;

  DoSplitChat(LocTop, LocLeft,
              RemTop, RemLeft,
              MaxLines, InpLen,
              Regular);


  getdatetime(chatend);
  timediff(tchatted,chatstart,chatend);
  freetime:=freetime+dt2r(tchatted);
  tleft;
  s:='Chatted for '+longtim(tchatted);
  if (cfo) then begin
    s:=s+'  -{ Recorded in CHAT';
    if (thisuser.chatseperate) then s:=s+cstr(usernum);
    s:=s+'.MSG }-';
  end;
  sysoplog(s);
  ch:=FALSE; echo:=savecho;
  if ((hangup) and (cfo)) then
  begin
    writeln(cf);
    writeln(cf,'NO CARRIER');
    writeln(cf);
    writeln(cf,'>> Carrier lost ...');
    writeln(cf);
  end;
  pap:=savpap; printingfile:=savprintingfile;
  if (cfo) then chatfile(FALSE);

  sprompt(LastPrompt);
End;

{ Run the interactive chat loop. }
procedure chat;
var chatstart,chatend,tchatted:datetimerec;  { Calendar and clock fields }
    s,xx:string;
    t1:real;
    i,savpap:integer;  { Saved pap }
    c:char;
    savecho,savprintingfile:boolean;  { Saved echo, Saved printingfile }
begin
  ChatActivated:=FALSE;
  nosound;
  getdatetime(chatstart);
  dosansion:=FALSE;

  savprintingfile:=printingfile;
  savpap:=pap; ch:=TRUE; chatcall:=FALSE; savecho:=echo; echo:=TRUE;
  if (systat.autochatopen) then chatfile(TRUE)
     else if (thisuser.chatauto) then chatfile(TRUE);
  nl;
  thisuser.ac:=thisuser.ac-[alert];

  printf('CHATIN');

  cl(systat.sysopcolor); wcolor:=TRUE;

  if (chatr<>'') then begin
    commandline(chatr);
  end;

  repeat
    inli1(xx);
    if (xx[1]='/') then xx:=allcaps(xx);
    if (copy(xx,1,6)='/TYPE ') then begin
      s:=copy(xx,7,length(xx));
      if (s<>'') then begin
        printfile(s);
        if (nofile) then prfmsg('COMNFINC','');
      end;
    end
    else if (xx='/SHELL') and (thisuser.sl=255) then begin
      prfmsg('COMSDINC','');
      sysopshell(TRUE)
    end
    else if ((xx='/HELP') or (xx='/?')) then prfmsg('COMHMINC','')
    else if (xx='/CLS') then cls
    else if (xx='/PAGE') then begin
      for i:=650 to 700 do begin
        sound(i); delay(4);
        nosound;
      end;
      repeat
        dec(i); sound(i); delay(2);
        nosound;
      until (i=200);
      prompt(^G^G);
    end

    else if (xx='/ACS') then begin
      prfmsg('COMACINC',''); inputl(s,20);
      if (aacs(s)) then prfmsg('COMAGINC','')
        else prfmsg('COMABINC','');
    end

    else if (xx='/OFF') then begin
      prfmsg('COMHUINC','');
      hangup:=TRUE;
    end
    else if (xx='/Q') then begin
      t1:=timer;
      while (abs(t1-timer)<0.6) and (empty) do;
      if (empty) then begin ch:=FALSE; prfmsg('COMQUINC',''); end;
    end;
    if (cfo) then writeln(cf,xx);
  until ((not ch) or (hangup));

  chatr := '';

  printf('CHATOUT');

  getdatetime(chatend);
  timediff(tchatted,chatstart,chatend);

  freetime:=freetime+dt2r(tchatted);

  tleft;
  s:='Chatted for '+longtim(tchatted);
  if (cfo) then begin
    s:=s+'  -{ Recorded in CHAT';
    if (thisuser.chatseperate) then s:=s+cstr(usernum);
    s:=s+'.MSG }-';
  end;
  sysoplog(s);
  ch:=FALSE; echo:=savecho;
  if ((hangup) and (cfo)) then
  begin
    writeln(cf);
    writeln(cf,'NO CARRIER');
    writeln(cf);
    writeln(cf,'>> Carrier lost ...');
    writeln(cf);
  end;
  pap:=savpap; printingfile:=savprintingfile;
  commandline('');
  if (cfo) then chatfile(FALSE);

  sprompt(LastPrompt);
end;

{ Open a DOS shell for the sysop. }
Procedure SysOpShell(takeuser:boolean);
var opath:string;  { Original directory }
    t:real;
    sx,sy,ret:integer;  { Saved cursor position, Return code }
    bb:byte;

  { Handle the shell command. }
  procedure dosc;
  var s:string;
      i:integer;
  begin
    s:=^M^J+#27+'[0m';
    for i:=1 to length(s) do ansioutput(s[i]);
  end;

Begin
  bb:=curco;
  getdir(0,opath);
  t:=timer;
  if (useron) and (incom) then prfmsg('COMTODOS','');
  sx:=wherex; sy:=wherey;

  Window(1,1,80,25);
  SaveScreen(ShellWindow,1,1,80,25);

  TextBackGround(0);  TextColor(7);
  ClrScr;
  WriteLn('Type "EXIT" to return.');
  dosc;
  dosansion:=FALSE;

  if (not takeuser) then shelldos('',ret)
    else shelldos('REMOTE.BAT',ret);

  getdatetime(tim);
  if (useron) then com_flush_rx;
  chdir(opath);

  ClrScr;

  RemoveWindow(ShellWindow);

  gotoxy(sx,sy);
  if (useron) then begin
    freetime:=freetime+timer-t;
    topscr;
    sdc;
    if (incom) then prfmsg('COMBKDOS','');
  end;
  setc(bb);
End;

{ Run a batch command. }
procedure globat(i:integer);
var wind:windowrec;  { Saved text window }
    s:string;
    t:real;
    xx,yy,z,ret:integer;  { Return code }
begin
  xx:=wherex; yy:=wherey; z:=textattr;
  getdir(0,s);
  chdir(start_dir);
  savescreen(wind,1,1,80,25);
  t:=timer;
  shelldos('GLOBAT'+chr(i+48)+' '+cstr(NodeNumber)+' '+cstr(ModemR.ComPort)+' '+cstr(Value(ConnectSpd)),ret);
  getdatetime(tim);
  com_flush_rx;
  freetime:=freetime+timer-t;
  removewindow(wind);
  chdir(s);
  if (useron) then topscr;
  gotoxy(xx,yy); textattr:=z;
end;

{ Exit with a DOS error level. }
procedure exiterrorlevel;
var wind:windowrec;  { Saved text window }
    s:string;
    xx,yy,z,ee:integer;  { Argument to halt }
    c:char;
    re:boolean;
begin
  savescreen(wind,1,1,80,25);
  xx:=wherex; yy:=wherey; z:=textattr;
  clrscr;
  writeln('[> Exit at ERRORLEVEL '+cstr(exiterrors)+', correct? ');
  writeln;
  write('[A]bort [Y]es [O]ther : ');
  repeat c:=upcase(readkey) until (c in ['A','Y','O',^M]);
  if (c<>^M) then write(c);
  writeln;
  ee:=-1;
  case c of
    'O':begin
          writeln;
          write('Enter ERRORLEVEL (-1 to abort) : ');
          readln(s);
          if (s<>'') then ee:=value(s);
        end;
    'Y':ee:=exiterrors;
  end;
  if (ee<>-1) then begin
    writeln;
    write('Generate a run-time error? [Yes] : ');
    repeat c:=upcase(readkey) until (c in ['Y','N',^M]);
    re:=(c<>'N');
  end;
  removewindow(wind);
  if (useron) then topscr;
  gotoxy(xx,yy); textattr:=z;
  if (ee<>-1) then begin
    exiterrors:=ee;
    if (re) then runerror(0) else halt(ee);
  end;
end;

{ Display operator functions. }
procedure showsysfunc;
var imagef:file of windowrec;  { File of window records }
    wind,swind:windowrec;  { Saved text window }
    xx,yy,z:integer;
    c:char;
    badd:boolean;  { Badd flag }
begin
  assign(imagef,systat.SystemPath+'sysfunc.dat');
  {$I-} reset(imagef); {$I+}
  if (ioresult<>0) then commandline('"'+systat.SystemPath+'SYSFUNC.DAT" missing')
  else begin
    {$I-} read(imagef,wind); {$I+} badd:=(ioresult<>0);
    if (badd) then commandline('Errors reading image data from SYSFUNC.DAT');
    close(imagef);
    if (not badd) then begin
      savescreen(swind,1,1,80,25);
      xx:=wherex; yy:=wherey; z:=textattr;
      removewindow(wind);
      cursoron(FALSE);
      c:=readkey;
      removewindow(swind);
      if (useron) then topscr;
      gotoxy(xx,yy); textattr:=z;
      cursoron(TRUE);
    end;
  end;
end;

{ Load message scan choices. }
procedure readinzscanm;
var
  zscanfile:file of mbasescan;  { File of mbasescan records }
  i:integer;
begin
  assign(zscanfile,systat.msgpath+memboard.filename+'.scn');
  {$I-} reset(zscanfile);  {$I+}
  if IOResult=0 then begin
    seek(zscanfile,usernum);
    read(zscanfile,zscanm);
    close(zscanfile);
  end else begin
    rewrite(zscanfile);
    zscanm.zscan:=true;
    for i := 1 to 6 do zscanm.hiread[i]:=0;
    for i := 1 to systat.maxusers do
      write(zscanfile,zscanm);
    close(zscanfile);
  end;
end;

{ Save message scan choices. }
procedure savezscanm;
var
  zscanfile:file of mbasescan;  { File of mbasescan records }
  temp:mbasescan;
  i:integer;
begin
  assign(zscanfile,systat.msgpath+memboard.filename+'.scn');
  {$I-} reset(zscanfile);  {$I+}
  if IOResult=0 then begin
    seek(zscanfile,usernum);
    write(zscanfile,zscanm);
    close(zscanfile);
  end else begin
    rewrite(zscanfile);
    temp.zscan:=true;
    for I := 1 to 6 do temp.hiread[i]:=0;
    for i := 1 to systat.maxusers do
      write(zscanfile,temp);
    seek(zscanfile,usernum);
    write(zscanfile,zscanm);
    close(zscanfile);
  end;
end;

{ Load file scan choices. }
procedure readinzscanf;
var
  zscanfile:file of fbasescan;  { File of fbasescan records }
  i:integer;
  temp:string;
begin
  if pos('.',memuboard.filename)>0 then
    temp:=copy(memuboard.filename,1,pos('.',memuboard.filename)-1) {-1 ????}
  else temp:=memuboard.filename;
  assign(zscanfile,systat.systempath+temp+'.scn');
  {$I-} reset(zscanfile); {$I+}
  if IOResult=0 then begin
    seek(zscanfile,usernum);
    read(zscanfile,zscanf);
    close(zscanfile);
  end else begin
    rewrite(zscanfile);
    zscanf.zscan:=true;
    for i := 1 to systat.maxusers do
      write(zscanfile,zscanf);
    close(zscanfile);
  end;
end;

{ Save file scan choices. }
procedure savezscanf;
var
  zscanfile:file of fbasescan;  { File of fbasescan records }
  i:integer;
  temp:string;
  temp2:fbasescan;
begin
{  temp:=copy(memuboard.filename,1,pos('.',memuboard.filename)-1);
  assign(zscanfile,systat.systempath+temp+'.SCN'); }
  assign(zscanfile,systat.systempath+memuboard.filename+'.SCN');
  {$I-} reset(zscanfile); {$I+}
  if IOResult=0 then begin
    seek(zscanfile,usernum);
    write(zscanfile,zscanf);
    close(zscanfile);
  end else begin
    rewrite(zscanfile);
    temp2.zscan:=true;
    for I:=1 to systat.maxusers do
      write(zscanfile,temp2);
    seek(zscanfile,usernum);
    write(zscanfile,zscanf);
    close(zscanfile);
  end;
end;

{ Repaint the console for ANSI mode. }
procedure redrawforansi;
begin
  if (dosansion) then begin dosansion:=FALSE; topscr; end;
  textattr:=7; curco:=7;
  if ((outcom) and (okansi)) then begin
    if (okavatar) then pr1(^V+^A+#7) else pr1(#27+'[0m');
  end;
end;

end.
