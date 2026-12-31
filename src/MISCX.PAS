{ÖÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ·
 º ú                        Revelation BBS Systems                          ú º
 º                          ÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍ                            º
 º                                                                            º
 º FileName   : MISCX.PAS                                                     º
 º Description: Find User, Miscellaneous                                      º
 º Version    : v0.2000                                                       º
 º                                                                            º
 º ú                                                                        ú º
 ÓÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ½}
{$A+,B+,E+,F+,I+,L+,N-,O+,R-,S+,V-}
unit miscx;

interface

uses
  crt, dos, overlay,
  common, mmodem,
  doors,
  misc1;

procedure finduser(var s:astr; var usernum:integer);
procedure dsr(uname:astr);
procedure ssm(dest:integer; s:astr);
procedure isr(uname:astr;usernum:integer);
procedure logon1st;

implementation

uses
  archive,lottery;

{ Look up a caller in the user file. }
procedure finduser(var s:astr; var usernum:integer);
var usr,user:userrec;  { Caller account }
    nn:astr;  { Field being edited }
    i,ii,t:integer;
    ufo:boolean;  { User file was open }
begin
  s:=''; usernum:=0;
  inputl(nn,36);
  if (nn='?') then begin
   exit;
  end;

  while (copy(nn,1,1)=' ') do nn:=copy(nn,2,length(nn)-1);
  while (copy(nn,length(nn),1)=' ') do nn:=copy(nn,1,length(nn)-1);
  while (pos('  ',nn)<>0) do delete(nn,pos('  ',nn),1);

  if ((hangup) or (nn='')) then exit;
  s:=nn;
  usernum:=value(nn);

  if (usernum<>0) then begin
    if (usernum<0) then usernum:=-3     (* illegal negative number entry *)
    else begin
      ufo:=(filerec(UserF).mode<>fmclosed);
      if (not ufo) then reset(UserF);
      if (usernum>filesize(UserF)-1) then begin
        prfmsg('MSCUNKAG','');
        usernum:=0;
      end
      else begin
        seek(UserF,usernum); read(UserF,user);
        if (user.deleted) then begin
          prfmsg('MSCUNKAD','');
          usernum:=0;
        end;
      end;
      if (not ufo) then close(UserF);
    end;
  end
  {End if usernum<>0}
  else begin
    if (nn<>'') then begin
      ufo:=(filerec(UserF).mode<>fmclosed);
      if (not ufo) then reset(UserF);
      ii:=0; t:=1;
      while ((t<=filesize(UserF)-1) and (ii=0)) do begin
        seek(UserF,t);
        read(UserF,usr);
        if (allcaps(nn)=allcaps(usr.name)) and (Not usr.deleted) then begin
         ii:=t;
        end;
        inc(t);
      end;

     if (ii<>0) then usernum:=ii;
    end;

{    if (allcaps(nn)='NEW') then usernum:=-1;}
{*
    if (allcaps(nn)='GUEST') then
      if (systat.guestuser=-1) then
        prfmsg('MSCNOGST','')
      else
        usernum:=-2;
*}
    if (usernum=0) then prfmsg('MSCUNKNO','');
    if (not ufo) then close(UserF);
  end;
end;

{ Send a short message. }
procedure ssm(dest:integer; s:astr);
var u:userrec;  { Caller account }
    x:smr;
    ufo:boolean;  { User file was open }
begin
  {$I-} reset(smf); {$I+}
  if (ioresult<>0) then rewrite(smf);
  seek(smf,filesize(smf));
  x.msg:=s; x.destin:=dest;
  write(smf,x);
  close(smf);

  ufo:=(filerec(UserF).mode<>fmclosed);
  if (not ufo) then reset(UserF);
  if ((dest>=1) and (dest<=filesize(UserF))) then begin
    seek(UserF,dest); read(UserF,u);
    if (not (smw in u.ac)) then begin
      u.ac:=u.ac+[smw];
      seek(UserF,dest); write(UserF,u);
    end;
  end;
  if (not ufo) then close(UserF);
  if (dest=usernum) then thisuser.ac:=thisuser.ac+[smw];
end;


{ Remove a user search record. }
procedure dsr(uname:astr);
begin
 dec(systat.numusers); savesystat;
end;


{ Insert a user search record. }
procedure isr(uname:astr; usernum:integer);
begin
 inc(systat.numusers); savesystat;
end;

{ Handle the first logon. }
procedure logon1st;
var ul:text;  { Stream for LogPath }
    u:userrec;  { Caller account }
    zf:file of zlogrec;  { File of zlog records }
    fil:file of astr;  { File of astr records }
    d1,d2:zlogrec;  { Activity log entry }
    s,s1:astr;
    n,z,c1,num,rcode:integer;  { I/O status, Process exit status }
    c:char;
    abort:boolean;  { Cancellation requested }
    TempLastCallF:File of LastCallRec;  { File of last call records }
    CallCount:Integer;  { Loop index }

begin

  realsl:=thisuser.sl; realdsl:=thisuser.dsl;
  CommandLine('Purging files in TEMP directories 1, 2, and 3 ...');
  purgedir(WorkPath+'1\');
  purgedir(WorkPath+'2\');
  purgedir(WorkPath+'3\');

  If (systat.lastdate<>date) then begin
    prfmsg('MSCCLEAN','');
    commandline('Updating user time left ...');
    reset(UserF);
    for n:=1 to filesize(UserF)-1 do begin
      seek(UserF,n); read(UserF,u);
      with u do begin
        tltoday:=timeallow[sl];
        timebankadd:=0; ontoday:=0;
      end;
      seek(UserF,n); write(UserF,u);
    end;
    close(UserF);

    commandline('Updating ZLOG.DAT ...');
    assign(zf,systat.SystemPath+'zlog.dat');
    {$I-} reset(zf); {$I+}
    if (ioresult<>0) then begin
      rewrite(zf);
      d1.date:='';
      write(zf,d1);
      d1.date:=date;
      write(zf,d1);
    end;

    d1:=systat.todayzlog;
    d1.date:=systat.lastdate;

    for n:=filesize(zf)-1 downto 0 do begin
      seek(zf,n); read(zf,d2);
      seek(zf,n+1); write(zf,d2);
    end;
    seek(zf,0);
    write(zf,d1);
    close(zf);
    systat.lastdate:=date;

    commandline('Updating SysOp Log files ...');

    addbbsmessage(' ',false);
    addbbsmessage(' - System Maintenence Performed!',false);
    addbbsmessage(' ',false);

    assign(ul,LogPath+'sysop'+cstr(systat.backsysoplogs)+'.log');
    {$I-} erase(ul); {$I+} num:=ioresult;

    for n:=systat.backsysoplogs-1 downto 1 do
      if (exist(LogPath+'sysop'+cstr(n)+'.log')) then begin
        assign(ul,LogPath+'sysop'+cstr(n)+'.log');
        rename(ul,LogPath+'sysop'+cstr(n+1)+'.log');
      end;

    d1:=systat.todayzlog;
    sl1('');
    sl1('Total time on........: '+cstr(d1.active));
    sl1('Percent of activity..: '+sqoutsp(ctp(d1.active,1440))+' ('+
                                  cstr(d1.calls)+' calls)');
    sl1('New users............: '+cstr(d1.newusers));
    sl1('Public posts.........: '+cstr(d1.pubpost));
    sl1('Private mail sent....: '+cstr(d1.privpost));
    sl1('Feedback sent........: '+cstr(d1.fback));
    sl1('Critical Errors......: '+cstr(d1.criterr));
    sl1('Downloads today......: '+cstr(d1.downloads)+'-'+cstrl(d1.dk)+'k');
    sl1('Uploads today........: '+cstr(d1.uploads)+'-'+cstrl(d1.uk)+'k');

    close(sysopf);
    rename(sysopf,LogPath+'sysop1.log');

    assign(sysopf,LogPath+'sysop.log');
    rewrite(sysopf); close(sysopf); append(sysopf);
    sl1('');
    sl1(' ____________________________________');
    sl1('/                                    \');
    sl1('\      System Log for '+date+'       /');
    sl1(' \__________________________________/');
    sl1('');
    sl1('');

  Commandline('Updating Last Caller Data...');
  Assign(LastCallF,Systat.SystemPath+'LASTCALL.DAT');
  {$I-} Reset(LastCallF); {$I+}
  If IOResult<>0 then ReWrite(LastCallF);

  Assign(TempLastCallF,Systat.SystemPath+'LASTCALL.!@#');
  ReWrite(TempLastCallF);

  For CallCount := 0 to FileSize(LastCallF) - 1 Do Begin
   Read(LastCallF,LastCall);
   If LastCall.DaysOld<4 then begin
    Inc(LastCall.DaysOld);
    Write(TempLastCallF,LastCall);
   End;
  End;

  Close(LastCallF);
  Close(TempLastCallF);
  Erase(LastCallF);
  Rename(TempLastCallF,Systat.SystemPath+'LASTCALL.DAT');

    systat.todayzlog.date:=date;
    with systat.todayzlog do begin
      for n:=0 to 4 do userbaud[n]:=0;
      active:=0; calls:=0; newusers:=0; pubpost:=0; privpost:=0;
      fback:=0; criterr:=0; uploads:=0; downloads:=0; uk:=0; dk:=0;
    end;

    if systat.lottonight then begin
      commandline('Running The Pick-6!');
      NightLotto;
    end;

    if (exist('daystart.bat')) then
      shelldos(process_door('daystart.bat @F @L @B @G @T @R'),rcode);

    prfmsg('MSCCLDUN','');
    enddayf:=TRUE;
  end;

  if (connectspd<>'KB') then begin
    inc(systat.callernum);
    inc(systat.todayzlog.calls);
  end;

  if (thisuser.slogseperate) then begin
    assign(sysopf1,LogPath+'slog'+cstr(usernum)+'.log');
    {$I-} append(sysopf1); {$I+}
    if (ioresult<>0) then begin
      rewrite(sysopf1);
      append(sysopf1);
      s:=''; s1:='';
      for n:=1 to 26+length(nam) do begin s:=s+'_'; s1:=s1+' '; end;
      writeln(sysopf1,'');
      writeln(sysopf1,'  '+s);
      writeln(sysopf1,'>>'+s1+'<<');
      writeln(sysopf1,'>> SysOp Log for '+nam+': <<');
      writeln(sysopf1,'>>'+s+'<<');
      writeln(sysopf1,'');
    end;
    writeln(sysopf1);
    s:=#3#3'Logon '+#3#5+'['+dat+']'+#3#4+' (';
    if (connectspd<>'KB') then s:=s+logresult+')' else s:=s+'Keyboard)';
    if (systat.stripclog) then s:=stripcolor(s);
    writeln(sysopf1,s);
  end;


  s:=#3#3+cstr(systat.callernum)+#3#4+' -- '+#3#0+nam+#3#4+' -- '+
     #3#3+'Today '+cstr(thisuser.ontoday+1);
  if (trapping) then s:=s+#3#0+'*';
  sl1(s);

end;

end.
