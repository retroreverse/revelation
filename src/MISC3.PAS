{ÖÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ·
 º ú                        Revelation BBS Systems                          ú º
 º                          ÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍ                            º
 º                                                                            º
 º FileName   : MISC3.PAS                                                     º
 º Description: Macros/Find User/Sysop Status                                 º
 º Version    : v0.2000                                                       º
 º                                                                            º
 º ú                                                                        ú º
 ÓÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ½}
{$A+,B+,E+,F+,I+,L+,N-,O+,R-,S+,V-}
unit misc3;

interface

uses
  crt, dos, overlay,
  common;

procedure mmacro;
procedure finduserws(var usernum:integer);
procedure sysopstatus;

implementation

{ Edit a keyboard macro. }
procedure mmacro;
var macrf:file of macrorec;  { File of macro records }
    c,mc:char;
    mcn,n,n1,mn:integer;
    done,macchanged:boolean;  { Loop exit flag, Macro modified }

  { Process a control key. }
  procedure doctrl(c:char);
  begin
    cl(3); prompt('^'+c); cl(1);
  end;

  { List keyboard macros. }
  procedure listmac(s:string);
  var i:integer;
  begin
    prfmsg('MSCLMAC1','');
    for i:=1 to length(s) do
      if (s[i]>=' ') then prompt(s[i]) else doctrl(chr(ord(s[i])+64));
    prfmsg('MSCLMAC2','');
  end;

  { List stored macros. }
  procedure listmacs;
  var i:integer;
  begin
    prfmsg('MSCLMACH','');
    for i:=1 to 4 do begin
      case i of
        1:prfmsg('MSCLMACD','');
        2:prfmsg('MSCLMACE','');
        3:prfmsg('MSCLMACF','');
        4:prfmsg('MSCLMACR','');
      end;
      listmac(macros.macro[i]);
    end;
    prfmsg('MSCLMACB','');
  end;

  { Edit the keyboard macros. }
  procedure mmacroo(c:char);
  var mc:char;  { Argument to prfmsg }
      n1,n,mcn,mn:integer;
      s:string[255];
  begin
    mc:=c;
    prfmsg('MSCRMAC',mc+'~'+mc);
    mcn:=ord(mc)-64;
    n:=1; s:=''; macok:=FALSE;
    mn:=pos(mc,'DEFR');
    repeat
      getkey(c);
{      if ((n<=240) and (c=chr(mcn))) then c:=#0;}

      if (c=^H) then begin
        c:=#0;
        if (n>=2) then begin
          prompt(^H' '^H); dec(n);
          if (s[n]<#32) then prompt(^H' '^H);
        end;
      end;

      if ((n<=240) and (c<>#0) and (c<>chr(mcn))) then begin
        if (c in [#32..#255]) then begin
          outkey(c);
          s[n]:=c; inc(n);
        end else
          if (c in [^A,^B,^C,^G,^I,^J,^K,^L,^M,^N,^P,^Q,^S,^T,
                    ^U,^V,^W,^X,^Y,^Z,#27,#28,#29,#30,#31]) then begin
            if (c=^M) then nl
              else doctrl(chr(ord(c)+64));
            s[n]:=c; inc(n);
          end;
      end;
    until ((c=chr(mcn)) or (hangup));
    s[0]:=chr(n-1);
    prfmsg('MSCVMAC',mc);
    listmac(s); prfmsg('MSCCMACC','');
    com_flush_rx;
    if pynq(getmsg('MSCCMACQ','')) then begin
      macros.macro[mn]:=s;
      prfmsg('MSCMACS','');
      macchanged:=TRUE;
    end else
      prfmsg('MSCMACNS','');
    macok:=TRUE;
  end;

begin
  macchanged:=FALSE;
  done:=FALSE;
  listmacs;
  repeat
    prfmsg('MSCMACPT','');
    onek(c,'QLDEFR?');
    case c of
      '?':prfmsg('MSCMACHP','');
      'D','E','F','R':mmacroo(c);
      'L':listmacs;
      'Q':done:=TRUE;
    end;
  until (done) or (hangup);
  if (macchanged) then
    with thisuser do begin
      assign(macrf,systat.SystemPath+'macro.lst');
      {$I-} reset(macrf); {$I+}
      if (ioresult<>0) then begin
        sysoplog('!!! "MACRO.LST" file not found.  Created.');
        rewrite(macrf); close(macrf); reset(macrf);
      end;
      if (mpointer=-1) then mpointer:=filesize(macrf);
      seek(macrf,mpointer); write(macrf,macros); close(macrf);
    end;
end;

{ Look up a caller in the user file. }
procedure finduserws(var usernum:integer);
var user:userrec;  { Caller account }
    nn,duh:astr;  { Result of AllCaps }
    t,i,i1,gg:integer;  { File position }
    c:char;
    ufo,done,asked:boolean;  { User file was open, Loop exit flag, Asked flag }
begin
  ufo:=(filerec(UserF).mode<>fmclosed);
  if (not ufo) then reset(UserF);
  Mpl(25);
  inputl(nn,25);
  nn:=AllCaps(nn);
  usernum:=value(nn);
  if (nn='SYSOP') then nn:='1';
  if (usernum>0) then begin
    if (usernum>filesize(UserF)-1) then begin
      prfmsg('MSCFUANF','');
      usernum:=0;
    end else begin
      seek(UserF,usernum);
      read(UserF,user);
    end;
  end else
    if (nn<>'') then begin
      done:=FALSE; asked:=FALSE;
      gg:=0;
      while ((gg<filesize(UserF)-1) and (not done)) do begin
        inc(gg);
        seek(UserF,gg);
        read(UserF,user);
        if (Not user.Deleted) and (pos(nn,allcaps(user.name))<>0) then
          if (allcaps(user.name)=nn) then
            usernum:=gg
          else begin
            if (not asked) then begin prfmsg('MSCFUNA',''); asked:=TRUE; end;
            prfmsg('MSCFUAF',user.name);
            onek(c,'QYN'^M);
            done:=TRUE;
            case c of
              'Q':usernum:=-1;
              'Y':usernum:=gg;
            else
                  done:=FALSE;
            end;
          end;
      end;
      if (usernum=0) then prfmsg('MSCFUANF','')
      else if (usernum=-1) then prfmsg('MSCFUFA','');
    end;
  if (not ufo) then close(UserF);
end;

{ Display operator status. }
Procedure SysOpStatus;
Begin
 If (sysop) then printf('SYSOPIN')
 Else printf('SYSOPOUT');
End;

end.
