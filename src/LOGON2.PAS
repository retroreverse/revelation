{ÖÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ·
 º ú                        Revelation BBS Systems                          ú º
 º                          ÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍ                            º
 º                                                                            º
 º FileName   : LOGON2.PAS                                                    º
 º Description: General Logon Procedures                                      º
 º Version    : v0.2500                                                       º
 º                                                                            º
 º ú                                                                        ú º
 ÓÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ½}
{$A+,B+,E+,F+,I+,L+,N-,O+,R-,S+,V-}
unit logon2;

interface

uses
  crt,     dos,   overlay, scrlbk, misc2, miscx, cuser, doors,
  archive, menus, tpansi, common, conf;

procedure logon;
procedure logoff;
procedure endday;

implementation

Uses misc3,msg0,msg2;

{ Start the caller session. }
procedure logon;
var ul:text;  { Working text stream }
    vdata:file of vdatar;  { File of vdatar records }
    u:userrec;  { Caller account }
    vd:vdatar;  { Vote data }
    lo:array[1..8] of astr;
    s:astr;
    zz:string[5];
    lng:longint;  { Data length }
    num,lcts,hilc,vna,callsleft,ct,z,qq,rcode,giftpt,i,tempval:integer;  { Entry number, Last call timestamp, Hilc value, Calls still allowed, Process exit status, Bonus points }
    c:char;
    dork,abort,lastinit,giveg:boolean;  { Cancellation requested, Last modem initialization, Giveg flag }

  { Format the day description. }
  procedure day_desc(dat:astr; var gift:boolean);
  var d:astr;
  begin
    d:=copy(date,1,5); gift:=FALSE;
    if (d='01/01') then prfmsg('LOGHOL1','') else
    if (d='07/04') then begin
      prfmsg('LOGHOL2','');
      if systat.givegift then gift:=TRUE;
    end else
    if (d='10/31') then begin
      prfmsg('LOGHOL3','');
      if systat.givegift then gift:=TRUE;
    end else
    if (d='12/24') then prfmsg('LOGHOL4','') else
    if (d='12/25') then begin
      prfmsg('LOGHOL5','');
      if systat.givegift then gift:=TRUE;
    end else
    if (d='07/15') then
      sprompt('|15Happy Birthday |11Gary Gann |09[|14An Author of Revelation|09]') else
    if (d='08/15') then
      sprompt('|15Happy Birthday |11Rick Hadsall |09[|14An Author of Revelation|09]');
  end;

  { Check the caller birthday. }
  function checkbday:boolean;
  var i,j:integer;
  begin
    i:=85;
    repeat
      j:=daynum(copy(thisuser.bday,1,6)+tch(cstr(i)));
      if (daynum(date)>=j) and (daynum(thisuser.laston)<j) then begin
        checkbday:=TRUE;
        exit;
      end;
      inc(i);
    until (i>value(copy(date,7,2)));
    checkbday:=FALSE;
  end;

  { Test whether today differs from the birthday. }
  function bsince:boolean;
  begin
    bsince:=(not (copy(thisuser.bday,1,5)=copy(date,1,5)));
  end;

  { Display birthday information. }
  procedure showbday(s:astr);
  begin
    nofile:=TRUE;
    if (bsince) then printf('bdys'+s);      {* birthday occured SINCE laston *}
    if (nofile) then printf('bday'+s);      {* birthday TODAY *}
  end;

  { Compute time reserved for upcoming events. }
  procedure findchoptime;
  var lng,lng2,lng3:LongInt;  { Data length, Intermediate totals }

    { Calculate time spent online. }
    procedure onlinetime;
    var dt:datetimerec;  { Calendar and clock fields }
        secs:longint;  { Elapsed seconds }
    begin
      secs:=trunc(nsl);
      dt.day:=secs div 86400; secs:=secs-(dt.day*86400);
      dt.hour:=secs div 3600; secs:=secs-(dt.hour*3600);
      dt.min:=secs div 60; secs:=secs-(dt.min*60);
      dt.sec:=secs;
      prfmsg('LOGSEVT',longtim(dt));
    end;

  begin
    if (exteventtime<>0) then
    begin
      lng:=exteventtime;
      if (lng<trunc(nsl/60.0)) then
      begin
        choptime:=(nsl-(lng*60.0))+120.0; onlinetime; exit;
      end;
    end;

    lng:=1; lng2:=trunc(nsl/60);
    if (lng2>180) then lng2:=180;

    while (lng<=lng2) do
    begin
      lng3:=lng*60;
      if (checkevents(lng3)<>0) then
      begin
        choptime:=(nsl-(lng*60.0))+60.0; onlinetime; exit;
      end;
      inc(lng,2);
    end;
  end;

begin
  reset(bf);
  reset(ulf);
  maxboard:=filesize(bf);     {Maximum Board Values, Non Packed}
  maxulb:=filesize(ulf)-1;
  close(bf);
  close(ulf);

  msgconf:=0;     {Later, Set this to either the sysops default conf or the }
  fileconf:=0;    {users last conference.}

  initializeconfs(TRUE,TRUE);

  mbasechange(dork,cstr(systat.emailboard));
  thisuser.incomingmail:=getmsgtotal(thisuser.name,thisuser.realname);


  getdatetime(timeon); mread:=0; extratime:=0.0; freetime:=0.0;
  useron:=TRUE; com_flush_rx; logon1st;
  Assign(LastCallF,Systat.SystemPath+'LASTCALL.DAT');

  {$I-} Reset(LastCallF); {$I+}
  If IOResult<>0 then ReWrite(LastCallF);
  If (Not ThisUser.HideName) then begin
    Seek(LastCallF,FileSize(LastCallF));
    LastCall.UserName:=ThisUser.Name;
    LastCall.BaudRate:=LogResult;
    LastCall.Date:=Date;
    LastCall.TimeOn:=HourMinTime;
    LastCall.TimeOff:=HourMinTime;
    LastCall.TotalTimeOn:='0';
    LastCall.DaysOld:=0;
    LastCall.NodeID:=NodeNumber;
    LastCall.CallerNum:=Systat.CallerNum;
    Write(LastCallF,LastCall);
  End;
  Close(LastCallF);

  If ((not fastlogon) and (not hangup)) then begin
    printf('logon'); nofile:=FALSE; z:=0;
    repeat
      inc(z); printf('logon'+cstr(z));
    until (z=9) or (nofile) or (hangup);

    printf('sl'+cstr(thisuser.sl));
    printf('dsl'+cstr(thisuser.dsl));
    for c:='A' to 'Z' do
      if (c in thisuser.ar) then printf('arlevel'+c);
    printf('user'+cstr(usernum));

    if (checkbday) then
    begin
      showbday(cstr(usernum));
      if nofile then showbday('');
      if nofile then
        if bsince then begin
          varstr:=caps(thisuser.name)+'~'+cstr(ageuser(thisuser.bday))+'~';
          varstr:=varstr+copy(thisuser.bday,1,5)+copy(date,6,3);
          prfmsg('LOGLBD',varstr);
        end else begin
          varstr:=caps(thisuser.name)+'~'+cstr(ageuser(thisuser.bday));
          prfmsg('LOGNBD',varstr);
        end;
    end;

    if (exist('logon.bat')) then begin
      shelldos(process_door('logon.bat @F @L @B @G @T @R'),rcode);
      topscr;
    end;

    day_desc(dat,giveg);
    if (giveg) and (thisuser.laston<>date) then begin
      giftpt:=systat.giftpts; varstr:=caps(systat.sysopname)+'~'+cstr(giftpt);
      prfmsg('LOGGIFT',varstr);
      inc(thisuser.filepoints,giftpt);
    end;

    SysOpStatus;
  end;

  if (not wasguestuser) then begin
    if (thisuser.bday='00/00/00') then begin
      prfmsg('LOGUSR','');
      cstuff(2,1,thisuser); prfmsg('LOGUSRA','');
    end;
    if not thisuser.clsmsg then thisuser.clsmsg:=TRUE;
    if (thisuser.computer='Unknown') then begin
      cstuff(5,1,thisuser);
      prfmsg('LOGUSRA','');
    end;
  end;

  SaveSystat;

  With ThisUser Do Begin
    if ((not fastlogon) and (not hangup)) then begin
      lmsg:=FALSE; vna:=0;
      Assign(vdata,Systat.SystemPath+'VOTING.DAT');

      {$I-} Reset(vdata); {$I+}
      If (IOResult=0) then begin
        for num:=1 to 20 do begin
          seek(vdata,num-1); read(vdata,vd);
          if (vd.numa<>0) then
            if (vote[num]=0) then inc(vna);
        end;
        close(vdata);
        if (vna>0) then begin
          prfmsg('LOGNOTV',cstr(vna));
          if (systat.forcevoting) and (not (rvoting in thisuser.ac)) then begin
            prfmsg('LOGFRCV','');
            while (not empty) do getkey(c);
            pausescr;
            misc1.vote;
          end;
        end;
      end;
      topscr;
    end;
  end;

  FindChopTime;

  with thisuser do begin
    if (smw in ac) then begin rsm; prfmsg('LOGASM',''); end;
    ac:=ac-[smw];
    if ((alert in ac) and (sysop)) then chatcall:=TRUE;
  end;

  fastlogon:=FALSE;
end;

{ End the caller session. }
procedure logoff;
var ddt,dt:datetimerec;  { Calendar and clock fields }
    i,tt,rcode:integer; doorf,oldinfof:file of dooruserrec;  { Transfer time, Process exit status, File of dooruser records }
    oldinfo:dooruserrec;  { Account data for the door }
begin
  if ((useron) and (usernum>0)) then
    if (exist('logoff.bat')) then begin
      shelldos(process_door('logoff.bat @F @L @B @G @T @R'),rcode);
      topscr;
    end;

  If Not KeepCarrier then term_ready(FALSE);

  if ((useron) and (usernum>0)) then
  begin
    purgedir(WorkPath+'1\');
    purgedir(WorkPath+'2\');
    purgedir(WorkPath+'3\');

    slogging:=TRUE;

    if (trapping) then begin
      if (hungup) then begin
        writeln(trapfile);
        writeln(trapfile,'NO CARRIER');
      end;
      close(trapfile); trapping:=FALSE;
    end;

    getdatetime(dt); timediff(ddt,timeon,dt); tt:=trunc((dt2r(ddt)+30)/60);

    thisuser.laston:=systat.lastdate; inc(thisuser.loggedon);

    (* if not logged in, but logged on *)
    if (realsl<>-1) then thisuser.sl:=realsl;
    if (realdsl<>-1) then thisuser.dsl:=realdsl;

    thisuser.illegal:=0; thisuser.ttimeon:=thisuser.ttimeon+tt;
    if (choptime<>0.0) then inc(thisuser.tltoday,trunc(choptime/60.0));
    thisuser.tltoday:=trunc(nsl/60.0);
    thisuser.lastmsg:=board; thisuser.lastfil:=fileboard;

    if (doorlogon) then begin  (* Restore Dummy User Properties 96á3 *)
      assign(oldinfof,start_dir+'\ROLDI'+cstr(nodenumber)+'.SYS');
      reset(oldinfof); read(oldinfof,oldinfo); close(oldinfof);
      assign(doorf,start_dir+'\RDOOR'+cstr(nodenumber)+'.SYS');

      thisuser.name:=oldinfo.name;
      thisuser.realname:=oldinfo.realname;
      thisuser.sl:=oldinfo.sl;
      thisuser.dsl:=oldinfo.dsl;
      thisuser.tltoday:=oldinfo.tltoday;
      if (oldinfo.ansi) then thisuser.ac:=thisuser.ac+[ansi]
      else thisuser.ac:=thisuser.ac-[ansi];
      if (oldinfo.color) then thisuser.ac:=thisuser.ac+[color]
      else thisuser.ac:=thisuser.ac-[color];
      thisuser.filepoints:=oldinfo.filepoints;
      thisuser.accountnote:=oldinfo.accountnote;
      thisuser.sex:=oldinfo.sex;
      thisuser.bday:=oldinfo.bday;

      erase(oldinfof);
      erase(doorf);
    end;

    reset(UserF);
    if ((usernum>=1) and (usernum<=filesize(UserF)-1)) then
      begin seek(UserF,usernum); write(UserF,thisuser); end;
    close(UserF);

    if (spd<>'KB') then inc(systat.todayzlog.active,tt);
    inc(systat.todayzlog.privpost,etoday);
    savesystat;

    for i:=1 to hiubatchv do release(ubatchv[i]); {* release dynamic memory *}
    window(1,1,80,25); clrscr;
    if (hungup) then sl1(#3#7+'ÄÄÄÄÄÄÄ¯ Hung Up ®ÄÄÄÄÄÄÄ');
    sl1(#3#4+'Read: '+#3#3+cstr(mread)+#3#4+' / Time on: '+#3#3+cstr(tt));
  end;

end;

{ Perform end-of-day maintenance. }
procedure endday;
var d,i,tu,fu:integer;
begin
  useron:=FALSE;
  d:=daynum(date);
  if (d<>ldate) then
    if (d-ldate)=1 then inc(ldate)
    else begin
      writeln('Date Corrupted.'); halt(1);
    end;
end;

end.
