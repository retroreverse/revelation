{ÖÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ·
 º ú                        Revelation BBS Systems                          ú º
 º                          ÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍ                            º
 º                                                                            º
 º FileName   : EXECBAT.PAS                                                   º
 º Description: Execution Of Batch File DOS Commands                          º
 º Version    : v0.1000                                                       º
 º                                                                            º
 º ú                                                                        ú º
 ÓÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ½}
{$A+,B+,E+,F+,I+,L+,N-,O+,R-,S+,V-}
unit execbat;

interface

uses
  crt, dos, overlay,
  common,
  myio;

Var
  sx,sy:integer;  { Saved cursor position }
  wascls,savtw:boolean;  { Screen previously cleared, Saved tw }
  savcurwind:integer;  { Saved text window }

procedure execbatch(var ok:boolean; showit:boolean;
                    bfn,tfn,dir,batline:astr; oklevel:integer);
procedure pexecbatch(showit:boolean; bfn,tfn,dir,batline:astr;
                     var retlevel:integer);
procedure shel(s:astr);
procedure shel1;
procedure shel2;

implementation

{ Run a batch command and collect its exit status. }
procedure execbatch(var ok:boolean;     { result                     }
                    showit:boolean;     { show working on user side  }
                    bfn:astr;           { .BAT filename              }
                    tfn:astr;           { temporary testing file     }
                    dir:astr;           { directory takes place in   }
                    batline:astr;       { .BAT file line to execute  }
                    oklevel:integer);   { DOS errorlevel for success }
var bfp:text;  { Stream for bfn }
    odir,todev:astr;  { Original working directory, Todev text }
    i,rcode:integer;  { Process exit status }
begin
  todev:=' >nul';
  if ((showit) and (incom)) then
    todev:=' >'+modemr.RemoteRedir+' <'+modemr.remoteredir  {iM Test - took out systat.remdevice}
  else
    if (wantout) then todev:=''; {' >con';}

  getdir(0,odir);
  dir:=fexpand(dir);
  while copy(dir,length(dir),1)='\' do dir:=copy(dir,1,length(dir)-1);
  assign(bfp,bfn);
  rewrite(bfp);
  writeln(bfp,'echo off');
  writeln(bfp,chr(exdrv(dir)+64)+':');
  writeln(bfp,'cd '+dir);
  writeln(bfp,batline+todev);
  writeln(bfp,':done');
  writeln(bfp,chr(exdrv(odir)+64)+':');
  writeln(bfp,'cd '+odir);
  writeln(bfp,'exit');
  close(bfp);

  if (wantout) then begin
    tc(15); textbackground(1); clreol; write(batline); clreol;
    tc(7); textbackground(0); writeln;
  end;
{  if (todev=' >con') then todev:='' else todev:=' >nul';}

  shelldos(bfn+todev,rcode);

  chdir(odir);
  {$I-} erase(bfp); {$I+}
  if (oklevel<>-1) then ok:=(rcode=oklevel) else ok:=TRUE;
end;

{ Run a batch command and collect its exit status. }
procedure pexecbatch(showit:boolean;     { show working on user side  }
                     bfn:astr;           { .BAT filename              }
                     tfn:astr;           { UNUSED -----------         }
                     dir:astr;           { directory takes place in   }
                     batline:astr;       { .BAT file line to execute  }
                 var retlevel:integer);  { DOS errorlevel returned    }
var tfp,bfp:text;  { Working text stream, Stream for bfn }
    odir,todev:astr;  { Original working directory, Todev text }
begin

  todev:=' >nul';
  if ((showit) and (incom)) then
    todev:=' >'+modemr.RemoteRedir+' <'+modemr.RemoteRedir  {iM Test}
  else
    if (wantout) then todev:=''; {' >con';}

  getdir(0,odir);
  dir:=fexpand(dir);
  while copy(dir,length(dir),1)='\' do dir:=copy(dir,1,length(dir)-1);
  assign(bfp,bfn);
  rewrite(bfp);
  writeln(bfp,'@ECHO OFF');
  writeln(bfp,chr(exdrv(dir)+64)+':');
  writeln(bfp,'CD '+dir);
  writeln(bfp,batline+todev);
  writeln(bfp,':DONE');
  writeln(bfp,chr(exdrv(odir)+64)+':');
  writeln(bfp,'CD '+odir);
  writeln(bfp,'EXIT');
  close(bfp);

  if (wantout) then begin
    tc(15); textbackground(1); clreol; write(batline); clreol;
    tc(7); textbackground(0); writeln;
  end;
{  if (todev=' >CON') then todev:='' else todev:=' >NUL'; }

  shelldos(bfn+todev,retlevel);

  chdir(odir);
  {$I-} erase(bfp); {$I+}
end;

{ Run a command through the DOS shell. }
procedure shel(s:astr);
begin
  wascls:=FALSE;
  savcurwind:=systat.curwindow;
  if (s<>'') then begin
    wascls:=TRUE;
    sx:=wherex; sy:=wherey;
    SaveScreen(ShellWindow,1,1,80,25);
    clrscr;
    textbackground(1); tc(15); clreol;
    write(s);
    textbackground(0); tc(7); writeln;
  end else
    if (savcurwind<>0) then sclearwindow;
{      if (not systat.istopwindow) then sclearwindow;}
end;

{ Run a command through the DOS shell. }
procedure shel1;
begin
  shel('');
end;

{ Run a command through the DOS shell. }
procedure shel2;
begin
  if (wascls) then begin
    clrscr;
    removewindow(ShellWindow);
    gotoxy(sx,sy);
    topscr;
  end
  else if (savcurwind<>0) then schangewindow(TRUE,savcurwind);
end;

end.
