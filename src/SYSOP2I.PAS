{ÖÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ·
 º ú                        Revelation BBS Systems                          ú º
 º                          ÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍ                            º
 º                                                                            º
 º FileName   : SYSOP2I.PAS                                                   º
 º Description: Network Configuration                                         º
 º Version    : v0.1500                                                       º
 º                                                                            º
 º ú                                                                        ú º
 ÓÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ½}
{$A+,B+,E+,F+,I+,L+,N-,O+,R-,S+,V-}
unit sysop2i;

interface

uses
  crt, dos, overlay,
  common;

procedure pofido;

implementation

const
  aresure='Are You Sure This Is What You Want';

{ Check the selected configuration option. }
function wantit:boolean;
begin
  nl; wantit:=pynq(aresure);
end;


{ Configure FidoNet settings. }
procedure pofido;
var NetworkF:File of NetworkRec;  { File of network records }
    c:char;
    cc:integer;  { Command character }
    s:string[27];
    abort,next,done,changed:boolean;  { Cancellation requested, Skip to the next entry, Loop exit flag, Unsaved edits }
begin
  done:=FALSE;
  repeat
    with Network do begin
      cls;
      sprint(#3#5+'Network Configuration');
      nl;
      abort:=FALSE; next:=FALSE;
      printacr('A. Origin line     : "'+origin+'"',abort,next);
      printacr('B. NetMail Path    : "'+NetMailPath+'"',abort,next);
      printacr('C. EchoMail Path   : "'+EchoMailPath+'"',abort,next);
      printacr('D. NodeList Path   : "'+NodeListPath+'"',abort,next);

      printacr('!. Hold Non-SysOp NetMail : '+syn(nholduser),abort,next);
      nl;
      printacr('NetMail Status Bits',abort,next);
      nl;
      printacr('1. Hold      : '+syn(nhold),abort,next);
      printacr('2. Crash     : '+syn(ncrash),abort,next);
      printacr('3. Kill/Sent : '+syn(nkill),abort,next);

      nl;
      prt('Enter selection (A-D,!,1-3) [Q]uit: ');
      onek(c,'QABCD!123'^M);
      nl;
      case c of
        'Q':done:=TRUE;
        'A':begin
             print('Enter new origin line');
						 prt(':'); mpl(50); inputwn1(origin,50,'E',changed);
           end;
        'B'..'D':Begin
              prt('Enter new ');
              case c of
                'B':prt('NetMail');
                'C':prt('EchoMail');
                'D':prt('NodeList');
              end;
              prt(' Path:');
              nl; mpl(60); input(s,60);
              if (s<>'') then begin
                While Pos('\\',s)>0 do Delete(s,Pos('\\',s),1);
                If (copy(s,length(s),1)<>'\') then s:=s+'\';
                if (wantit) then
                  case c of
                    'B':NetMailPath:=s;
                    'C':EchoMailPath:=s;
                    'D':NodeListPath:=s;
                  end;
              end;
            End;
        '!','1'..'3':begin
              Case c of
               '!':nholduser:=not nholduser;
               '1':nhold:=not nhold;
               '2':ncrash:=not ncrash;
               '3':nkill:=not nkill;
              End;
              Changed:=TRUE;
            end;
      end;
    end;
  until ((done) or (hangup));
  assign(NetworkF,systat.SystemPath+'NETWORK.DAT');
  reset(NetworkF);
  write(NetworkF,Network);
  close(NetworkF);
end;

end.
