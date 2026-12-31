{ÖÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ·
 º ú                        Revelation BBS Systems                          ú º
 º                          ÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍ                            º
 º                                                                            º
 º FileName   : SYSOP2.PAS                                                    º
 º Description: System Configuration Editor                                   º
 º Version    : v0.1500                                                       º
 º                                                                            º
 º ú                                                                        ú º
 ÓÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ½}
{$A+,B+,E+,F+,I+,L+,N-,O+,R-,S+,V-}
unit sysop2;

interface

uses
  crt, dos, overlay,
  sysop2a, sysop2b, sysop2c, sysop2d, sysop2e, sysop2f, sysop2g,
  sysop2i, sysop2z,
  common;

procedure changestuff;

implementation

const
  aresure='Are You Sure This Is What You Want';

{ Check the selected configuration option. }
function wantit:boolean;
begin
  nl; wantit:=pynq(aresure);
end;

{ Run the settings editor. }
procedure changestuff;
var c:char;
    done,abort,next,savepause:boolean;  { Loop exit flag, Cancellation requested, Skip to the next entry, Saved pause }
begin
  repeat
    done:=FALSE;
    cls;
    sprint(#3#5+'System configuration:');
    nl;
    abort:=FALSE; next:=FALSE; savepause:=FALSE;
    printacr('A. Modem configuration',abort,next);
    printacr('B. File paths & BBS configuration',abort,next);
    printacr('C. System ACS settings',abort,next);
    printacr('D. System variables',abort,next);
    printacr('E. System flagged functions',abort,next);
    printacr('F. File section configuration',abort,next);
    printacr('G. New user and Auto-Validation settings',abort,next);
    printacr('N. Network Configuration',abort,next);
    printacr('Z. Default colors',abort,next);
    nl;
    prt('Enter selection (A-G,K,N,S,Z) [Q]uit : ');
    onek(c,'QABCDEFGLMNZ'^M);
    case c of
      'A':pomodem;
      'B':pofile;
      'C':poslsettings;
      'D':pogenvar;
      'E':poflagfunc;
      'F':pofilesconfig;
      'G':ponewauto;
      'N':pofido;
      'Z':pocolors;
      'Q':done:=TRUE;
    end;
  until ((done) or (hangup));
  savesystat;
  if (savepause) then thisuser.ac:=thisuser.ac+[pause];
end;

end.
