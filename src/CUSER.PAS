{ÖÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ·
 º ú                        Revelation BBS Systems                          ú º
 º                          ÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍ                            º
 º                                                                            º
 º FileName   : CUSER.PAS                                                     º
 º Description: User Configuration/Changing                                   º
 º Version    : v0.1100                                                       º
 º                                                                            º
 º ú                                                                        ú º
 ÓÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ½}
{$A+,B+,E+,F+,I+,L+,N-,O+,R-,S+,V-}
unit cuser;

interface

uses
  crt, dos, overlay,
  common;

procedure cstuff(which,how:byte; var user:userrec);

implementation

(******************************************************************************
 procedure: cstuff(which,how:byte; var user:userrec);
---
 purpose:   Inputs user information.
---
 variables passed:

    which- 1:Account Note   x:Reference #1  11:Screen size
           2:Age            7:User name     12:*Sex
           3:ANSI status    8:Phone #       1x:Reference #2
           x:Modem Type     9:Password      14:*Zip code
           5:Computer Type 10:Real name

      how- 1:New user logon in process
           2:Menu edit command
           3:Called by the user-list editor

     user- User information to modify

******************************************************************************)

var callfromarea:integer;  { Calling area }

{ Present the caller's configuration options. }
procedure cstuff(which,how:byte; var user:userrec);
var done,done1:boolean;  { Loop exit flag }
    try:integer;  { Attempt counter }
    fi:text;  { Working text stream }
    s:astr;
    i:integer;

  { Locate the selected area. }
  procedure findarea;
  var c:char;
  begin
    prfmsg('CUSFROMW',''); prfmsg('CUSFROMP','');
    onek(c,'123');
    if (hangup) then exit;
    callfromarea:=ord(c)-48;
    done1:=TRUE;
  end;
  
  { Edit address. }
  procedure doaddress;
  begin
    if (how=3) then prfmsg('CUSUNUE','')
      else prfmsg('CUSUNUSR','');
    prfmsg('CUSUNPMT','');
    if (how=3) then inputl(s,30) else inputcaps(s,30);
    if (s<>'') then begin
      user.accountnote:=s;
      done1:=TRUE;
    end;
  end;

  { Edit age. }
  procedure doage;
  var b:byte;
      s:astr;

    { Check the numeric fields. }
    function numsok(s:astr):boolean;
    var i:integer;
    begin
      numsok:=FALSE;
      for i:=1 to 8 do
        if not ((s[i] in ['0'..'9']) or (i=3) or (i=6)) then exit;
      numsok:=TRUE;
    end;

  begin
    if (how=3) then prfmsg('CUSDOBE','') else prfmsg('CUSDOBU','');
    cl(3); input(s,8);
    if ((length(s)=8) and (s[3]='/') and (s[6]='/')) then
      if (numsok(s)) then
        if (ageuser(s)<3) then begin
          varstr:=cstr(ageuser(s)); prfmsg('CUSDOBTY',varstr);
        end else begin
          user.bday:=s;
          done1:=TRUE;
        end;
    if ((not done1) and (how=1)) then prfmsg('CUSDOBNG','');
  end;

  { Edit ANSI display. }
  procedure doansi; {FIX}
  begin
    pr(#27+'[0;1;5;33;40mANSI test'); tc(14+128); writeln('ANSI test');
    nl;
    if pynq(getmsg('CUSDYHAQ','')) then begin
      user.ac:=user.ac+[ansi];
      if pynq(getmsg('CUSDYHCQ','')) then user.ac:=user.ac+[color];
    end;
    done1:=TRUE;
  end;

  { Edit the caller computer description. }
  procedure docomputer;
  var fp:text;  { Stream for systat.TextPath }
      ctyp:array[1..31] of string[30];  { Choice type }
      i,n:integer;
      s,s1:astr;
      c:char;
      abort,next,other,cexist:boolean;  { Cancellation requested, Skip to the next entry, Other flag, Existing color selection }
  begin
    other:=TRUE; cexist:=FALSE;
    assign(fp,systat.TextPath+'computer.txt');
    {$I-} reset(fp); {$I+}
    if (ioresult=0) then begin
      cexist:=TRUE;
      other:=FALSE; i:=0;
      repeat
        inc(i);
        readln(fp,ctyp[i]);
      until eof(fp) or (i=30);
      close(fp);
      n:=i+1; ctyp[n]:='Other'; abort:=FALSE;
      for i:=1 to n do begin
        s:=#3#1+mln(cstr(i)+'.',3)+ctyp[i];
        if (odd(i)) then s1:=s else begin
          varstr:=mln(s1,33)+s; prfmsg('CUSCTLS',varstr);
        end;
      end;
      if (odd(n)) then begin varstr:=s1; prfmsg('CUSTCLS',varstr); end;
      if (how=3) then prfmsg('CUSCTE','')
        else prfmsg('CUSCTU','');
      input(s,2); i:=value(s);
      if (i>=1) and (i<n) then begin
        user.computer:=ctyp[i];
        done1:=TRUE;
      end else
        if i=n then other:=TRUE;
    end;
    if (other) then begin
      if cexist then prfmsg('CUSCTO','')
        else prfmsg('CUSCTU','');
      if (how=3) then inputl(s,30) else inputcaps(s,30);
      if (s<>'') then begin
        user.computer:=s;
        done1:=TRUE;
      end;
    end;
    s:=''; i:=1;
    while (i<=length(user.computer)) do begin
      if (user.computer[i]<>#3) then s:=s+user.computer[i] else inc(i);
      inc(i);
    end;
  end;

  { Edit name. }
  procedure doname; {FIX w/ Strings}
  var i:integer;
      b:Byte;
      s1,s2:astr;
      ufo:boolean;  { User file was open }
      u:UserRec;  { Caller account }
  begin
    s2:='';
    If (How <> 1) Then prfmsg('CUSNMU','');
		InputMain(s,30,'L');
    If (How <> 1) Then NL;
    b := Length(s); s:=NoDoubleSpaces(s);
    done1:=TRUE;
    if ((not (s[1] in ['A'..'Z','a'..'z'])) or (s='')) then done1:=FALSE
    Else begin
     ufo:=(filerec(UserF).mode<>fmclosed);
     if (not ufo) then reset(UserF);
     for i:=1 to filesize(UserF)-1 do begin
       seek(UserF,i); read(UserF,u);
       if (allcaps(u.name)=allcaps(s)) And (Not u.Deleted) then begin
          done1:=FALSE;
          s2:='That name is already in use.';
       end;
     end;
     if (not ufo) then close(UserF);
    End;

    If (Done1) then begin
     Assign(fi,systat.SystemPath+'LOCKOUT.CTL');
     {$I-} Reset(fi); {$I+}
     If (IOResult=0) then begin
      While (Not Eof(fi)) and (Done1) do begin
       ReadLn(fi,s1);
       s1:=NoDoubleSpaces(s1);
       If Pos(AllCaps(s1),AllCaps(s))>0 then begin
        Done1:=FALSE;
        s2:='"'+Copy(s1,Pos(s1,s),Length(s1))+'" is locked out!';
       End;
      End;
      Close(fi);
     End;
    End;

    If (not done1) and (not hangup) then begin
     inc(try);
     sl1('Unacceptable Name : '+s);

     if s2='' then s := 'Sorry, can''t use that name.' else s:=s2;
     If (How <> 1) Then Begin
       varstr:=s; prfmsg('CUSNMNG',varstr);
     End Else Begin
       For b := 1 to b do prompt(^H' '^H);
       varstr:=s; prfmsg('CUSNMNGF',varstr);
       If Not Hangup Then Delay(3000);
       For b := 1 to Length(s) do prompt(^H' '^H);
     End;
    end;

    if (try>=3) then hangup:=TRUE;
    if (done1) then user.name:=s;
{    if ((done) and (how=1)) then user.realname:=caps(s);}
  end;

  { Edit phone. }
  procedure dophone;
  begin
    case how of
      2:findarea;
      3:callfromarea:=1;
    end;
    if (how=3) then prfmsg('CUSVPNE','')
      else prfmsg('CUSVPNU','');
    if (((how=1) and (callfromarea=3)) or (how=3)) then begin
      prfmsg('CUSVPNP',''); input(s,12);
      if (length(s)>5) then begin user.ph:=s; done1:=TRUE; end;
    end else begin
      prfmsg('CUSVPNQ',''); input(s,12);
      if (length(s)=12) and (s[4]='-') and (s[8]='-') then begin
        user.ph:=s;
        done1:=TRUE;
      end else
        if (how=1) then prfmsg('CUSVPNB','');
    end;
  end;

  { Change the caller's password. }
  procedure dopw;
  var t,s:astr;
      b : byte;
  begin
    case how of
      1:begin
          InputMain(s,20,'UL');
          For b := 1 to Length(s) do prompt(^H' '^H);
          If (length(s)<4) Then Begin
            prfmsg('CUSCPWTS','');
            If Not Hangup Then Delay(4000);
            For b := 1 to Length(t) do prompt(^H' '^H);
          End Else Begin
            Done1 := TRUE;
            User.pw := s;
            varstr:=s;
            prfmsg('CUSCPWSP',varstr);
          End;
        end;
      2:begin
          prfmsg('CUSCPWE','');
          input(s,20);
          if (s<>user.pw) then prfmsg('CUSCPWIP','')
          else begin
            prfmsg('CUSCPWIN','');
            repeat
              prfmsg('CUSCPWP','');
              mpl(20); input(s,20);
            until (((length(s)>=4) and (length(s)<=20)) or (s='') or (hangup));
            if (s<>'') then begin
              varstr:=s;
              prfmsg('CUSCPWNP',varstr);
              if pynq(getmsg('CUSUSURQ','')) then begin
                if (not hangup) then user.pw:=s;
                sysoplog('Changed password.');
                done1:=TRUE;
              end else
                prfmsg('CUSCPWAB','');
            end else
              prfmsg('CUSCPWAB','');
          end;
          prfmsg('CUSCPWNL','');
        end;
      3:begin
          prfmsg('CUSCPWCP',''); input(s,20);
          if (s<>'') then begin
            done1:=TRUE;
            user.pw:=s;
          end;
        end;
    end;
  end;

  { Edit the real name. }
  procedure dorealname;
  var i:integer;
  begin
    if (how=3) then prfmsg('CUSRNE','')
      else prfmsg('CUSRNU','');
    if (how=3) then inputl(s,36) else inputcaps(s,36);
    if (s='=') then s:=caps(user.name);
    while copy(s,1,1)=' ' do s:=copy(s,2,length(s)-1);
    while copy(s,length(s),1)=' ' do s:=copy(s,1,length(s)-1);
    if (pos(' ',s)=0) and (how<>3) then begin
      prfmsg('CUSRNNC','');
      s:='';
    end;
    if (s<>'') then begin
      user.realname:=s;
      done1:=TRUE;
    end;
  end;

  { Edit screen settings. }
  procedure doscreen;
  var v:string;
      bb:byte;
  begin
    if (how=1) then begin
      user.linelen:=systat.linelen;
      user.pagelen:=systat.pagelen;
    end;
    varstr:=cstr(thisuser.linelen); prfmsg('CUSSCRLL',varstr);
    ini(bb); if (not badini) then user.linelen:=bb;
    varstr:=cstr(thisuser.pagelen); prfmsg('CUSSCRPL',varstr);
    ini(bb); if (not badini) then user.pagelen:=bb;
    if (user.pagelen>50) then user.pagelen:=50;
    if (user.pagelen<4) then user.pagelen:=4;
    if (user.linelen>132) then user.linelen:=132;
    done1:=TRUE;
  end;

  { Edit sex. }
  procedure dosex;
  var c:char;
  begin
    if (how=3) then begin
      prfmsg('CUSSEXE','');
      onek(c,'MF '^M);
      if (c in ['M','F']) then user.sex:=c;
    end else begin
      user.sex:=#0;
      repeat
        prfmsg('CUSSEXU','');
        onek(user.sex,'MF'^M);
        if (user.sex=^M) then prfmsg('CUSSEXR','');
      until ((user.sex in ['M','F']) or (hangup));
    end;
    done1:=TRUE;
  end;

  { Edit the postal code. }
  procedure dozipcode;
  begin
    case how of
      2:findarea;
      3:callfromarea:=1;
    end;
    case callfromarea of
      1:begin
          if (how=3) then prfmsg('CUSZIPE','') else prfmsg('CUSZIPU','');
          input(s,10);
{          if (length(s) in [5,10]) then begin user.zipcode:=s; done1:=TRUE; end; }
          done1:=TRUE;
        end;
      2:begin
          prfmsg('CUSZIPC','');
          input(s,6);
          if ((length(s)=6) and
            (s[1] in ['A'..'Z']) and (s[2] in ['0'..'9']) and
            (s[3] in ['A'..'Z']) and (s[4] in ['0'..'9']) and
            (s[5] in ['A'..'Z']) and (s[6] in ['0'..'9'])) then
            done1:=TRUE
          else
            prfmsg('CUSZIPCI','');
        end;
      3:begin
          prfmsg('CUSZIPO','');
          input(s,10);
{          if (length(s)>2) then begin user.zipcode:=s; done1:=TRUE; end; }
          done1:=TRUE;
        end;
    end;
  end;

  { Configure the caller's mailbox. }
  procedure mailbox;
  begin
    if (nomail in user.ac) then begin
      user.ac:=user.ac-[nomail];
      prfmsg('CUSMBO','');
      sysoplog('Opened mailbox.');
    end else
      if pynq(getmsg('CUSCMBXQ','')) then begin
        user.ac:=user.ac+[nomail];
        prfmsg('CUSMBC','');
        sysoplog('Closed mailbox.');
      end;
    done1:=TRUE;
  end;

  { Toggle ANSI display. }
  procedure tog_ansi;
  var c:char;
  begin
    prfmsg('CUSANSP','');
    cl(3); onek(c,'123');
    user.ac:=user.ac-[ansi];
    user.ac:=user.ac-[avatar];
    case c of
      '2':user.ac:=user.ac+[ansi];
      '3':user.ac:=user.ac+[avatar];
    end;
(*
    if (ansi in user.ac) then begin
      user.ac:=user.ac-[ansi];
      print('ANSI disabled.');
    end else begin
      user.ac:=user.ac+[ansi];
      print('ANSI activated.');
    end;
*)
    done1:=TRUE;
  end;

  { Toggle color. }
  procedure tog_color;
  begin
    if (color in user.ac) then begin
      user.ac:=user.ac-[color];
      prfmsg('CUSANSD','');
    end else begin
      user.ac:=user.ac+[color];
      prfmsg('CUSANSA','');
    end;
    done1:=TRUE;
  end;

  { Toggle output pauses. }
  procedure tog_pause;
  begin
    if (pause in user.ac) then begin
      user.ac:=user.ac-[pause];
      prfmsg('CUSPAUD','');
    end else begin
      user.ac:=user.ac+[pause];
      prfmsg('CUSPAUA','');
    end;
    done1:=TRUE;
  end;

  { Toggle the input mode. }
  procedure tog_input;
  begin
    if (onekey in user.ac) then begin
      user.ac:=user.ac-[onekey];
      prfmsg('CUSINPF','');
    end else begin
      user.ac:=user.ac+[onekey];
      prfmsg('CUSINPO','');
    end;
    done1:=TRUE;
  end;

  { Toggle screen clearing between messages. }
  procedure tog_clsmsg;
  begin
    if (user.clsmsg) then begin
      user.clsmsg:=FALSE;
      prfmsg('CUSCLSD','');
    end else begin
      user.clsmsg:=TRUE;
      prfmsg('CUSCLSE','');
    end;
    done1:=TRUE;
  end;

  { Toggle AVATAR adjustment. }
  procedure tog_avadj;
  begin
    if (user.AvatarColorAdjust) then begin
      user.AvatarColorAdjust:=FALSE;
      prfmsg('CUSAVTD','');
    end else begin
      user.AvatarColorAdjust:=TRUE;
      prfmsg('CUSAVTE','');
    end;
    done1:=TRUE;
  end;

  { Toggle expert mode. }
  procedure tog_expert;
  begin
    if (novice in user.ac) then begin
      user.ac:=user.ac-[novice];
      chelplevel:=1;
      prfmsg('CUSEXPE','');
    end else begin
      user.ac:=user.ac+[novice];
      chelplevel:=2;
      prfmsg('CUSEXPD','');
    end;
    done1:=TRUE;
  end;

  { Edit the caller's color selections. }
  procedure chcolors;
  var s:astr;
      c,c1,c2:integer;
      ch:char;  { Input character }
      mcol,ocol:byte;  { Menu and original colors }
      ctyp,done:boolean;  { Choice type, Loop exit flag }

    { Select an attribute. }
    function colo(n:integer):astr;
    begin
      case n of
        0:colo:='Black';
        1:colo:='Blue';
        2:colo:='Green';
        3:colo:='Cyan';
        4:colo:='Red';
        5:colo:='Magenta';
        6:colo:='Yellow';
        7:colo:='White';
      end;
    end;

    { Draw a sample of the selected colors. }
    function dt(n:integer):astr;
    var s:astr;
    begin
      s:=colo(n and 7)+' on '+colo((n shr 4) and 7);
      if (n and 8)<>0 then s:=s+', High Intensity';
      if (n and 128)<>0 then s:=s+', Blinking';
      dt:=s;
    end;

    { Format a color setting. }
    function stf(n:integer):astr;
    var s:astr;
    begin
      case n of
        0:s:='Other';
        1:s:='Default';
        2:s:='Unused';
        3:s:='Yes/No';
        4:s:='Prompts';
        5:s:='Note';
        6:s:='Input line';
        7:s:='Y/N question';
        8:s:='Blinking';
        9:s:='Other';
      end;
      stf:=cstr(n)+'. '+mln(s,20);
    end;

    { List configurable color entries. }
    procedure liststf;
    var c:integer;
    begin
      nl;
      for c:=0 to 9 do begin
        setc(7); prompt(stf(c));
        setc(user.cols[ctyp][c]); print(dt(user.cols[ctyp][c]));
      end;
    end;

  begin
    ctyp:=color in user.ac;
    setc(7);
    if (ctyp) then prfmsg('CUSCOLSC','') else prfmsg('CUSCOLSB','');
    ch:='?'; done:=FALSE;
    repeat
      case ch of
        'Q':done:=TRUE;
        'L':liststf;
        '0'..'9':begin
              nl; setc(7); print('Current:'); nl;
              c1:=value(ch);
              setc(7); prompt(stf(c1));
              setc(user.cols[ctyp][c1]); print(dt(user.cols[ctyp,c1]));
              nl; setc(7); print('Colors:'); nl;
              for c:=0 to 7 do begin
                setc(7); prompt(cstr(c)+'. '); setc(c); prompt(mln(colo(c),12));
                setc(7); prompt(mrn(cstr(c+8),2)+'. '); setc(c+8); print(mln(colo(c)+'!',9));
              end;
              ocol:=user.cols[ctyp][c1]; nl;
              prt('Foreground: '); input(s,2);
              if (s='') then mcol:=ocol and 7 else mcol:=value(s);
              prt('Background: '); input(s,2);
              if (s='') then
                mcol:=mcol or (ocol and 112)
              else
                mcol:=mcol or (value(s) shl 4);
              if pynq(getmsg('CUSBLNKQ','')) then mcol:=mcol or 128;
              nl; setc(7); prompt(stf(c1)); setc(mcol); print(dt(mcol)); nl;
              if pynq(getmsg('CUSISCRQ','')) then user.cols[ctyp][c1]:=mcol;
            end;
      end;
      if (not done) then begin
        prfmsg('CUSCOLPT',''); onek(ch,'QL0123456789');
      end;
    until done or hangup;
    done1:=TRUE;
  end;

  { Check whether to pause output. }
  procedure checkwantpause;
  begin
    if pynq(getmsg('CUSSSPBQ','')) then
      user.ac:=user.ac+[pause]
    else
      user.ac:=user.ac-[pause];
    done1:=TRUE;
  end;

  { Handle the wrapping option. }
  procedure ww(www:integer);
  begin
    If Not ((How=1) And ((www=7) Or (www=9))) then nl;
    case www of
      1:doaddress;   2:doage;       3:doansi;
      4:{domodemtype}; 5:docomputer;  6:{dojob};
      7:doname;      8:dophone;     9:dopw;
     10:dorealname; 11:doscreen;   12:dosex;
     13:{doreference2}; 14:dozipcode;  15:mailbox;
     16:tog_ansi;   17:tog_color;  18:tog_pause;
     19:tog_input;  20:tog_clsmsg; 21:chcolors;

     22:tog_expert; 23:findarea;   24:checkwantpause;
     25:tog_avadj;
    end;
  end;
  
begin
  try:=0; done1:=FALSE;
  case how of
    1:repeat ww(which) until (done1) or (hangup);
    2,3:begin
        ww(which);
        if not done1 then prfmsg('CUSFCNA','');
      end;
  end;
end;

end.
