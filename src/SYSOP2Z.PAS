{ÖÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ·
 º ú                        Revelation BBS Systems                          ú º
 º                          ÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍ                            º
 º                                                                            º
 º FileName   : SYSOP2Z.PAS                                                   º
 º Description: Color Configuration                                           º
 º Version    : v0.1500                                                       º
 º                                                                            º
 º ú                                                                        ú º
 ÓÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ½}
{$A+,B+,E+,F+,I+,L+,N-,O+,R-,S+,V-}
unit sysop2z;

interface

uses
  crt, dos, overlay,
  cuser,
  common;

procedure pocolors;

implementation

{ Configure display colors. }
procedure pocolors;
var tmp,u:userrec;  { Caller account }
    c:char;
    done,col:boolean;  { Loop exit flag, Result of color }
    cnt,i:integer;  { Number of entries }
    thecolor:byte;  { Selected color attribute }
begin
  {$I-} reset(UserF); {$I+}
  seek(UserF,0); read(UserF,u);
  if (filerec(userf).mode<>fmclosed) then close(userf);
  col:=color in u.ac;
  done:=FALSE;
  repeat
    cls;
    sprint(#3#5+'Default color editor:');
    nl;
    print('!. Rescan Colors');
    print('A. Edit Multiple colors');
    print('B. Edit B&W colors');
    nl;
    prt('Enter selection [!,A,B]: ');
    onek(c,'QAB!');
    if c='Q' then done:=TRUE else if (c='A') or (c='B') then begin
      if c='A' then u.ac:=u.ac+[color] else u.ac:=u.ac-[color];
      cstuff(21,3,u);
    end else if (c='!') then begin
      nl;
      sprompt(#3#3+'Re-Scanning Entire User File...');

      {Scans in colors for current user}
      for cnt:=0 to 9 do begin
       thecolor:=u.cols[TRUE][cnt];
       thisuser.cols[TRUE][cnt]:=thecolor;
      end;
      {Scans in colors for the whole of user file}
      {$I-} reset(userf); {$I+}
      for i:=1 to filesize(UserF)-1 do begin
        seek(UserF,i);
        read(UserF,tmp);
        seek(UserF,i);
        for cnt:=0 to 9 do begin
          thecolor:=u.cols[TRUE][cnt];
          tmp.cols[TRUE][cnt]:=thecolor;
        end;
        write(UserF,tmp);
      end;
      if (filerec(userf).mode<>fmclosed) then close(userf);
      sprompt('Done!');
    end;
  until (done) or (hangup);
  if col then u.ac:=u.ac+[color] else u.ac:=u.ac-[color];
  {$I-} reset(UserF); {$I+}
  seek(UserF,0); write(UserF,u);
  if (filerec(userf).mode<>fmclosed) then close(userf);
end;

end.
