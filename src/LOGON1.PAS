{ÖÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ·
 º ú                        Revelation BBS Systems                          ú º
 º                          ÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍ                            º
 º                                                                            º
 º FileName   : LOGON1.PAS                                                    º
 º Description: Logon System - Shuttle Systems / Get User / ACS Times         º
 º Version    : v0.2500                                                       º
 º                                                                            º
 º ú                                                                        ú º
 ÓÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ½}
{$A+,B+,E+,F+,I+,L+,N-,O+,R-,S+,V-}
unit logon1;

interface

uses
  crt,   dos,   overlay, scrlbk,  tpansi, logon2, newusers, misc2,
  miscx, cuser, doors,   archive, menus,  menus2, common,   tmpcom, emulate;

function getuser:boolean;

implementation

{ Display the password prompt details. }
Procedure PasswordInfoLine(InStr:string);
Begin
 If Not Systat.LocalPass then CommandLine(InStr);
End;

{ Collect logon credentials. }
procedure getpws(var ok:boolean; var tries:integer);
var phone,pw,s:astr;  { Contact number, Access password }
begin
  ok:=TRUE; echo:=FALSE;
  prfmsg('LOGGETPW','');

  WriteOSE(36);
  PasswordInfoLine('Password - "'+thisuser.pw+'"');
  input(pw,20);

  if (systat.phonepw) then
  begin
    WriteOSE(37);
    PasswordInfoLine('Phone # - "'+thisuser.ph+'"');
    input(phone,4); echo:=TRUE;
  end else
    phone:=(copy(thisuser.ph,9,4));
  echo:=TRUE;

  If ((ThisUser.pw<>pw) or (Copy(ThisUser.ph,9,4)<>Phone)) Then
  Begin
    WriteOSE(40);
    if (not hangup) and (usernum<>0) then begin
      s:=#3#8+'>>'+#3#1+' Illegal Logon Attempt! Tried: '+
         caps(thisuser.name)+' #'+cstr(usernum);
      if (usernum<>1) then
      begin
        s:=s+' PW="'+pw+'"';
        if (systat.phonepw) then s:=s+', PH#="'+phone+'"';
      end;
      sl1(s);
      PauseScr;     {iM Test}
    end;
    inc(thisuser.illegal);
    Reset(UserF);
    seek(UserF,usernum); write(UserF,thisuser);
    Close(UserF);
    inc(tries); if (tries>=systat.maxlogontries) then hangup:=TRUE;
    ok:=FALSE;
  End;

  If ((aacs(systat.spw)) and (ok) and (incom) and (not hangup)) and (Systat.SystemPW<>'') Then
  Begin
    echo:=FALSE;
    WriteOSE(39);
    input(pw,20);
    if (pw<>systat.systempw) then
    begin
      WriteOSE(40);
      sl1(#3#8+'>>'+#3#1+' Illegal System Password'); inc(tries);
      if (tries>=systat.maxlogontries) then hangup:=TRUE;
      ok:=FALSE;
      PauseScr;    {iM Test}
    end;
    echo:=TRUE;
  End;

  If ((ok) and (systat.shuttlelog) and (thisuser.lockedout)) then
  begin
    printf(thisuser.lockedfile);
    sysoplog(#3#9+'['+#3#8+'*'+#3#9+'] '+#3#2+thisuser.name+#3#9+' ÄÄ¯ '+#3#5+
             'ATTEMPT TO ACCESS SYSTEM WHEN LOCKED OUT!'+#3#9+' ®ÄÄ');
    hangup:=TRUE;
  end;
end;

  { Initialize connection data. }
  Procedure SetupConnectInfo;
  Var ModemStr  : String;  { Argument to TxModem }
      Key       : Char;  { Selection key }
      Elapsed   : Real;  { Timer sample }
      EraseLen  : Byte;  { Loop index }

  Begin
    prfmsg('LOGANSC','');
    Delay(2000);
    ModemStr := '[2J[30;40m[6n[0m';
    TxModem(ModemStr);
    For EraseLen := 1 To Length(ModemStr) Do TxModem(^H);

    ModemStr:='';
    Elapsed := Timer;
    Repeat
     While Not Com_Rx_Empty Do ModemStr := ModemStr + Com_Rx;
    Until (Pos('[1;4R',ModemStr) > 0) Or (Pos('[1;15R',ModemStr) > 0) Or (Abs(timer-Elapsed)>5.0);

    With ThisUser Do Begin
     AC := AC - [ANSI];
     AC := AC - [COLOR];
     AC := AC - [AVATAR];

     If (Pos('[1;4R',ModemStr) > 0) Then Begin
      AC := AC + [ANSI];
      AC := AC + [COLOR];
      prfmsg('LOGANSI','');
     End
     Else If (Pos('[1;15R',ModemStr) > 0) Then Begin
      AC := AC + [ANSI];
      AC := AC + [COLOR];
      AC := AC + [AVATAR];
      prfmsg('LOGAVT','');
     End Else Begin
      prfmsg('LOGNONE','');

      ForceOneK:=TRUE;
      OneK(Key,^M'ANV');

      AC := AC + [COLOR];
      AC := AC + [ANSI];
      Case Key Of
       'V':AC := AC + [AVATAR];
       'N':AC := AC - [COLOR];
      End;
     End;

    End;
  End;

  { Check login permission. }
  Function SystemAccess:boolean;
  Begin
   SystemAccess:=FALSE;
   Case CurrentSystem of
    1:If aacs(Systat.System1Security) then SystemAccess:=TRUE;
    2:If aacs(Systat.System2Security) then SystemAccess:=TRUE;
    3:If aacs(Systat.System3Security) then SystemAccess:=TRUE;
   End;
  End;

{ Handle the pre-login menu. }
procedure doshuttle;
var TempPassword,s,cmd,pw,newmenucmd:astr;  { Saved systat.System1pw, Command text, Access password, Pending menu command }
    tries,i,nocsave:integer;  { Attempt count, Saved command count }
    gotname,noneedname,ok,cmdnothid,cmdexists:boolean;  { Caller supplied a name, Skip name prompt, Operation succeeded, Command visible to caller, Matching command present }
    c:char;
begin

  If (not localioonly) and (not loginlocal) then SetupConnectInfo
  Else begin
   thisuser.ac:=thisuser.ac+[ansi];
   thisuser.ac:=thisuser.ac+[color];
  End;

  with thisuser do ac:=ac-[avatar];

  prfmsg('LOGPSHT','');
  printf('preshutl');

  Last_Menu := 'MATRIX.MNU';
  If (Exist(Systat.MenuPath+'MATRIX1.MNU')) Then Begin
   Repeat
    i:=random(10);
    if (i=0) then Last_Menu:=+'MATRIX.MNU'
    else Last_Menu:='MATRIX'+cstr(i)+'.MNU';
   Until (exist(Systat.MenuPath+Last_Menu));
  End;

  curmenu:=systat.menupath+last_menu; readin;
  validlogin:=FALSE; gotname:=FALSE; tries:=0;
  chelplevel:=2;

  repeat
    tshuttlelogon:=0;
    mainmenuhandle(cmd);

    if ((not gotname) and (cmd<>'')) then
    begin
      noneedname:=TRUE; i:=0;
      repeat
        fcmd(cmd,i,noc,cmdexists,cmdnothid);
        if (i<>0) then
          if (cmdr^[i].cmdkeys<>'OP') and (cmdr^[i].cmdkeys<>'O1') and
             (cmdr^[i].cmdkeys<>'O2') and (cmdr^[i].cmdkeys[1]<>'H') and
             (cmdr^[i].cmdkeys<>'-L') and
             (cmdr^[i].cmdkeys<>'-F') and (cmdr^[i].cmdkeys<>'-/') and
             (cmdr^[i].cmdkeys<>'-\') and (cmdr^[i].cmdkeys<>'-$') and
             (cmdr^[i].cmdkeys<>'-O') and (cmdr^[i].cmdkeys<>'FD')
             then noneedname:=FALSE;
      until (i=0);

      if (not noneedname) then
      begin
        WriteOSE(35);
        finduser(s,usernum);
        if (usernum>=1) then begin
          reset(UserF); seek(UserF,usernum); read(UserF,thisuser);
          Close(UserF);
          getpws(ok,tries);
          gotname:=ok;
          prfmsg('LOGFNAM','');
          if (gotname) then
          begin
            readinmacros; useron:=TRUE;
            schangewindow(TRUE,systat.curwindow);
            commandline('');
            sysoplog('Logged on to Shuttle Menu as '+thisuser.name);
            If (thisuser.IncomingMail<>0) then begin
             WriteOSE(15); nl;
            end;
          end;
        end
        else begin WriteOSE(20); PauseScr; end;
      end;
    end;

    if (gotname) or (noneedname) then begin
      newmenucmd:='';
      repeat domenuexec(cmd,newmenucmd) until (newmenucmd='');
      Case CurrentSystem of
       1:TempPassword:=systat.System1pw;
       2:TempPassword:=systat.System2pw;
       3:TempPassword:=systat.System3pw;
       Else TempPassword:='';
      End;
      case tshuttlelogon of
        1:if (TempPassword='') then validlogin:=TRUE
          else begin
            echo:=FALSE;
            WriteOSE(16);
            PasswordInfoLine('System '+cstr(CurrentSystem)+' Password - "'+TempPassword+'"');
            input(pw,20);
            echo:=TRUE;
            if (pw=TempPassword) then validlogin:=TRUE
            else begin
              sl1(#3#8+'>>'+#3#1+' Illegal Shuttle Logon password: "'+pw+'"');

               WriteOSE(40);
               PauseScr;     {iM Test}
               inc(tries);
            end;
          end;
        2:if (gotname) then WriteOSE(17) else begin
            newuserinit('');
            newuser;
            if (usernum>0) and (not hangup) then begin
              gotname:=TRUE; useron:=TRUE; logon1st;
            end;
          end;
        3:if ((thisuser.sl>systat.newsl) or (thisuser.dsl>systat.newdsl))
               and SystemAccess then begin
            sysoplog('Found Out The Shuttle Password For System '+cstr(CurrentSystem)+'.'); nl;
            WriteOSE(18);
            PauseScr;   {iM Test}
          end else begin
             sysoplog('Tried To Find Out Shuttle Password For System '+cstr(CurrentSystem)+' - was not validated.');
             WriteOSE(19);
             PauseScr;   {iM Test}
          end;
      end;
    end;

    if (tries=systat.maxlogontries) then hangup:=TRUE;

  until (validlogin) or (hangup);
end;

{ Load the access settings for logon. }
procedure getacsuser(eventnum:integer; acsreq:astr);
var user:userrec;  { Caller account }
    r:real;
    s,pw:astr;  { Access password }
    cp,un,i:integer;  { Account number }
    c:char;

  { Erase the preceding character. }
  procedure dobackspace;
  begin
    dec(cp);
    outkey(^H); outkey(' '); outkey(^H);
  end;

begin
  printf('acsea'+cstr(eventnum));
  if (nofile) then prfmsg('LOGACSEA','');
  prfmsg('LOGAEC',date+'~'+time);
  checkhangup;
  if (hangup) then exit;
  r:=timer; s:=''; cp:=1; echo:=TRUE;
  repeat
    checkhangup;
    c:=inkey;
    if (c<>#0) then
      case c of
        ^H:if (cp>1) then dobackspace;
        ^X:while (cp<>1) do dobackspace;
        #32..#255:
           if (cp<=36) then begin
             c:=upcase(c);
             outkey(c);
             s[cp]:=c; inc(cp);
           end;
      end;
    if (timer-r>20.0) then hangup:=TRUE;
  until ((c=^M) or (hangup));
  s[0]:=chr(cp-1);
  if (not hangup) then begin
    nl; nl;
    un:=value(s);
    if (un<>0) then begin
      reset(UserF);
      if (un>filesize(UserF)-1) then un:=0
      else begin
        seek(UserF,un);
        read(UserF,user);
      end;
      close(UserF);
    end else begin
      un:=0; i:=1;
      Reset(UserF);
      while ((i<=filesize(UserF)-1) and (un=0)) do begin
        seek(UserF,i); read(UserF,user);
        if (s=user.name) then un:=i;
        inc(i);
      end;
      if (un>filesize(UserF)-1) then un:=0;
      If (un<>0) then begin
        seek(UserF,un); read(UserF,user);
      end;
      Close(UserF);
    end;
    if (un<>0) then usernum:=un;
    if ((user.deleted) or (not aacs1(user,usernum,acsreq))) then un:=0;
    if (un=0) then begin
      prfmsg('LOGINVA','');
      printf('acseb'+cstr(eventnum));
      if (nofile) then prfmsg('LOGAECF','');
      hangup:=TRUE;
    end else begin
      prfmsg('LOGAECA','');
      echo:=FALSE; input(pw,20);
      if (pw<>user.pw) then begin
        prfmsg('LOGINVPW','');
        printf('acseb'+cstr(eventnum));
        if (nofile) then prfmsg('LOGAECF','');
        hangup:=TRUE;
      end else
        prfmsg('LOGOKPW','');
      echo:=TRUE;
    end;
  end;
end;

{ Identify the connecting caller. }
function getuser:boolean;
var lockpw,pw,s,phone,newusername,acsreq:astr;  { Field being edited, Access password, Contact number, Name for the new account, Required access expression }
    lng:longint;  { Data length }
    tries,i,ttimes,z,zz,eventnum:integer;  { Attempt count, Selected event }
    done,nu,ok,toomuch,wantnewuser,acsuser:boolean;  { Loop control, cancellation and selection state }
    SystemCheck:char;  { System access result }
    oldinfof,doorf:file of dooruserrec;  { File of dooruser records }
    oldinfo,door:dooruserrec;  { Account data for the door }

begin
  CurrentSystem:=1;
  wasnewuser:=FALSE; wasguestuser:=FALSE;
  thisuser.tltoday:=15;  { allow user 15 minutes to log on >MAX< }
  extratime:=0.0; freetime:=0.0; choptime:=0.0;
  with thisuser do begin
    usernum:=-1;
    name:='NO USER'; realname:='Not entered yet';
    sl:=0; dsl:=0; ar:=[];
    ac:=[onekey,pause,novice,color]; ac:=ac+systat.newac;
    linelen:=80; pagelen:=25;
  end;
  getdatetime(timeon);
  mread:=0; extratime:=0.0; freetime:=0.0;
  realsl:=-1; realdsl:=-1;
  newusername:='';

  sl1('');
  s:=#3#3+'Logon '+#3#5+'['+dat+']'+#3#4+' (';
  if (connectspd<>'KB') then s:=s+logresult+')' else s:=s+'Keyboard)';

  if (connectspd='KB') and (systat.scrollbacksize>0) then begin
    okscrollback:=true;
    getmem(scrlpt,65520);
    getmem(scrlatpt,65520);
    initializescrlback;
  end;
  {Turn ScrollBack Buffer On}

  sl1(s);
  wantnewuser:=FALSE;
  macok:=FALSE; nu:=FALSE;
  echo:=TRUE;
  pw:='';

  If (Systat.Lock9600) and (Value(ConnectSpd)<9600) and (Value(ConnectSpd)>0) Then Begin
    If ((Systat.blowtime<>0) or (Systat.bhitime<>0)) and (Not Hangup) Then
      If (Not InTime(Timer,Systat.blowtime,Systat.bhitime)) Then Begin
        printf('NOBAUDH');
        If (NoFile) Then Begin
          varstr:=tch(cstr(systat.blowtime div 60))+':'+tch(cstr(systat.blowtime mod 60));
          varstr:=varstr+'~'+tch(cstr(systat.bhitime div 60))+':'+tch(cstr(systat.bhitime mod 60));
          prfmsg('LOGNBH',varstr);
        end;
        prfmsg('LOGCTIM',HourMinTime);

        If (systat.LockoutPW<>'') Then Begin
          prfmsg('LOGLOPW','');
          Input(lockpw,19);

          If AllCaps(lockpw)=AllCaps(Systat.LockoutPW) then begin
          setc(12);
          prfmsg('LOGLOPWG','');
          sl1(#3#5'*** Lockout Password Check Successfully Completed');
        End Else begin
          SetC(12);
          prfmsg('LOGLOPWB','');
          sl1(#3#5'*** Entered Incorrect Lockout Password - "'+lockpw+'"');
          Hangup:=TRUE;
          delay(1000);
        End;
      End Else Begin
        Hangup:=TRUE;
        Delay(4000);
      End;
    End;

    If Not Hangup Then Begin
      printf('YESBAUDH');
      if (nofile) then begin
        varstr:=tch(cstr(systat.blowtime div 60))+':'+tch(cstr(systat.blowtime mod 60));
        varstr:=varstr+'~'+tch(cstr(systat.bhitime div 60))+':'+tch(cstr(systat.bhitime mod 60));
        prfmsg('LOGLBH',varstr);
      end;
    end;
  end;

  acsuser:=FALSE;
  for i:=0 to numevents do
    with events[i]^ do
      if ((etype='A') and (active) and
          { 95á10 .................................................................  }
          ( (systat.multiline and checkeventnode(i,nodes)) or (not systat.multiline) )
          and (checkeventtime(i,0))) then begin
        acsuser:=TRUE;
        acsreq:=events[i]^.execdata;
        eventnum:=i;
      end;

  if (acsuser) then getacsuser(eventnum,acsreq);
  if ((systat.shuttlelog) and (not fastlogon) and (not doorlogon) and (not hangup)) then doshuttle;
  {nl;} (* pver went here *)
  If (not wantnewuser) and (not fastlogon) and (not doorlogon) then printf('welcome');
  ttimes:=0; tries:=0; s:='';
  repeat
    repeat
      if ((fastlogon) and (Systat.AutoSysOpFastLogon) and (not(doorlogon))) then usernum:=1
      else if (doorlogon) then usernum:=systat.doorlogonusernum
      else begin
       if (not wantnewuser) then begin
         prfmsg('LOGLNOT',''); prfmsg('LOGLPMT','');
       end;
       if (systat.shuttlelog) and (wantnewuser) then begin
         s:='';
         usernum:=-1;
       end else finduser(s,usernum);

       if (not hangup) then begin
         newusername:='';
         if (usernum=0) then
           if (s<>'') then begin
             prfmsg('LOGNAMNF','');
             {95á12 -- changed <> to = below.. to allow NO SHUTTLE, and new users}
             if systat.newuserpw='' then begin
               prfmsg('LOGOANAP','');
               if pynq(getmsg('LOGOANA','')) then usernum:=-1;
               newusername:=s;
             end;
           end else begin
             inc(ttimes);
             if (ttimes>systat.maxlogontries) then hangup:=TRUE;
           end;
       end;
     end;
    until ((usernum<>0) or (hangup));
    ok:=TRUE; done:=FALSE;
    if (not hangup) then
(*
      case usernum of
       -1:begin
            newuserinit(newusername);
            nu:=TRUE;
            done:=TRUE; ok:=FALSE;
          end;
                 *)
      if usernum=-1 then begin
        newuserinit(newusername);
        nu:=TRUE; done:=TRUE; ok:=FALSE;
      end
      else begin
        Reset(UserF);
        Seek(UserF,usernum);
        Read(UserF,thisuser);
        Close(UserF);

        If ((Fastlogon) and (Systat.AutoSysOpFastLogon)) then ok:=TRUE
        else if (doorlogon) then ok:=TRUE
        else begin
          echo:=FALSE;
          if (not systat.localpass) then begin
            if (not useron) then begin
              useron:=TRUE;
              schangewindow(TRUE,systat.curwindow);
            end else
              schangewindow(FALSE,systat.curwindow);
            PasswordInfoLine('Password - "'+thisuser.pw+'"');
            useron:=FALSE;
          end;
          getpws(ok,tries)
        end;

        if (ok) then begin done:=TRUE; readinmacros; end
          else begin useron:=TRUE; sclearwindow; useron:=FALSE; end;

(*    end; *)
    end;
  until ((done) or (hangup));
  if ((thisuser.lockedout) and (not hangup)) then begin
    printf(thisuser.lockedfile);
    sysoplog(#3#9+'['+#3#8+'*'+#3#9+'] '+#3#2+thisuser.name+#3#0+' ÄÄ¯ '+#3#5+
             'ATTEMPT TO ACCESS SYSTEM WHEN LOCKED OUT'+#3#9+' ®ÄÄ');
    hangup:=TRUE;
  end;
  if ((not nu) and (not hangup)) then
  begin
    toomuch:=FALSE;
    if (thisuser.laston<>date) then begin
      thisuser.ontoday:=0;
      thisuser.tltoday:=timeallow[thisuser.sl];
    end;
    if (((rlogon in thisuser.ac) or (callallow[thisuser.sl]=1)) and
       (thisuser.ontoday>=1) and (thisuser.laston=date)) then begin
      printf('2manycal');
      if (nofile) then prfmsg('LOGONEC','');
      toomuch:=TRUE;
    end else
      if ((thisuser.ontoday>=callallow[thisuser.sl]) and
          (thisuser.laston=date)) then begin
        printf('2manycal');
        if (nofile) then
          prfmsg('LOGONLY',cstr(callallow[thisuser.sl]));
        toomuch:=TRUE;
      end else
        if ((thisuser.tltoday<=0) and (thisuser.laston=date)) then begin
          printf('notlefta');
          if (nofile) then
            prfmsg('LOGONLYM',cstr(timeallow[thisuser.sl]));
          toomuch:=TRUE;
          if (thisuser.timebank>0) then begin
            prfmsg('LOGYHTB',cstrl(thisuser.timebank));
            dyny:=TRUE;
            if pynq(getmsg('LOGWFTB','')) then begin
              prfmsg('LOGWHMM',''); inu(zz); lng:=zz;
              if (lng>0) then begin
                if (lng>thisuser.timebank) then lng:=thisuser.timebank;
                dec(thisuser.timebankadd,lng);
                if (thisuser.timebankadd<0) then thisuser.timebankadd:=0;
                dec(thisuser.timebank,lng);
                inc(thisuser.tltoday,lng);
                varstr:=cstr(thisuser.timebank)+'~'+cstr(trunc(nsl) div 60);
                prfmsg('LOGACTS',varstr);
                sysoplog('TimeBank: No time left at logon, withdrew '+cstrl(lng)+' minutes.');
              end;
            end;
            if (nsl>=0) then toomuch:=FALSE else prfmsg('LOGHANG','');
          end;
        end;
    if (toomuch) then
    begin
      sl1(#3#7+' [*] '+#3#1+thisuser.name+' #'+cstr(usernum)+' Tried Logging On More Than Allowed.');
      hangup:=TRUE;
    end;
    if (tries=systat.maxlogontries) then hangup:=TRUE;
    if (not hangup) then inc(thisuser.ontoday);
  end;
  checkit:=FALSE;
  if ((usernum>0) and (not hangup)) then
  begin
    getuser:=nu;
    useron:=TRUE;
    schangewindow(not cwindowon,systat.curwindow);
    commandline('- Successful Logon -');
    useron:=FALSE;
    inittrapfile;

    If (FastLogon) then begin
     prfmsg('LOGWSYS','');
     Onek(SystemCheck,'123'^M);
     CurrentSystem:=value(SystemCheck);
    End;

    If (DoorLogon) then begin    {Door Login Routines 96á3}
      commandline('- Processing Door Logon User Information -');
      prfmsg('COMWAIT','');
      assign(doorf,start_dir+'\RDOOR'+cstr(nodenumber)+'.SYS');
      {$I-} reset(doorf); {$I+}
      if (ioresult<>0) then begin
        sysoplog('ERROR: RDOOR'+cstr(nodenumber)+'.SYS Vanished! Hanging Up Door User');
        hangup:=true;
      end else begin
        assign(oldinfof,start_dir+'\ROLDI'+cstr(nodenumber)+'.SYS');
        rewrite(oldinfof);
        oldinfo.name:=thisuser.name; {Save Original Specs For Reset Later}
        oldinfo.realname:=thisuser.realname;
        oldinfo.sl:=thisuser.sl;
        oldinfo.dsl:=thisuser.dsl;
        oldinfo.tltoday:=thisuser.tltoday;
        oldinfo.ansi:=(ansi in thisuser.ac);
        oldinfo.color:=(color in thisuser.ac);
        oldinfo.filepoints:=thisuser.filepoints;
        oldinfo.accountnote:=thisuser.accountnote;
        oldinfo.sex:=thisuser.sex;
        oldinfo.bday:=thisuser.bday;
        rewrite(oldinfof); write(oldinfof,oldinfo); close(oldinfof);

        read(doorf,door); close(doorf);
        thisuser.name:=door.name;
        thisuser.realname:=door.realname;
        thisuser.sl:=door.sl;
        thisuser.dsl:=door.dsl;
        thisuser.tltoday:=door.tltoday;
        if (door.ansi) then thisuser.ac:=thisuser.ac+[ansi]
        else thisuser.ac:=thisuser.ac-[ansi];
        if (door.color) then thisuser.ac:=thisuser.ac+[color]
        else thisuser.ac:=thisuser.ac-[color];
        thisuser.filepoints:=door.filepoints;
        thisuser.accountnote:=door.accountnote;
        thisuser.sex:=door.sex;
        thisuser.bday:=door.bday;
      end;
    end;

    If (CurrentSystem<1) or (CurrentSystem>3) then CurrentSystem:=1;
    If (Not Registered(FALSE)) then Halt;  {Registration Check}
  end;
  if (hangup) then getuser:=FALSE;
end;

End.
