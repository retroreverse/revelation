{ÖÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ·
 º ú                        Revelation BBS Systems                          ú º
 º                          ÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍ                            º
 º                                                                            º
 º FileName   : MMODEM.PAS                                                    º
 º Description: Misc. Modem Routines                                          º
 º Version    : v0.2000                                                       º
 º                                                                            º
 º ú                                                                        ú º
 ÓÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ½}
{$A+,B+,E+,F+,I+,L+,N-,O+,R-,S+,V-}
unit mmodem;

interface

uses
  crt, dos, overlay,
  common,
  tmpcom,
  myio;


var
  p:array[1..2] of integer;
  ps:array[1..2] of astr;
  cmdline:array[1..12] of string[57];
  modemres:array[1..12] of string[25];
Const
  NumWindowLines:Byte=12;

  procedure blankcmnds;
  procedure rewritebbsmessages;
  procedure rewritemodemmessages;
  procedure addbbsmessage(message: string;rewriteit:boolean);
  procedure addmodemmessage(message: string);


function sendmodeminit(s:astr;timeout:real):string;
procedure outmodemstring1(s:astr);
procedure outmodemstring000(s:astr; showit:boolean);
procedure outmodemstring(s:astr);
procedure dophonehangup(showit:boolean);
procedure dophoneoffhook(showit:boolean);

implementation

  procedure blankcmnds;
    var
     cnt:integer;
    begin
     for cnt:=1 to NumWindowLines do begin
      cmdline[cnt]:='';
      modemres[cnt]:='';
     end;
    end;

  Procedure ReWriteBBSMessages;
  Var
   i:integer;
  begin
   TextBackGround(0);
   TextColor(3);
   If (TopBar=2) and (InTopBar) then begin
    Window(2,8,8,12);
    ClrScr;
    Window(40,8,47,12);
    ClrScr;
    Window(2,12,48,19);
    ClrScr;
    Window(2,8,48,19);
   End
   Else begin
    Window(2,8,48,19);
    ClrScr;
   End;
   For i:=1 to NumWindowLines do begin
    GotoXY(2,i);
    If (InTopBar) and (TopBar=2) and (i<=4) then begin
     Write(Copy(CmdLine[i],1,8));
     GotoXY(39,i);
     Write(Copy(CmdLine[i],38,8));
    End
    Else Write(CmdLine[i]);
   End;
   Window(1,1,80,25);
  end;

  Procedure RewriteModemMessages;
  Var
   i:Integer;
  Begin
   TextBackGround(0);
   TextColor(3);
   Window(53,8,79,19);
   ClrScr;
   For i:=1 to NumWindowLines do begin
    GotoXY((28-Length(ModemRes[i])) div 2,i);
    Write(ModemRes[i]);
   End;
   Window(1,1,80,25);
  End;

  procedure addbbsmessage(message: string;rewriteit:boolean);
  var
   cnt:integer; rwlf:text;
  begin
    assign(rwlf,logpath+'REVELATE.LOG');
    {$I-} append(rwlf); {$I+}
    if (IOResult<>0) then begin
      rewrite(rwlf);
      writeln(rwlf); writeln(rwlf,softwarename+softwareinfo+' WFC Menu Log');
      writeln(rwlf,softwarerights);
      writeln(rwlf);
    end;
    If Message<>'' then begin
      Message:=HourMinTime+Message;
      writeln(rwlf,date+' '+message);

      for cnt:=1 to NumWindowLines-1 do cmdline[cnt]:=cmdline[cnt+1];
      cmdline[NumWindowLines]:=message;
    End;
    close(rwlf);
    If rewriteit then rewritebbsmessages;
  end;

  procedure addmodemmessage(message: string);
  Var
   i:Integer;
  begin
    While pos(^M,message)<>0 do delete(message,pos(^M,message),1);
    While pos(^J,message)<>0 do delete(message,pos(^J,message),1);

    for I:=1 to NumWindowLines-1 do modemres[I]:=modemres[I+1];
    modemres[NumWindowLines]:=message;
    rewritemodemmessages;
  end;


function sendmodeminit(s:astr;timeout:real):string;
var
 elapsed:real;
 cnt:integer;
 result:string;
 done:boolean;
 tempin:char;
begin

 for cnt:=1 to length(s) do begin
  if s[cnt]='~' then begin
   delay(500);
   delete(s,cnt,1);
   dec(cnt);
  end
  else if s[cnt]='|' then begin
   com_tx(#13);
   s[cnt]:=#13;
  end
  else com_tx(s[cnt]);
 end;

 if copy(s,length(s),1)<>#13 then com_tx(#13)
 else delete(s,length(s),1);

  elapsed:=timer;
  done:=false;
  result:='';
  repeat
   if (not com_rx_empty) then begin
    tempin:=com_rx;
    if (tempin<>#10) or ((tempin=#13) and (result<>'')) then result:=result+tempin;
   end;
{   If pos(s,result)<>0 then result:='';  }   {95á14}
   If pos(modemr.ok,result)<>0 then done:=true;
  until ((abs(timer-elapsed)>timeout) or (done));
  while pos(#10,result)<>0 do delete(result,pos(#10,result),1);
  while pos(#13,result)<>0 do delete(result,pos(#13,result),1);
 sendmodeminit:=result;
end;


procedure outmodemstring1(s:astr);
var i:integer;
begin
  for i:=1 to length(s) do begin
    com_tx(s[i]);
(*
    if s[i] <> #13 then wr(1,s[i])
     else begin
      wr(1,'^');
      wr(1,'M');
     end;
*)
  end;
  if (s<>'') then com_tx(^M);
end;

procedure outmodemstring000(s:astr; showit:boolean);
var i:integer;
begin
  for i:=1 to length(s) do
    case s[i] of
      '~':delay(500);
    else
          begin
            com_tx(s[i]);
(*
            if (showit) then wr(1,s[i]);
*)
            delay(2);
          end;
    end;
  com_tx(^M);
end;

procedure outmodemstring(s:astr);
begin
  outmodemstring000(s,TRUE);
end;

procedure dophonehangup(showit:boolean);
var elapsed:real;
    try,rcode:integer;
    result:string;
begin
  if (connectspd<>'KB') then begin
    if showit then addbbsmessage(time+' Hanging up phone...',true);
    try:=0;
    com_flush_rx;
    while ((try<6) and (com_carrier) and (not keypressed)) do begin
      result:='';
      if allcaps(copy(modemr.hangup,1,3))='DTR' then begin
       term_ready(FALSE); delay(700); term_ready(TRUE);
      end
      else if modemr.hangup<>'' then outmodemstring000(modemr.hangup,showit);
      if (not com_rx_empty) then begin
       elapsed:=timer;
       while (not com_rx_empty) and (timer<=elapsed+2) do
        result:=result+com_rx;
      end;
      while copy(result,length(result),1)=#13 do
       delete(result,length(result),1);
      if result<>'' then addmodemmessage(result);
      inc(try);
    end;
    term_ready(TRUE);
  end;
{
  if (showit) then
    if (exist('plogoff.bat')) then
      shelldos(FALSE,'plogoff.bat',rcode);
}
end;

procedure dophoneoffhook(showit:boolean);
var rl1:real;
    c:char;
    done:boolean;
    result:string;
begin
 if showit then addbbsmessage(time+' Taking phone off-hook',true);
  delay(300); com_flush_rx;
  com_flush_rx; result:=sendmodeminit(modemr.offhook,2.5); com_flush_rx;
  rl1:=timer; done:=FALSE; c:=#0;
  repeat
    c:=ccinkey1;
    if (c<>#0) then begin
      if (c=^M) then done:=TRUE;
      if (c in [#32..#255]) then write;  (*wr(2,c);*)
    end;
  until ((abs(timer-rl1)>1.0) or (done)) or (keypressed);
  delay(50); com_flush_rx;

end;

end.
