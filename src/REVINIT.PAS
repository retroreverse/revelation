{ÖÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ·
 º ú                        Revelation BBS Systems                          ú º
 º                          ÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍ                            º
 º                                                                            º
 º FileName   : REVINIT.PAS                                                   º
 º Description: Revelation Initialization Procedures                          º
 º Version    : v0.2000                                                       º
 º                                                                            º
 º ú                                                                        ú º
 ÓÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ½}
{$A+,B+,E+,F+,I+,L+,N-,O+,R-,S+,V-}
Unit RevInit;

Interface

Uses crt, dos, overlay, myio, common, File0;

procedure InitParameters;
procedure initp1;
procedure init;

implementation

const
  openedyet:boolean=FALSE;



{ Process startup parameters. }
Procedure InitParameters;
Var
 ParamVal:Word;  { Command line option value }
 i:Integer;
 WorkStr:String;  { Result of ParamStr }
 Param:Char;  { Command line option }
Begin
 exteventtime:=0;
 answerbaud:=0; quitafterdone:=FALSE; returna:=FALSE; nightly:=FALSE;
 localioonly:=FALSE;

 NodeNumber:=-1;
 LogResult:='';
 For i:=1 to ParamCount do begin
  WorkStr:=ParamStr(i);
  If (Length(WorkStr)>=2) and ((WorkStr[1]='/') or (WorkStr[1]='-')) then begin
   Param:=UpCase(WorkStr[2]);
   Delete(WorkStr,1,2);
   ParamVal:=Value(WorkStr);
   Case Param of
    'N':If (ParamVal>=0) and (ParamVal<=9) then NodeNumber:=ParamVal;
    'B':If (ParamVal>0) then begin
         LogResult:=WorkStr;
         AnswerBaud:=ParamVal;
        End;
    'K':localioonly:=TRUE;

{    'N':nightly:=TRUE;}
    'D':if exist(start_dir+'\RDOOR'+cstr(nodenumber)+'.SYS') then doorlogon:=TRUE;
    'P':packbasesonly:=TRUE;
    'Q':quitafterdone:=TRUE;
    'X':exteventtime:=ParamVal;

   End;
  End;
 End;

(* quitafterdone := true; *) (* WHY ARE WE HERE *)
End;

(*
    'E':if (length(paramstr(a))>=4) then begin
         d:=allcaps(paramstr(a));
         case d[3] of
          'E':exiterrors:=value(copy(d,4,length(d)-3));
          'N':exitnormal:=value(copy(d,4,length(d)-3));
         end;
        end;
*)

{ Initialize startup settings. }
procedure initp1;
var

    f:ulfrec;  { File directory entry }
    filv:text;  { Working text stream }
    evf:file of eventrec;  { File of event records }
    (*fstringf:file of fstringrec;*)
    NetworkF:File of NetworkRec;  { File of network records }
    fp:file;  { Working binary file }
    wind:windowrec;  { Saved text window }
    v:verbrec;  { Extended file description }
    sx,sy,numread,count,i,UserTotal:integer;  { Saved cursor position, Bytes or records read, Number of entries, Account count }
    npatch,bad:boolean;  { Patch option }
    xt:file of protrec;  { File of prot records }
    s,y,z:astr;
    doorf:file of dooruserrec;  { File of dooruser records }
    door:dooruserrec;  { Account data for the door }

  { Open the startup message file. }
  procedure openwmsgs;
  begin
    openedyet:=TRUE;
    setwindow(wind,6,15,75,23,15,1,7); clrscr;
    sx:=1; sy:=1;
  end;

  { Write startup messages. }
  procedure wmsgs(s:astr);
  var x,y:integer;
  begin
    x:=wherex; y:=wherey;
    if (not openedyet) then openwmsgs;
    textbackground(1); textcolor(15);
    window(8,16,73,22);
    gotoxy(sx,sy); writeln(s); sx:=wherex; sy:=wherey;
    window(1,1,80,25); gotoxy(x,y);
  end;

  { Read startup messages. }
  procedure inmsgs(sh:astr; var s:astr; len:integer);
  var x,y:integer;
  begin
    x:=wherex; y:=wherey;
    wmsgs(sh);
    textbackground(1); textcolor(15);
    window(8,16,73,22);
    gotoxy(sx,sy);
    infielde(s,len);
    window(1,1,80,25); gotoxy(x,y);
  end;

  { Check that the directory exists. }
  function existdir(fn:astr):boolean;
  var srec:searchrec;  { DOS directory search result }
  begin
    while (fn[length(fn)]='\') do fn:=copy(fn,1,length(fn)-1);
    findfirst(fexpand(sqoutsp(fn)),anyfile,srec);
    existdir:=(doserror=0) and (srec.attr and directory=directory);
  end;
    
  { Stop the operation and report the error. }
  procedure abend(s:astr);
  begin
    wmsgs('*'+s+'*  --  Aborting');
    window(1,1,80,25); gotoxy(1,24); delay(3000);
    halt(exiterrors);
  end;

  { Check configured directories for invalid paths. }
  procedure findbadpaths;
  var s,s1,s2:astr;
      i:integer;
  begin
    infield_out_fgrd:=15;
    infield_out_bkgd:=1;
    infield_inp_fgrd:=0;
    infield_inp_bkgd:=7;

    with systat do
      For i:=1 to 4 do Begin
       Case I Of
        1:s1:='SYSTEM';
        2:s1:='TEXT';
        3:s1:='MSGS';
        4:s1:='MENUS';
       End;
       Case I Of
        1:s:=SystemPath;
        2:s:=TextPath;
        3:s:=MsgPath;
        4:s:=MenuPath;
       End;
        if (not existdir(s)) then begin
          cursoron(TRUE);
          wmsgs('');
          wmsgs('');
          wmsgs(s1+' path is currently "'+s+'"');
          wmsgs('This path is bad or missing.');
          repeat
            wmsgs('');
            s2:=s; inmsgs('New '+s1+' path: ',s2,60); s2:=allcaps(sqoutsp(s2));
            if (s=s2) or (s2='') then abend('Illegal pathname error')
            else begin
              if (s2<>'') then
                if (copy(s2,length(s2),1)<>'\') then s2:=s2+'\';
              if (existdir(s2)) then
                case i of
                 1:SystemPath:=s2;
                 2:TextPath:=s2;
                 3:MsgPath:=s2;
                 4:MenuPath:=s2;
                end
              else begin
                wmsgs('');
                wmsgs('That path does not exist!');
              end;
            end;
          until (existdir(s2));
          cursoron(FALSE);
        end;


      End;
  end;

begin
  getmem(fconfpk,2*maxuboards); {Allocate 64k Heap Space to File Base Packing}
  getmem(mconfpk,2*maxboards); {Allocate 64k Heap Space to Message Base Packing}
  new(cmdr);  {Allocate Heap Space for MENU Commands  95á8}

  wantout:=TRUE;
  ldate:=daynum(date);
  ch:=FALSE; lil:=0; thisuser.pagelen:=20; buf:=''; chatcall:=FALSE;
  spd:=''; CrOff := FALSE;
  ll:=''; chatr:=''; textcolor(0);
  cursoron(FALSE); textcolor(0);

  LogPath:=Start_Dir+'\LOG\';
  WorkPath:=Start_Dir+'\WORK\';

  If Not ExistDir(LogPath) Then {$I-} MkDir(BSlash(FALSE,LogPath)); {$I+}
  If Not ExistDir(WorkPath) Then {$I-} MkDir(BSlash(FALSE,WorkPath)); {$I+}
  For I:=1 to 3 Do
   If Not ExistDir(WorkPath+cstr(i)) Then {$I-} MkDir(WorkPath+cstr(i)); {$I+}

  if (exist(LogPath+AllCaps(SoftwareFileName)+'.ERR')) then begin
    assign(filv,LogPath+AllCaps(SoftwareFileName)+'.ERR');
    erase(filv);
    wmsgs('*** Critical error during last BBS execution! ***');
    wmsgs('> Updating '+AllCaps(SoftwareFileName)+'.DAT <');
    inc(systat.todayzlog.criterr);
    savesystat;
    wascriterr:=TRUE;
  end;

  findbadpaths;

  LoadLimits;

  assign(fp,'MSGTMP');
  {$I-} reset(fp); {$I+}
  if (ioresult=0) then begin close(fp); erase(fp); end;

  assign(fp,'MSGINF');
  {$I-} reset(fp); {$I+}
  if (ioresult=0) then begin close(fp); erase(fp); end;

  SaveSystat;

  If (NodeNumber<1) Then Begin
    If Exist(Start_Dir+'\MODEM.DAT') then Assign(ModemF,Start_Dir+'\MODEM.DAT')
      Else Assign(ModemF,Systat.SystemPath+'MODEM.DAT');
  End Else Begin
    Y:=Start_Dir+'\MODEM'+cstr(NodeNumber)+'.DAT';
    Z:=Systat.SystemPath+'\MODEM'+cstr(NodeNumber)+'.DAT';
    If ((Exist(Y)) Or (Exist(Z))) Then Begin
      If Exist(Y) Then Assign(ModemF,Y) Else Assign(ModemF,Z);
    End Else Begin
      Assign(ModemF,Systat.SystemPath+'MODEM.DAT');
      Reset(ModemF); Read(ModemF,ModemR); Close(ModemF);
      Assign(ModemF,Systat.SystemPath+'MODEM'+cstr(NodeNumber)+'.DAT');
      ReWrite(ModemF); Write(ModemF,ModemR); Close(ModemF);
    End;
  End;

  Reset(ModemF);
  Read(ModemF,ModemR);
  Close(ModemF);

  assign(sysopf,LogPath+'sysop.log');
  {$I-} append(sysopf); {$I+}
  if (ioresult<>0) then begin
    wmsgs('Bad or missing SYSOP.LOG - creating...');
    rewrite(sysopf);
    writeln(sysopf);
  end;

  assign(sysopf1,LogPath+'slogxxxx.log');


  first_time:=TRUE;
  sl1(#3#7+'---------------> '+#3#5+'System booted on '+dat+#3#7+' <---------------');

(*  assign(fstringf,systat.SystemPath+'string.dat');
  reset(fstringf); read(fstringf,fstring); close(fstringf); *)

  assign(NetworkF,systat.SystemPath+'NETWORK.DAT');
  {$I-} reset(NetworkF); {$I+}
  if (ioresult<>0) then begin
    wmsgs('Bad or missing NETWORK.DAT - creating...');
    rewrite(NetworkF);
    with Network do begin
     For i:=1 to 50 do Origin[i]:=#0;
     origin:=copy(stripcolor(systat.bbsname),1,50);
     netmailpath:='';
     echomailpath:='';
     nodelistpath:='';

     nholduser:=TRUE;
     nhold:=FALSE;
     ncrash:=TRUE;
     nkill:=TRUE;
    End;
    write(NetworkF,Network);
  end
  else read(NetworkF,Network);
  close(NetworkF);

  Assign(UserF,Systat.SystemPath+'USER.LST');
  Reset(UserF);
  UserTotal:=0;
  For i:=1 to FileSize(UserF)-1 do begin
   Seek(UserF,i);
   Read(UserF,thisuser);
   If Not ThisUser.Deleted then Inc(UserTotal);
  End;
  if (systat.numusers<>UserTotal) then begin
    wmsgs('System User Count does not match USER.LST...re-calibrating.');
    systat.numusers:=UserTotal;
    wmsgs('Users found: '+cstr(UserTotal));
    savesystat;
  end;
  if (filesize(UserF)>1) then begin
    seek(UserF,1);
    read(UserF,thisuser);
  end else
    thisuser.slogseperate:=FALSE;
  close(UserF);

  assign(verbf,systat.SystemPath+'verbose.dat');
  {$I-} reset(verbf); {$I+}
  if (ioresult<>0) then rewrite(verbf);
  close(verbf); reset(verbf);
  {$I-} seek(verbf,0); read(verbf,v); {$I+}
  if (ioresult<>0) then begin
    wmsgs('Bad or missing VERBOSE.DAT - creating...');
    rewrite(verbf);
    v.descr[1]:='';
    write(verbf,v);
  end;
  close(verbf);

  If (NodeNumber<1) Then Begin
    If Exist(Start_Dir+'\PROTOCOL.DAT') then Assign(XF,Start_Dir+'\PROTOCOL.DAT')
      Else Assign(XF,Systat.SystemPath+'PROTOCOL.DAT');
  End Else Begin
    Y:=Start_Dir+'\PROT'+cstr(NodeNumber)+'.DAT';
    Z:=Systat.SystemPath+'\PROT'+cstr(NodeNumber)+'.DAT';
    If ((Exist(Y)) Or (Exist(Z))) Then Begin
      If Exist(Y) Then Assign(XF,Y) Else Assign(XF,Z);
    End Else Begin
      Assign(XF,Systat.SystemPath+'PROTOCOL.DAT');
      Assign(XT,Systat.SystemPath+'PROT'+cstr(NodeNumber)+'.DAT');
      Reset(XF); ReWrite(XT);
      While Not EOF(XF) Do Begin
        Read(XF,Protocol); Write(XT,Protocol);
      End;
      Close(XF); Close(XT);
      Assign(XF,Systat.SystemPath+'PROT'+cstr(NodeNumber)+'.DAT');
    End;
  End;

  Reset(XF); Close(XF);

  If (DoorLogon) then Begin         { Rev As A Door Check 96á3 }
    If Not Exist(Start_Dir+'\RDOOR'+cstr(nodenumber)+'.SYS') Then Begin
      wmsgs('Missing RDOOR'+cstr(nodenumber)+'.SYS - Running Revelation In Normal Mode...');
      doorlogon:=false;
    end else begin
      assign(doorf,start_dir+'\RDOOR'+cstr(nodenumber)+'.SYS');
      {$I-} reset(doorf); {$I+}
      if (ioresult=0) then begin
        bad:=FALSE;
        read(doorf,door);
        if (bad) then begin
          wmsgs('Invalid RDOOR'+cstr(nodenumber)+'.SYS - Running Revelation In Normal Mode...');
          doorlogon:=false;
        end;
      end else begin
        wmsgs('Missing RDOOR'+cstr(nodenumber)+'.SYS - Running Revelation In Normal Mode...');
        doorlogon:=false;
      end;
    end;
  end;


(*  assign(xf,systat.SystemPath+'protocol.dat');
  reset(xf); close(xf); *)

  new(events[0]);
  with events[0]^ do begin
    active:=nightly;
    description:='Nightly Events';
    etype:='D';
    execdata:='night.bat';
    busytime:=15;
    exectime:=240;  {* 4:00am *}
    busyduring:=TRUE;
    duration:=1;
    execdays:=127;  {* SMTWTFS *}
    monthly:=FALSE;
    nodes:=0;
  end;
  assign(fp,systat.SystemPath+'events.dat');
  assign(evf,systat.SystemPath+'events.dat');
  {$I-} reset(fp,1); {$I+}
  if (ioresult<>0) then begin
    wmsgs('Bad or missing EVENTS.DAT - creating...');
    rewrite(evf); numevents:=1; new(events[1]);
    with events[1]^ do begin
      active:=FALSE;
      description:='A NEW Event';
      etype:='D';
      execdata:='EVENT.BAT';
      busytime:=5;
      exectime:=0;
      busyduring:=TRUE;
      duration:=1;
      execdays:=0;
      monthly:=FALSE;
      nodes:=0;
    end;
    write(evf,events[1]^);
  end else begin
    numevents:=0;
    npatch:=FALSE;
    repeat
      inc(numevents);
      new(events[numevents]);           (* DEFINE DYNAMIC MEMORY! *)
      blockread(fp,events[numevents]^,sizeof(eventrec),numread);
      if ((numread<>sizeof(eventrec)) and (numread<>0)) then npatch:=TRUE;
    until (numread<>sizeof(eventrec)) or (eof(fp));
  end;
  close(fp);
  if (npatch) then begin
    wmsgs('Errors in EVENTS.DAT - patching...');
    rewrite(evf);
    for i:=1 to numevents do write(evf,events[i]^);
    close(evf);
  end;

  Assign(fp,Systat.SystemPath+'BOARDS.DAT');
  Assign(bf,Systat.SystemPath+'BOARDS.DAT');
  Reset(fp,1); numboards:=0;
  npatch:=FALSE;
  repeat
    inc(numboards);
    blockread(fp,memboard,sizeof(boardrec),numread);
    if ((numread<>sizeof(boardrec)) and (numread<>0)) then npatch:=TRUE;
  until (numread<>sizeof(boardrec)) or (eof(fp));
  close(fp);
  if (npatch) then
    wmsgs(^G'Errors in BOARDS.DAT - run FIX for BOARDS.DAT...'^G);

  assign(fp,systat.SystemPath+'uploads.dat');
  assign(ulf,systat.SystemPath+'uploads.dat');
  reset(fp,1); maxulb:=-1;
  npatch:=FALSE;
  repeat
    inc(maxulb);
    blockread(fp,memuboard,sizeof(ulrec),numread);
    if maxulb=0 then begin
      {Initialize ULFF}
      if (fbdirdlpath in memuboard.fbstat) then
        assign(ulff,memuboard.dlpath+memuboard.filename+'.DIR')
      else
        assign(ulff,systat.SystemPath+memuboard.filename+'.DIR');
      {$I-} reset(ulff); {$I+}
      if IOResult<>0 then begin
        rewrite(ulff);
        f.blocks:=0;
        write(ulff,f);
      end;
      if (filerec(ulff).mode<>fmclosed) then close(ulff);
    end;
    if ((numread<>sizeof(ulrec)) and (numread<>0)) then npatch:=TRUE;
  until (numread<>sizeof(ulrec)) or (eof(fp));
  close(fp);
  if (npatch) then
    wmsgs(^G'Errors in UPLOADS.DAT - run FIX for UPLOADS.DAT...'^G);

  assign(smf,systat.SystemPath+'shortmsg.dat');

  cfo:=FALSE;

  reset(bf);
  reset(ulf);
  maxboard:=filesize(bf);     {Maximum Board Values, Non Packed}
  maxulb:=filesize(ulf)-1;
  close(bf);
  close(ulf);


  if (openedyet) then removewindow(wind);
  textbackground(0); textcolor(7); clrscr;
end;

{ Initialize the system. }
procedure init;
var rcode:integer;  { Process exit status }
    s:string[30];
begin
  if (daynum(date)=0) then begin
    clrscr;
    writeln('Please set the date & time, it is required for operation.');
    halt(exiterrors);
  end;

  hangup:=FALSE; incom:=FALSE; outcom:=FALSE;
  echo:=TRUE; doneday:=FALSE;
  checkbreak:=FALSE;
  slogging:=TRUE; trapping:=FALSE;
  readingmail:=FALSE; inmsgfileopen:=FALSE;
  beepend:=FALSE;
  wascriterr:=FALSE;
  checksnow:=systat.cgasnow;
  directvideo:=not systat.usebios;

  initp1;

  iport;

  TextBackGround(0); TextColor(7); TextAttr := 7;

  While Not Registered(FALSE) Do  {* Loads Registration *}
  Begin
   WriteLn;
   Write('System Name ['+Systat.BBSName+']: ');
   ReadLn(s);  If s<>'' Then Systat.BBSName:=s;

   Write('SysOp  Name ['+Systat.SysOpName+']: ');
   ReadLn(s);  If s<>'' Then Systat.SysOpName:=s;

   Write('Registration Code: ');
   ReadLn(s);  If s<>'' Then Systat.RegCode:=s;
   SaveSystat;
  End;

  If (RegNodes<1) and (NodeNumber>=0) then begin
   TextColor(7);
   WriteLn;
   WriteLn('This copy of '+softwarename+' is not registered for MultiNode Use.');
   WriteLn(softwarename+' MultiNode supports up to 9 nodes, with an interactive');
   WriteLn('"Node Page" and "Who''s OnLine" system...register today!'^G^G);
   Halt;
  End;

  If (NodeNumber>RegNodes) then begin
   TextColor(7);
   WriteLn;
   WriteLn('This copy of '+softwarename+' is only registered for '+cstr(RegNodes)+' Nodes.');
   WriteLn(softwarename+' MultiNode supports up to 9 nodes, with an interactive');
   WriteLn('"Node Page" and "Who''s OnLine" system...register today!'^G^G);
   Halt;
  End;


{  if (exist('bbsstart.bat')) then shelldos(FALSE,'bbsstart.bat',rcode);}

end;

end.
