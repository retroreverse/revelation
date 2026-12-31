{ÖÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ·
 º ú                        Revelation BBS Systems                          ú º
 º                          ÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍ                            º
 º                                                                            º
 º FileName   : AUTOMSG.PAS                                                   º
 º Description: Auto-Message System                                           º
 º Version    : v0.1000                                                       º
 º                                                                            º
 º ú                                                                        ú º
 ÓÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ½}
{$A+,B+,E+,F+,I+,L-,N-,O+,R-,S+,V-}

Unit AutoMsg;

Interface

Uses Crt,
     Common,
     Emulate;


procedure readamsg;
procedure wamsg;

Implementation

{ Display the current auto-message. }
procedure readamsg;
var filv:text;  { Stream for systat.TextPath }
    s:astr;
    i,j:integer;
begin
  nl;
  assign(filv,systat.TextPath+'AUTO.MSG');
  {$I-} reset(filv); {$I+}
  nofile:=(ioresult<>0);
  j:=0;
  if (nofile) then prfmsg('AMNOAM','')
  else begin
    readln(filv,s);
    case s[1] of
      '@':if (aacs(systat.anonpubread)) then
            s:=copy(s,2,length(s))+' (Posted Anonymously)'
            else s:='Anonymous';
      '!':if (cso) then s:=copy(s,2,length(s))+' (Posted Anonymously)'
                   else s:='Anonymous';
    end;
    varstr:=s;
    prfmsg('AMTITLE',varstr);
    repeat
      readln(filv,s);
      if lenn(s)>j then j:=lenn(s);
    until (eof(filv));
    if (j>=thisuser.linelen) then j:=thisuser.linelen-1;
    reset(filv); readln(filv,s);
    prfmsg('AMBORDERT','');
    repeat
      readln(filv,s); varstr:=s;
      prfmsg('AMMTEXT',varstr);
    until eof(filv);
    prfmsg('AMBORDERB','');
    close(filv);
  end;
end;

{ Replace the public auto-message. }
procedure wamsg;
var filvar:text;  { Stream for systat.TextPath }
    i,j:integer;
    am:array[1..30] of astr;  { Field being edited }
    n:astr;
    c:char;
    abort,next:boolean;  { Cancellation requested, Skip to the next entry }
begin
  if (ramsg in thisuser.ac) then
    prfmsg('AMRESTR','')
  else begin
    abort:=FALSE;
    if mso then begin
      prfmsg('AMBEGINS','');
      i:=0;
      repeat
        inc(i);
        cl(3); inputwc(am[i],79);
      until ((am[i]='.') or (i=30) or (hangup));
      if (am[i]='.') then dec(i);
      j:=i;
    end else begin
      prfmsg('AMBEGIN','');
      for i:=1 to 3 do begin cl(3); inputwc(am[i],79); end;
      j:=3;
    end;
    prfmsg('AMAFINP','');
    if (j<>0) then begin
      repeat
        abort:=FALSE;
        prfmsg('AMLISTT','');
        for i:=1 to j do begin varstr:=am[i]; prfmsg('AMLIST',varstr); end;
        prfmsg('AMLISTB','');
        prfmsg('AMISITOK','');
        onekcr:=FALSE; onekda:=FALSE; onek(c,'NYR '^M);
        case c of
          'R':prfmsg('AMRELIST','');
          'N':prfmsg('AMNO','');
        else
              prfmsg('AMYES','');
        end;
      until (c<>'R') or (hangup);
      if (c<>'N') then begin
        n:=nam;
        if (aacs(systat.anonpubpost)) then
          if pynq(getmsg('AMPOSTA','')) then
            if (realsl=255) then n:='!'+n else n:='@'+n;

        assign(filvar,systat.TextPath+'auto.msg');
        {$I-} reset(filvar); {$I+}
        if (ioresult<>0) then assign(filvar,systat.TextPath+'auto.msg');
        rewrite(filvar);
        writeln(filvar,n);
        for i:=1 to j do writeln(filvar,am[i]);
        close(filvar);

        prfmsg('AMSAVED','');
        sysoplog('Changed Auto-Message To: ');
        for i:=1 to j do sysoplog(#3#3+am[i]);
      end else
        prfmsg('AMABORT','');
    end else
      prfmsg('AMABORT','');
  end;
end;


End.
