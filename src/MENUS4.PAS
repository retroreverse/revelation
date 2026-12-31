{ÖÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ·
 º ú                        Revelation BBS Systems                          ú º
 º                          ÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍ                            º
 º                                                                            º
 º FileName   : MENUS4.PAS                                                    º
 º Description: Auto Validateion Command                                      º
 º Version    : v0.2000                                                       º
 º                                                                            º
 º ú                                                                        ú º
 ÓÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ½}
(*****************************************************************************)
{$A+,B+,E+,F+,I+,L+,N-,O+,R-,S+,V-}
unit menus4;

interface

uses
  crt, dos, overlay,
  common;

procedure autovalidationcmd(pw:astr);

implementation

{ Apply automatic validation from a menu command. }
procedure autovalidationcmd(pw:astr);
var s:astr;
    ok:boolean;  { Operation succeeded }
begin
  if (pw='') then begin
    sysoplog('-> Auto-Validation command executed - No PW specified!  Nothing done.');
    prfmsg('MNUAVFNA','');
    exit;
  end;
  if (thisuser.sl=systat.autosl) and (thisuser.dsl=systat.autodsl) and
     (thisuser.ar=systat.autoar) then begin
    sysoplog('-> Already validated user executed Auto-Validation command');
    prfmsg('MNUAVABV','');
    exit;
  end;

  prfmsg('MNUAVHDR','');
  input(s,50);
  if (s='') then prfmsg('MNUABORT','')
  else begin
    ok:=(s=allcaps(pw));
    if (not ok) then begin
      sysoplog('-> User entered wrong password for Auto-Validation: "'+s+'"');
      prfmsg('MNUWRNG','');
    end else begin
      sysoplog('-> User correctly entered Auto-Validation password.');
      autovalidate(thisuser,usernum);
      topscr; commandline('User Validated.');
      printf('autoval');
      if (nofile) then prfmsg('MNUOKAY','');
    end;
  end;
end;

end.
