{ÖÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ·
 º ú                        Revelation BBS Systems                          ú º
 º                          ÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍ                            º
 º                                                                            º
 º FileName   : SYSOP2F.PAS                                                   º
 º Description: File Section Configuration                                    º
 º Version    : v0.1500                                                       º
 º                                                                            º
 º ú                                                                        ú º
 ÓÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ½}
{$A+,B+,E+,F+,I+,L+,N-,O+,R-,S+,V-}
unit sysop2f;

interface

uses
  crt, dos, overlay,
  sysop2fa,
  common;

procedure pofilesconfig;

implementation

const
  aresure='Are You Sure This Is What You Want';

{ Check the selected configuration option. }
function wantit:boolean;
begin
  nl; wantit:=pynq(aresure);
end;

{ Configure file transfer rules. }
procedure pofilesconfig;
var s:string[80];
    i:integer;
    c:char;
     b:byte;
    abort,next,done,changed:boolean;  { Cancellation requested, Skip to the next entry, Loop exit flag, Unsaved edits }
begin
  done:=FALSE;
  repeat
    with systat do begin
      cls;
      sprint(#3#5+'File section configuration');
      nl;
      abort:=FALSE;
      printacr('A. Archive configuration',abort,next);
      printacr('B. Upload/download ratio          :'+aonoff(uldlratio,'Active','In-active'),abort,next);
      printacr('C. Auto file point compensation   :'+aonoff(fileptratio,'Active','In-active'),abort,next);
{      NO LONGER USED.  NOW CONTAINED IN LIMITS.CTL     }
{      printacr('D. File point compensation ratio  :'+cstr(fileptcomp)+' to 1',abort,next);      }
      printacr('D. Base file size per 1 file point:'+cstr(fileptcompbasesize)+'k',abort,next);
      printacr('E. Upload time refund percent     :'+cstr(ulrefund)+'%',abort,next);
      s:='F. "To-SysOp" file base           :';
      if (tosysopdir=255) then s:=s+'*None*' else s:=s+cstr(tosysopdir);
      printacr(s,abort,next);
      printacr('G. Auto-validate ALL files ULed?  :'+syn(validateallfiles),abort,next);
      printacr('H. Max k-bytes allowed in TEMP\3\ :'+cstr(systat.maxintemp),abort,next);
      printacr('I. Min k-bytes to save for resume :'+cstr(systat.minresume),abort,next);
      nl;
      printacr('J. Path to Protocols :"'+Systat.ProtocolPath+'"',abort,next);
      printacr('K. Path to Archivers :"'+Systat.ArchivePath+'"',abort,next);
      nl;
      prt('Enter selection (A-K) [Q]uit : '); onek(c,'QABCDEFGHIJK'^M);
      nl;
      case c of
        'Q':done:=TRUE;
        'A':poarcconfig;
        'B':uldlratio:=not uldlratio;
        'C':fileptratio:=not fileptratio;
        'D'..'F':begin
              if (c<>'F') then prt('Range (0-255)') else
                prt('Range (0-'+cstr(maxulb)+')  (255 to disable)');
              nl; prt('New value: '); mpl(3); ini(b);
              if (not badini) then
                case c of
                { 'D':fileptcomp:=b;   }
                  'D':fileptcompbasesize:=b;
                  'E':ulrefund:=b;
                  'F':if ((b>=0) and (b<=maxulb)) or (b=255) then
                        tosysopdir:=b;
                end;
            end;
        'G':validateallfiles:=not validateallfiles;
        'H':begin
              prt('New max k-bytes: '); inu(i);
              if (not badini) then systat.maxintemp:=i;
            end;
        'I':begin
              prt('New min resume k-bytes: '); inu(i);
              if (not badini) then systat.minresume:=i;
            end;
        'J':Begin
              Prt('Enter new Protocol Path: ');
              NL; Mpl(79); Input(s,79);
              if (copy(s,length(s),1)<>'\') and (s<>'') then s:=s+'\';
              NL; print('New Path: "'+s+'"');
              If (wantit) then Systat.ProtocolPath:=s;
             End;
        'K':Begin
              Prt('Enter new Archiver Path: ');
              NL; Mpl(79); Input(s,79);
              if (copy(s,length(s),1)<>'\')  and (s<>'') then s:=s+'\';
              NL; print('New Path: "'+s+'"');
              If (wantit) then Systat.ArchivePath:=s;
             End;
      end;
    end;
  until (done) or (hangup);
  SaveSystat;
end;

end.
