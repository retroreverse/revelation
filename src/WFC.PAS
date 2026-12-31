{ÖÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ·
 º ú                        Revelation BBS Systems                          ú º
 º                          ÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍ                            º
 º                                                                            º
 º FileName   : WFC.PAS                                                       º
 º Description: FrontDoor Style Wait-For-Caller System                        º
 º Version    : v0.2000                                                       º
 º                                                                            º
 º ú                                                                        ú º
 ÓÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ½}

{$A+,B+,E+,F+,I+,L+,N-,O+,R-,S+,V-}
Unit Wfc;

Interface

Uses Dos,Crt,Overlay,Myio,Common,TmpCom,MModem,

  sysop1,
  sysop2,
  sysop4, sysop6,
  sysop7, sysop8, {sysop8a,} sysop9, sysop10, sysop11,
  file0, file1, file2, file5, file6,
  file7, file8, file9, file10, file11, file12,
  archive,

  misc1, misc2, misc3, miscX,

  cuser, doors,

  msg1, msg2, conf,

  menus2,
  logon1, logon2, newusers, UEdit, Unc;


Procedure InitializeVars;
Procedure HangupPhoneLine;
Procedure WaitForCall(HangupFirst:boolean);

Implementation

Var
 Exiting,blankmenunow:boolean;  { Loop exit flag, Request screen blanking }
 lastkeypress:datetimerec;  { Time of last keypress }
 Done:Boolean;  {For TopBar}
 dump:integer;  { Discarded result }

Const
 Selections:Array[1..5] of Byte=(1,1,1,1,1);

{ Send a modem command. }
Function SendToModem(CommandString:string):boolean;
Var
 i:integer;
 InChar:char;  { Input character }
 modemecho:boolean;  { Modem echoes commands }
 workstring:string;  { Result of CommandString }

Begin
 WorkString:=CommandString;
 ModemEcho:=false;
 SendToModem:=TRUE;  InChar:=#0;
 Com_Flush_Rx;
 if WorkString[length(WorkString)]='|' then delete(WorkString,length(WorkString),1);
 For i:=1 to length(WorkString) Do
	Begin
		If WorkString[i]='~' then delay(500)
		else if WorkString[i]='|' then begin
			TxModem(^M);
			com_flush_rx;
		end
		else Begin
			TxModem(WorkString[i]);
			if ( (not com_rx_empty) and (i<>Length(WorkString)) ) then modemecho:=True;
			if modemecho then begin
				InChar:=Com_Rx;
				If InChar<>WorkString[i] then SendToModem:=FALSE;
			end;
		end;
		InChar:=#0;
	End;

	TxModem(^M);

	If modemecho then begin
		InChar:=Com_Rx;
		If InChar<>^M then SendToModem:=FALSE;
	end;

End;  {End Function SendToModem}

{ Disconnect the modem. }
Function HangupLine:boolean;
Var
 Success:boolean;  { Operation succeeded }
 Tries:integer;  { Attempt count }
 InChar:char;  { Input character }
 ResultReturn:string;  { Modem response }
 ETime:real;  { Elapsed time }

 { Control the modem's data terminal ready signal. }
 Procedure DoDTR;
 Begin
  Com_Lower_DTR;
  Delay(700);
  Com_Raise_DTR;
 End;

Begin
 If LocalIOOnly then begin
	HangupLine:=TRUE;
	Exit;
 End;
 Tries:=0;
 If Com_Carrier then DoDTR;
 While (Tries<4) and (Com_Carrier) Do
	Begin
	 Inc(Tries);
	 If Copy(AllCaps(Modemr.HANGUP),1,3)='DTR' then DoDTR
	 Else Begin
		Success:=FALSE;
		If Modemr.HANGUP<>'' then Success:=SendToModem(Modemr.HANGUP);
		If Success then Begin
		 Success:=FALSE;
		 InChar:=#0;
		 ResultReturn:='';
		 ETime:=timer;
		 Repeat
		 If (not com_rx_empty) then InChar:=Com_Rx;
			If InChar<>#0 then begin
			 ResultReturn:=ResultReturn+InChar;  InChar:=#0;
			 If Pos(Modemr.OK,ResultReturn)<>0 then Success:=TRUE;
			end;
		 Until (Success) or (Abs(timer-ETime)>5);
    End;
   End;
  End;
  Com_Flush_Rx;
  HangupLine:=Not Com_Carrier;
End;  {End Function HangupLine}


{ Initialize waiting screen state. }
Procedure InitializeVars;
Var
 Macrf:File of MacroRec;  { File of macro records }
 i:integer;
Begin
  loginlocal:=FALSE;
  etoday:=0; ptoday:=0; chatt:=0; shutupchatcall:=FALSE;
  contlist:=FALSE; badfpath:=FALSE;
  cwindowon:=FALSE;
  telluserevent:=0;
  fastlogon:=FALSE;
  fileboard:=1; board:=1;
  readuboard:=-1; readboard:=-1;
  inwfcmenu:=TRUE;
  lmsg:=FALSE; wantfilename:=FALSE;
  nopfile:=FALSE; doitt:=FALSE; enddayf:=FALSE;
{  close(sysopf); append(sysopf);}
  reading_a_msg:=FALSE;
  mailread:=FALSE; smread:=FALSE; checkit:=FALSE;
  outcom:=FALSE; useron:=FALSE; ll:=''; chatr:=''; buf:='';
  hangup:=FALSE; usernum:=1; chatcall:=FALSE; hungup:=FALSE;
	textbackground(0); clrscr; pap:=0;
  Reset(UserF);
  if (filesize(UserF)>1) then begin
    seek(UserF,1); read(UserF,thisuser);
    usernum:=1;
    readinmacros;
  end else begin
    with thisuser do begin
      linelen:=80; pagelen:=25;
      ac:=[onekey,pause,novice,ansi,color];
      ac:=ac-[avatar];
    end;
  end;
  Close(UserF);
End;  {End Procedure InitializeVars}


{ Disconnect the modem. }
Procedure HangupPhoneLine;
Var
 Temp:boolean;
Begin
 Temp:=HangupLine;
End;


{ Service the console while waiting for a call. }
Procedure WaitForCall(HangupFirst:boolean);

 { Sound the terminal bell. }
 Procedure DoBeep;
 Begin
  Sound(100);
  Delay(50);
  NoSound;
 End;

 { Send the modem initialization sequence. }
 Function InitModem(Var ResultReturn:string):boolean;
 Var
  Success:boolean;  { Operation succeeded }
  ETime:real;  { Elapsed time }
  InChar:char;  { Input character }
 Begin
  ResultReturn:='';
  ETime:=Timer;
  Com_Flush_Rx;
  Com_Flush_Tx;
  Success:=SendToModem(Modemr.INIT);
  If Success then Begin
	 Success:=FALSE;
	 InChar:=#0;
	 Repeat
		If (not com_rx_empty) then InChar:=Com_Rx;
		If InChar<>#0 then begin
		 ResultReturn:=ResultReturn+InChar;  InChar:=#0;
		 If Pos(Modemr.OK,ResultReturn)<>0 then Success:=TRUE;
		end;
	 Until (Success) or (Abs(Timer-ETime)>5);
	End;
	Com_Flush_Rx;
	InitModem:=Success;
 End;

 { Send the modem initialization sequence. }
 Procedure DoInitModem;
 Var
	ModemResult:string;  { Argument to InitModem }
	Success:boolean;  { Operation succeeded }
	Tries:integer;  { Attempt count }
 Begin
	If LocalIOOnly then Exit;
	For Tries:=1 to 3 do begin
	 AddBBSMessage(' Initializing Modem',TRUE);
	 Success:=InitModem(ModemResult);
	 AddModemMessage(ModemResult);
	 If Success then {begin AddModemMessage(ModemResult);} Tries:=3;{ End;}
	End;
	If Pos(Modemr.ERROR,ModemResult)<>0 then AddBBSMessage(' Unable to Initialize Modem!',TRUE)
		else If Not Success then AddBBSMessage(' Modem not responding...Code #3',TRUE)
	Else AddBBSMessage(' Waiting for a call or event',TRUE);
 End;


 { Take the line off hook. }
 Function TakeLineOffhook:boolean;
 Var
	Success:boolean;  { Operation succeeded }
	InChar:char;  { Input character }
  ResultReturn:string;  { Modem response }
  ETime:real;  { Elapsed time }

 Begin
  If LocalIOOnly then begin
   TakeLineOffHook:=TRUE;
   Exit;
  End;
  Success:=HangupLine;
  If Success then begin
   Success:=SendToModem(Modemr.OFFHOOK);
    If Success then Begin
     Success:=FALSE;
     InChar:=#0;
     ResultReturn:='';
     ETime:=timer;
     Repeat
      If (not com_rx_empty) then InChar:=Com_Rx;
       If InChar<>#0 then begin
        ResultReturn:=ResultReturn+InChar;  InChar:=#0;
        If Pos(Modemr.OK,ResultReturn)<>0 then Success:=TRUE;
       end;
     Until (Success) or (Abs(timer-ETime)>15);
     If Success then AddModemMessage(ResultReturn);
    End;
    Com_Flush_Rx;
    TakeLineOffhook:=Success;
  End;
 End;  {End Function TakeLineOffhook}

 { Take the modem off hook. }
 Procedure DoOffHook;
 Begin
  If Not LocalIOOnly then begin
   If TakeLineOffHook then AddBBSMessage(' Line Off Hook',TRUE)
   Else AddBBSMessage(' Error Taking Line off hook',TRUE);
  End
  Else AddBBSMessage(' Modem Port Blocked (Local IO Specified)',TRUE);
 End;

  { Process the modem response. }
  Procedure ProcessLogResult(var res:string);  {Undefined}
  Var
   tmp:string;
  Begin
   While pos(^M,res)<>0 do delete(res,pos(^M,res),1);
   While pos(^J,res)<>0 do delete(res,pos(^J,res),1);

   If pos('CONNECT ',res)<>0 then tmp:=copy(res,pos('CONNECT ',res)+8,Length(res)-8)
   Else If Pos('00',res)>0 then tmp:=copy(res,1,pos('00',res)+1)
   Else tmp:='';

   if pos('NONE',res)<>0 then tmp:=tmp+'/NONE';
{   if pos('ARQ',res)<>0 then tmp:=tmp+'/ARQ';}
   if pos('HST',res)<>0 then tmp:=tmp+'/HST';
   if (pos('V32',res)<>0) and (pos('V32BIS',res)<>0) then tmp:=tmp+'/V32B'
   else if (pos('V32',res)<>0) then tmp:=tmp+'/V32';
   if (pos('V42',res)<>0) and (pos('V42BIS',res)<>0) then tmp:=tmp+'/V42B'
   else if (pos('V42',res)<>0) then tmp:=tmp+'/V42';
   res:=tmp;
  End;


 { Answer the incoming call. }
 Function AnswerPhone:boolean;
 Var
  Success,AnswerAbort:boolean;  { Operation succeeded, Answer cancelled }
  Result:string;  { Operation result }
  c,InChar:char;  { Input character }
  ETime:real;  { Elapsed time }

  { Decode a modem result code. }
  Procedure getresultcode(rs:astr);
  Begin
     If pos(Modemr.CONNECT_300,rs)<>0 then ConnectSpd:='300'
     Else If pos(Modemr.CONNECT_1200,rs)<>0 then ConnectSpd:='1200'
     Else If pos(Modemr.CONNECT_2400,rs)<>0 then ConnectSpd:='2400'
     Else If pos(Modemr.CONNECT_4800,rs)<>0 then ConnectSpd:='4800'
     Else If pos(Modemr.CONNECT_9600,rs)<>0 then ConnectSpd:='9600'
     Else If pos(Modemr.CONNECT_14400,rs)<>0 then ConnectSpd:='14400'
     Else If pos(Modemr.CONNECT_19200,rs)<>0 then ConnectSpd:='19200'
     Else If pos(Modemr.CONNECT_38400,rs)<>0 then ConnectSpd:='38400'
     Else if pos(Modemr.NO_CARRIER,rs)<>0 then begin
      AnswerAbort:=TRUE;
      AddModemMessage('NO CARRIER');
     End;
  End;


 Begin
  AnswerAbort:=FALSE;  Result:='';
  spd:='KB';  connectspd:=spd;  Success:=FALSE;  ETime:=timer;
  AddBBSMessage(' Answering Phone',TRUE);

  Success:=SendToModem(Modemr.ANSWER);
  If Not Success then begin
   AnswerPhone:=FALSE;
   AddBBSMessage(' Error Answering Line...Code #1',TRUE);
   Exit;
  end;
  Success:=FALSE;

  Repeat
   If KeyPressed then Begin
     c:=ReadKey;
     If KeyPressed then begin
       c:=ReadKey;
       If c=#45 then begin
         AddBBSMessage(' Hangup Requested [Initializing Modem]',TRUE);
         AnswerAbort:=TRUE;
       End;
     End;
   End;

   If (not com_rx_empty) then Begin
    InChar:=Com_Rx;
    Result:=Result+InChar;
    If InChar=^M then begin
     getresultcode(Result);
    End;
   End;
   If ConnectSpd<>'KB' then Begin
    Success:=TRUE;
    If Pos('ARQ',Result)<>0 then SpdArq:=TRUE
    Else SpdArq:=FALSE;
    LogResult:=Result;
    AddModemMessage('CONNECT '+ConnectSpd);
   End;

  Until (Success) or (AnswerAbort) or (Abs(timer-ETime)>30);

  If AnswerAbort then If Not HangupLine then AddBBSMessage(' Modem not Responding...Code #2',TRUE);
  AnswerPhone:=Success;
 End;  {End Function AnswerPhone}


 { Paint the waiting screen background. }
 Procedure DisplayBackGround;
 Type
  ScreenType=Array[0..3999] of Byte;
 Var
  ScreenAddr:ScreenType Absolute $B800:$0000;  { Video memory address }
 {$I ON}
 Begin
  Uncrunch(ON,ScreenAddr[ (1*2) + (1*160) -162],ON_LENGTH);
 End;


 { Refresh the upper status line. }
 Procedure TopInfoLine;

  { Fade the display. }
  procedure dofade(what:string; num:integer);
  var i,j,k:integer;

    { Select a display color. }
    procedure color;
    begin
      case i of
        0:textcolor(0);
        1:textcolor(1);
        2:textcolor(9);
        3:textcolor(3);
        4:textcolor(11);
        5:textcolor(15);
     end;
   end;

  begin
    i:=0; k:=length(what);
    for i:=0 to 5 do begin
      color; write(what); for j:=1 to k do write(''); delay(200);
    end;
    textcolor(num); write(what);
  end;

 Begin
  TextBackGround(0); TextColor(11);
  GotoXY(1,1);  ClrEol;  GotoXY(1,1);
  dofade(SoftwareName+SoftwareInfo+' v'+Ver+Verstatus,11);
{  Write(SoftwareName+SoftwareInfo+' v'+Ver+VerStatus); }
 End;

 { Check for scheduled events that are due. }
 Procedure CheckWFCEvents;
 Var
  RCode,EventCount:Integer;  { Process exit status, Scheduled event count }
  SysOpFO:Boolean;  { Sysop file open }

  { Write the event schedule. }
  Procedure WriteSchedule(WriteStr:String);
  Begin
   TextBackGround(0);
   TextColor(12);
   GotoXY(10,6);
   Write(WriteStr+Ins(14,WriteStr));
  End;

 Begin
  WriteSchedule('None');
  IF CheckEvents(0)<>0 THEN
   FOR EventCount:=1 TO NumEvents DO
    BEGIN
     IF CheckPreEventTime(EventCount,0) THEN
      BEGIN
       DoOffHook;
       AddBBSMessage(' Preparing for Event at '+copy(ctim(events[EventCount]^.exectime),4,5)+':00',TRUE);
       WriteSchedule(cstr(EventCount)+' @ '+copy(ctim(events[EventCount]^.exectime),4,5)+':00');
      END;
     IF CheckEventTime(EventCount,0) THEN
      WITH Events[EventCount]^ DO
       BEGIN
        DoInitModem;
        If BusyDuring Then DoOffHook;
        ClrScr;
        Write('<<< '+copy(ctim(exectime),4,5)+':00 >>> - Event: ');
        WriteLn('"'+description+'"');
        sl1(''); sl1('[> Ran Event "'+description+'" on '+date+' '+time);

        CASE EType OF
         'D':BEGIN
              sysopfo:=(textrec(sysopf).mode<>fmclosed);
              if (sysopfo) then close(sysopf);
              cursoron(TRUE);
              shelldos(ExecData,rcode);
              cursoron(FALSE);
              if (sysopfo) then append(sysopf);
              sl1('[> Returned from "'+description+'" on '+date+' at '+time);
(*
              ClrScr;
              DrawWFCMenu;
*)
             END;
         'E':BEGIN
              DoneDay:=TRUE;
              Elevel:=Value(ExecData);
             END;

         'P':BEGIN
(*
              PackAllBases;
              DoInitModem;
*)
             END;
        END;

       END;
    END;
 End;


 { Draw the waiting screen. }
 Procedure DrawWfcScreen;
 Var
  wfcimagef:file of WindowRec;  { File of window records }
  wfcwindow:^windowrec;  { Record for wfcwindow }
  dfr,fdt1,fdt2:longint;  { Date comparison fields }
  ww:boolean;
  i:Integer;

  { Format the date. }
  function datene(fn,dn:astr):boolean;
  var f:file;  { Input binary file }
  begin
    datene:=TRUE;
    if (exist(systat.TextPath+fn)) then fn:=systat.TextPath+fn else
      if (exist(systat.SystemPath+fn)) then fn:=systat.SystemPath+fn else
        exit;
    assign(f,fn); {$I-} reset(f); {$I+} if (ioresult<>0) then exit;
    getftime(f,fdt1);
    close(f);
    assign(f,dn); {$I-} reset(f); {$I+} if (ioresult<>0) then exit;
    getftime(f,fdt2);
    close(f);
    datene:=(fdt1<>fdt2);
  end;

 Begin

(*  ScanMail; *)

  Window(1,1,80,25);
  CursorOn(FALSE);

  If (not blankmenunow) then begin
    ww:=WantOut;
    WantOut:=TRUE;

    if (datene('sysfunc.ans',systat.SystemPath+'sysfunc.dat')) then begin
     New(WfcWindow);
     clrscr; printf('sysfunc.ans');
     if (nofile) then writeln('NONE AVAILABLE --- SYSFUNC.ANS NOT FOUND');
     savescreen(wfcwindow^,1,1,80,25);
     assign(wfcimagef,systat.SystemPath+'sysfunc.dat');
     rewrite(wfcimagef); write(wfcimagef,wfcwindow^);
     setftime(wfcimagef,fdt1); close(wfcimagef);
     clrscr;
     Dispose(WfcWindow);
    end;

    WantOut:=ww;

    ClrScr;
     displaybackground;

      TextColor(12);
      With systat.todayzlog do begin
(*
        gotoxy(35,20); write(cstr(downloads)+'-'+cstr(dk)+'k');
        gotoxy(35,21); write(cstr(uploads)+'-'+cstr(uk)+'k');
*)
       GotoXY(37,5);
       Write(active/14.4:1:1,'%');

       GotoXY(36,6);
       Write(cstr(calls));

       For i:=3 to 6 do
        Begin
         dfr:=freek(i);
         If dfr=freek(0) then
          Begin
           If (dfr<systat.minspaceforupload) then tc(28);
           If (dfr<systat.minspaceforpost) then tc(31);
          End;
         GotoXY(68,i);
         TC(3); write(Chr(64+i)+': '); tc(12); write(cstrl(dfr)+'k');
{         Write(Chr(64+i)+': '+cstrl(dfr)+'k'); }
       End;
      End;

      TextColor(12);
      GotoXY(33,3);
      If (nomail in thisuser.ac) then Write('Closed!')
      Else If (ThisUser.IncomingMail=0) then Write('None')
      Else Write(cstr(ThisUser.IncomingMail));

(*

    if (sysopon) then begin
      if (doneafternext) then begin tc(30); write('*D*'); tc(3); end
        else write('   ');
      if (not blankmenunow) then begin

      End;

{Below - looks like Screen Blanker }
{      if (sk=30) and (systat.localsec) then closemenu;}
    End;

*)
     rewritebbsmessages;
     rewritemodemmessages;

   Window(1,1,80,25);
   TopInfoLine;
  End;
 End;

  { Run the waiting screen batch command. }
  procedure wfcbat(i:integer);
  var wind:^windowrec;  { Saved text window }
      s:string;
      t:real;
      xx,yy,z,ret:integer;  { Return code }
  begin
    xx:=wherex; yy:=wherey; z:=textattr;
    getdir(0,s);
    chdir(start_dir);
    New(Wind);
    savescreen(wind^,1,1,80,25);
    t:=timer;
    shelldos('WFCBAT'+chr(i+48),ret);
    getdatetime(tim);
    com_flush_rx;
    freetime:=freetime+timer-t;
    removewindow(wind^);
    Dispose(Wind);
    chdir(s);
    gotoxy(xx,yy); textattr:=z;
  end;

 { Check the line before local use. }
 Procedure CheckOffHook;
 Begin
   If Systat.OffHookLocalLogon then DoOffHook;
 End;

 { Start fast local logon. }
 Procedure Alt_F;  {Fast Local Logon}
 Begin
  CheckOffHook;
  LoginLocal:=TRUE;
  Exiting:=TRUE;
  FastLogon:=TRUE;
  Done:=TRUE;
 End;

 { Start local logon. }
 Procedure Alt_Y;  {Local Logon}
 Begin
  CheckOffHook;
  LoginLocal:=TRUE;
  Exiting:=TRUE;
  Done:=TRUE;
 End;

 { Leave the BBS from the console. }
 Procedure Alt_Q;  {Quit}
 Begin
  CheckOffHook;
  AddBBSMessage(' > User Break',TRUE);
  elevel:=exitnormal;
  hangup:=TRUE;
  doneday:=TRUE;
  Done:=TRUE;
 End;

 { Open a DOS shell from the console. }
 Procedure Alt_Z;  {Shell to DOS}
 Begin
  CheckOffHook;
  AddBBSMessage(' Shelled to DOS',TRUE);
  CursorOn(TRUE);
  SysopShell(FALSE);
  CursorOn(FALSE);
  AddBBSMessage(' Returned from DOS Shell',TRUE);
  DoInitModem;
 End;

 { Show system statistics. }
 Procedure StatInfo;
 Var
  x:Byte;
  DateTimeStr:String;  { Formatted timestamp }
 Begin
  DateTimeStr:=' '+Date+'   '+Time;

  For x:=60 to 60+Length(DateTimeStr)-1 do begin
   Mem[vidseg:(160*(0)+2*(x-1))]:=Ord(DateTimeStr[x-59]);
   If InTopBar then Mem[vidseg:(160*(0)+2*(x-1))+1]:=113
   Else Mem[vidseg:(160*(0)+2*(x-1))+1]:=1;
  End;

 End;


 { Dispatch an extended key. }
 Function ExtendedKeyCheck(Var ExtKey:Char):Boolean;
 Var
  SaveDir:string;  { Current directory }
  Ret:Integer;  { Return code }
  ShellScreenSave:^WindowRec;  { Argument to SaveScreen }

 Begin

  ExtendedKeyCheck:=FALSE;
  If Keypressed then begin
   Extkey:=Readkey;
   If Keypressed then begin
    Extkey:=Readkey;
    ExtendedKeyCheck:=TRUE;
    Case Extkey of
     #59..#68:Begin
               Window(1,1,80,25);
               GetDir(0,SaveDir);
               If exist(SaveDir+'\FKEY'+cstr(Ord(Extkey)-58)+'.BAT') then begin
                CheckOffHook;
                AddBBSMessage(' > Executing Function Key F'+cstr(Ord(Extkey)-58),TRUE);
								New(ShellScreenSave);
								SaveScreen(ShellScreenSave^,1,1,80,25);
								ClrScr;
								CursorOn(TRUE);
								ShellDOS('FKEY'+cstr(Ord(Extkey)-58)+'.BAT',ret);
								ChDir(SaveDir);
								CursorOn(FALSE);
								RemoveWindow(ShellScreenSave^);
								Dispose(ShellScreenSave);
								DoInitModem;
							 End
							 Else begin
								AddBBSMessage(' ? File FKEY'+cstr(Ord(Extkey)-58)+'.BAT not found',TRUE);
								AddBBSMessage(' Waiting for a call or event',TRUE);
							 End;
							End;
		 #20:TopBar:=1;
		 #18:TopBar:=2;
		 #50:TopBar:=3;
		 #31:TopBar:=4;
		 #46:TopBar:=5;
		 #24:DoOffHook;       {Off Hook - ALT-O}
     #33:Alt_F;           {Fast Local Logon}
     #21:Alt_Y;           {Local Logon}
     #16:Alt_Q;           {Quit}
     #45:If Not LocalIOOnly then DoInitModem     {Init Modem - ALT-X}
         Else AddBBSMessage(' Modem Port Blocked (Local IO Specified)',TRUE);
     #44:Alt_Z;           {Shell to DOS}
    End;
   End;
  End
  Else Extkey:=#0;
 End;

  { Run the menu bar. }
  Procedure MenuBar(ExtendedKey:Char);
  Var
   s:String;
   OldTopBar,i:Integer;  { Saved top bar }
   NoRestore,DoRedraw:Boolean;  { Skip screen restoration, Screen refresh requested }
   Selection,CurMaxSelection:ShortInt;  { Highlighted item, Last selectable entry }
   Titles:Array[1..10] of String[30];  { Menu captions }
   Key:Char;  { Selection key }
   WorkScreen:WindowRec;  { Saved text window }
   ShellScreenSave:^WindowRec;  { Record for shell screen save }
   tempacsstr:acstring;  { Access expression to evaluate }

  Const
   BarPos:Array[1..5] of Byte=(5,11,22,29,37);
   BarText:Array[1..5] of String[20]=('Top',
				      'Editors',
				      'Mail',
				      'Stats',
				      'Communication');


   { Set the active menu titles. }
   Procedure SetupCurrentTitles;
   Begin
    Case TopBar of
     1:Begin
	Titles[1]:=' Local Logon        ALT-Y ';
	Titles[2]:=' Local Fast Logon   ALT-F ';
	Titles[3]:=' Shell to DOS       ALT-Z ';
	Titles[4]:=' Exit Revelation    ALT-Q ';
	CurMaxSelection:=4;
       End;
     2:Begin
	Titles[1]:=' System Config            ';
	Titles[2]:=' File Base Editor         ';
	Titles[3]:=' Message Base Editor      ';
	Titles[4]:=' User Editor              ';
	Titles[5]:=' Menu Editor              ';
	Titles[6]:=' Event Editor             ';
	Titles[7]:=' Protocol Editor          ';
	Titles[8]:=' Voting Initialization    ';
	CurMaxSelection:=8;
       End;
     3:Begin
	Titles[1]:=' Pack Message Bases       ';
	Titles[2]:=' Send Private Mail        ';
	Titles[3]:=' Read Private Mail        ';
	Titles[4]:=' Read All Private Mail    ';
	CurMaxSelection:=4;
       End;
     4:Begin
	Titles[1]:=' Caller Log               ';
	Titles[2]:=' Usage Log                ';
	Titles[3]:=' System Log(s)            ';
	Titles[4]:=' WFCMenu Log              ';
	Titles[5]:=' System Statistics        ';
	CurMaxSelection:=5;
       End;
     5:Begin
	Titles[1]:=' Initialize Modem   ALT-X ';
	Titles[2]:=' Take Line Off Hook ALT-O ';
	CurMaxSelection:=2;
       End;
    End;
   End;

   { Draw the upper panel. }
   Procedure DrawTop(ReWrite:Boolean);
   Var
    Count:Byte;  { Number of entries }
   Begin
    TextBackGround(7);
    If ReWrite then begin
     GotoXY(1,1);
     For Count:=1 to 80 do Write(' ');
    End;
    For Count:=1 to 5 do begin
     GotoXY(BarPos[Count],1);
     TextColor(4);
     If Count=TopBar then Write(BarText[Count])
     Else begin
      Write(BarText[Count][1]);
      TextColor(8);
      Write(Copy(BarText[Count],2,255));
     End;
    End;
   End;

   { Draw menu headings. }
   Procedure DrawTitles;
   Var
    Count:ShortInt;  { Number of entries }
   Begin
    TextBackGround(7);
    TextColor(8);
    For Count:=1 to CurMaxSelection do begin
     GotoXY(1,Count);
     Write(Titles[Count]);
    End;
    TextBackGround(3);
    TextColor(9);
    GotoXY(1,Selection);
    Write(Titles[Selection]);
    TextBackGround(7);
   End;

   { Create a text window. }
   Procedure MakeWindow;
   Begin
    SetWindow(WorkScreen,BarPos[TopBar],2,BarPos[TopBar]+28,CurMaxSelection+3,0,7,1);
   End;

   { Send outgoing mail. }
   Procedure SendTheMail;
   Var I,TempVal:Integer;
   Begin
     msgconf:=0;
     InitializeConfs(False,True);
     mbasechange(done,cstr(systat.emailboard));
     PostMsg('','');
   End;

   { Read incoming mail. }
   Procedure ReadTheMail(ToUser:Boolean);
   Var I,TempVal:Integer;
   Begin
     msgconf:=0;
     InitializeConfs(False,True);
     mbasechange(done,cstr(systat.emailboard));
     ReadMsgs(ToUser);
   End;

  Begin               { T,E,M,S,C, H=Help, Defaults to current TopBar}
   If ExtendedKey in [#20,#18,#50,#31,#46,#35] then begin
    TextBackGround(7);
    InTopBar:=TRUE;

    Case ExtendedKey of
     #20:TopBar:=1;
     #18:TopBar:=2;
     #50:TopBar:=3;
     #31:TopBar:=4;
     #46:TopBar:=5;
    End;
    Selection:=Selections[TopBar];
    DrawTop(TRUE);

    SetupCurrentTitles;

    MakeWindow;

    DrawTitles;

    Done:=FALSE;
    Repeat
     If Keypressed then begin
      OldTopBar:=TopBar;
      If (ExtendedKeyCheck(Key)) then begin
       DoRedraw:=TRUE;
       Case Key of
        #72:Dec(Selection); {UP ARROW}
        #80:Inc(Selection); {DOWN ARROW}
        #75:Dec(TopBar);    {LEFT ARROW}
        #77:Inc(TopBar);    {RIGHT ARROW}
        Else DoRedraw:=FALSE;
       End;

       If Key in [#72,#80] then begin
        If Selection>CurMaxSelection then Selection:=1;
	If Selection<1 then Selection:=CurMaxSelection;
        Selections[TopBar]:=Selection;
       End;

       If OldTopBar<>TopBar then begin
        DoRedraw:=TRUE;
        If TopBar>5 then TopBar:=1;
        If TopBar<1 then TopBar:=5;
        Selection:=Selections[TopBar];
        SetupCurrentTitles;
        RemoveWindow(WorkScreen);
        If OldTopBar=2 then RewriteBBSMessages;
        DrawTop(FALSE);
        MakeWindow;
       End;

       If DoRedraw then DrawTitles;
      End
      Else begin
       Case Key of
	#27:Done:=TRUE;
	 ^M:Begin
             New(ShellScreenSave);
             SaveScreen(ShellScreenSave^,1,1,80,25);
	     Window(1,1,80,25);
             TextBackGround(0);
             TextColor(7);
             CursorOn(TRUE);
             NoRestore:=FALSE;
             Case TopBar of
              1:Case Selection of
                 1:Begin Alt_Y; NoRestore:=TRUE; End;
                 2:Begin Alt_F; NoRestore:=TRUE; End;
                 3:Begin Alt_Z; NoRestore:=TRUE; End;
                 4:Begin Alt_Q; NoRestore:=TRUE; End;
                End;
              2:Case Selection of
                 1:ChangeStuff;
                 2:DLBoardEdit;
                 3:BoardEdit;
		 4:begin
		     tempacsstr:=systat.sop;
		     systat.sop:='s0';
		     Editusers(usernum);
		     systat.sop:=tempacsstr;
		   end;
                 5:Menu_Edit;
                 6:EventEdit;
                 7:ExProEdit;
                 8:InitVotes;
                End;
              3:Case Selection of
                 1:Begin
                    ClrScr;
                    If (pynq(getmsg('COMRWPMQ',''))) then begin
                     ShellDOS('REVMAIL PACK',dump);
                     AddBBSMessage(' Packed message bases',FALSE);
                     PauseScr;
                    End;
                   End;
                 2:begin
                    clrscr;
                    reset(UserF); seek(UserF,1); write(UserF,thisuser); close(UserF);
                    write('Which User Is Sending Mail: '); finduser(s,i);
                    writeln;
                    if (i<1) then pausescr
                    else begin
                     usernum:=i;
                     reset(UserF); seek(UserF,i); read(UserF,thisuser); close(UserF);
                     readinmacros;
                     macok:=TRUE;
                     SendTheMail;
                     macok:=FALSE;
                     nl; pausescr;
                     usernum:=1;
                     reset(UserF); seek(UserF,1); read(UserF,thisuser); close(UserF);
                     readinmacros;
                    end;
                   End;
                 3:begin
                    clrscr;
                    reset(UserF); seek(UserF,1); write(UserF,thisuser); close(UserF);
                    write('Read Which User''s Mail: '); finduser(s,i);
                    writeln;
                    If (i<1) then pausescr
                    Else begin
                     usernum:=i;
                     reset(UserF); seek(UserF,i); read(UserF,thisuser); close(UserF);
                     readinmacros;
                     clrscr;
                     macok:=TRUE; readthemail(TRUE);
                     macok:=FALSE;
                     reset(UserF); seek(UserF,i); write(UserF,thisuser); close(UserF);
                     usernum:=1;
                     reset(UserF); seek(UserF,1); read(UserF,thisuser); close(UserF);
                     readinmacros;
                    End;
                   End;
                 4:begin
                    ClrScr;
                    ReadTheMail(FALSE);
                   End;
                End;
              4:Case Selection of
                 1:Begin
                    ClrScr;
                    ListLastCallers('');
                    PauseScr;
                   End;
                 2:Begin
                    ClrScr;
                    ZLog;
                    PauSescr;
                   End;
                 3:Begin
                    ClrScr;
                    ShowLogs;
                    NL;
                    PauseScr;
                   End;
                 4:Begin
                     ClrScr;
                     printf(logpath+'REVELATE.LOG');
                     nl;
                     pausescr;
                   End;
                 5:Begin
                    ClrScr;
                    PStat;
                   End;
                End;
              5:Case Selection of
                 1:Begin
                    If Not LocalIOOnly then DoInitModem
                    Else AddBBSMessage(' Modem Port Blocked (Local IO Specified)',TRUE);
                    NoRestore := TRUE;
                   End; 
                 2:Begin DoOffHook; NoRestore:=TRUE; End;
                End;
             End;
             CursorOn(FALSE);
             If Not NoRestore then RemoveWindow(ShellScreenSave^);
             Dispose(ShellScreenSave);
             Window(BarPos[TopBar]+1,2+1,BarPos[TopBar]+28+1,CurMaxSelection+3+1);
            End;
       End;
      End;
     End;

     StatInfo;

    Until (Done) or (Not Com_Rx_Empty);

    RemoveWindow(WorkScreen);
    Window(1,1,80,25);
    TopInfoLine;
    InTopBar:=FALSE;
    If TopBar=2 then RewriteBBSMessages;
   End;
{   Else DoBeep;}
   TextColor(12);
   GotoXY(33,3);
   If (nomail in thisuser.ac) then Write('Closed!')
   Else If (ThisUser.IncomingMail=0) then Write('None')
   Else Write(cstr(ThisUser.IncomingMail));

  End;

{****************************************************************************}
{ Compact mail storage. }
procedure optimize_mail;
var x:smr;
    s,d:integer;
begin
  if (smread) then begin
    {$I-} reset(smf); {$I+}
    if (ioresult=0) then begin
      if (filesize(smf)>1) then begin
        s:=0; d:=0;
        while (s<filesize(smf)) do begin
          seek(smf,s); read(smf,x);
          if (x.destin<>-1) then
            if (s=d) then inc(d) else begin
              seek(smf,d); write(smf,x);
              inc(d);
            end;
          inc(s);
        end;
        seek(smf,d);
        truncate(smf);
      end;
      close(smf);
    end;
  end;
end;


Var
 wfcm,LineHungup,IncomingCall:boolean;  { Wfcm flag, Connection closed, Ring detected }
 InChar,c:char;  { Input character }
 u:userrec;  { Caller account }
 i:integer;
 systatf:file of systatrec;  { File of systat records }

 Result{,ReturnCode,ModemStr}:String;
 WaitingForConnect:Boolean;  { Awaiting carrier }

(*
  Function ValidResultCode(InStr:String):Boolean;
  Begin
   ValidResultCode:=TRUE;
   ReturnCode:='';
   If Pos(Modemr.CONNECT_300,InStr)<>0 then ConnectSpd:='300'
   Else If Pos(Modemr.CONNECT_1200,InStr)<>0 then ConnectSpd:='1200'
   Else If Pos(Modemr.CONNECT_2400,InStr)<>0 then ConnectSpd:='2400'
   Else If Pos(Modemr.CONNECT_4800,InStr)<>0 then ConnectSpd:='4800'
{   Else If Pos(Modemr.CONNECT_7200,InStr)<>0 then ConnectSpd:='7200'}
   Else If Pos(Modemr.CONNECT_9600,InStr)<>0 then ConnectSpd:='9600'
{   Else If Pos(Modemr.CONNECT_12000,InStr)<>0 then ConnectSpd:='12000'}
   Else If Pos(Modemr.CONNECT_14400,InStr)<>0 then ConnectSpd:='14400'
{  Else if Pos(Modemr.CONNECT_16800,InStr)<>0 then ConnectSpd:='16800' }
   Else If Pos(Modemr.CONNECT_19200,InStr)<>0 then ConnectSpd:='19200'
   Else If Pos(Modemr.CONNECT_38400,InStr)<>0 then ConnectSpd:='38400'
   Else If Pos(Modemr.ERROR,InStr)<>0 then ReturnCode:='ERROR'
   Else If Pos(Modemr.BUSY,InStr)<>0 then ReturnCode:='BUSY'
   Else If Pos(Modemr.NO_CARRIER,InStr)<>0 then ReturnCode:='NO CARRIER'
   Else If Pos(Modemr.OK,InStr)<>0 then ReturnCode:='OK'
   Else If Pos(Modemr.RING,InStr)<>0 then ReturnCode:='RING'
   Else If Pos(Modemr.NO_DIALTONE,InStr)<>0 then ReturnCode:='NO DIAL'
   Else If Pos(Modemr.NO_ANSWER,InStr)<>0 then ReturnCode:='NO ANSWER'
   Else If Pos(Modemr.VOICE,InStr)<>0 then ReturnCode:='VOICE'
   Else ValidResultCode:=FALSE;
  End;
*)

(*      AnswerAbort:=TRUE;
      AddModemMessage('NO CARRIER');  *)



Begin   {Begin Procedure WaitForCall}
 blankmenunow := FALSE;
 getdatetime(lastkeypress);
 wantout:=not systat.localscreensec;

 LineHungup:=TRUE;
 If HangupFirst then LineHungup:=HangupFirst;
 ChatActivated:=FALSE;

 Optimize_Mail;
 InitializeVars;

 If (Not LineHungup) then AddBBSMessage('Modem On-Line, possible error...Help!',TRUE);

 Exiting:=FALSE;

 If AnswerBaud>2 then Exiting:=TRUE;

 If Not LocalIOOnly then begin
  IPort;
  Com_Raise_DTR;
 End;

 If (Not Exiting) then Begin
  DrawWfcScreen;
  DoInitModem;
 End;

 Repeat

{------------------------------------Yuck------------------------------------}
    randomize; incom:=FALSE; outcom:=FALSE; fastlogon:=FALSE;
    hangup:=FALSE; hungup:=FALSE;
    macok:=TRUE; cfo:=FALSE;
    spd:='KB'; connectspd:=spd; c:=#0; freetime:=0.0; extratime:=0.0;
    choptime:=0.0; sdc; bread:=0; lil:=0;
{------------------------------------Yuck------------------------------------}

  If (Not Exiting) then begin
    Spd:='KB';
    ConnectSpd:=Spd;

    Cursoron(FALSE);

    StatInfo; {Date/Time Display}
    If (nightly) or (numevents>=1) then CheckWFCEvents; {Event Timer/Checker/Runner}
    GotoXY(1,1);

    If KeyPressed then
      If (ExtendedKeyCheck(c)) then MenuBar(c)
        Else DoBeep;

(*

   While Not Com_Rx_Empty do begin
    InChar:=Com_Rx;
    ModemStr:=ModemStr+InChar;
    If (Not WaitingForConnect) and (InChar=^M) then begin
     If ValidResultCode and (ResultCode='RING') then begin
      WaitingForConnect:=TRUE;
      AddModemMessage('RING');
     End;
    End
    Else If (InChar=^M) and (ValidResultCode<>'') then
   End;
*)

    If (not com_rx_empty) and (Not LocalIOOnly) then Begin
      InChar:=Com_Rx;
      Result:=Result+InChar;
      If InChar=^M then if Pos(Modemr.RING,Result)<>0 then begin
        AddModemMessage('RING');
        Result:='';
        IncomingCall:=AnswerPhone;
        If IncomingCall then begin
          InCom:=TRUE;
          Exiting:=TRUE;
        End
        Else DoInitModem;
      End;
    End;
  End;

 Until (Exiting) or (doneday);

 If Exist(Start_Dir+'\'+SoftwareFileName+'.DAT') then Assign(systatf,Start_Dir+'\'+SoftwareFileName+'.DAT')
 Else Assign(systatf,GetEnv('REV')+'\'+SoftwareFileName+'.DAT');
 Reset(SystatF);
 Read(SystatF,Systat);
 Close(SystatF);

 If (Modemr.ForceRate) then Spd:=ConnectSpd
 Else If (Modemr.LockedPort) then Str(Modemr.LockedBaud,Spd)
 Else Spd:=ConnectSpd;

 If Spd='KB' then LogResult:='Local'
 Else ProcessLogResult(LogResult);

 If (Answerbaud>2) then Str(AnswerBaud,ConnectSpd);

  etoday:=0; ptoday:=0; chatt:=0; shutupchatcall:=FALSE;
  contlist:=FALSE; badfpath:=FALSE;

  If (not doneday) then begin
    textcolor(7);
    textbackground(0);
    window(1,1,80,25);
    clrscr;
  End;

  CurCo:=7;
  sdc;

  If (Answerbaud>2) then begin
   Answerbaud:=0;
   Incom:=TRUE;
  End;

  If (incom) then begin
    com_flush_rx; term_ready(TRUE);
    outcom:=TRUE;
    com_set_speed(value(spd));
  End Else begin
    term_ready(FALSE);
    incom:=FALSE; outcom:=FALSE;
    wfcm:=FALSE;
  End;

  getdatetime(timeon);
  com_flush_rx;
  lil:=0;
  thisuser.ac:=thisuser.ac-[ansi];
  reset(UserF);
  if (filesize(UserF)>=2) then begin
    seek(UserF,0); read(UserF,u);
    thisuser.cols:=u.cols;
  end;
  close(UserF);
  curco:=$07;
  forceonek:=FALSE;
  checkit:=TRUE; beepend:=FALSE;
  inwfcmenu:=FALSE;

  if (systat.localscreensec) then wantout:=FALSE;
  if (connectspd='KB') and (not wantout) then wantout:=TRUE;
  if (wantout) then cursoron(TRUE);

  if (connectspd<>'KB') then
    case (value(connectspd) div 100) of
      3:inc(systat.todayzlog.userbaud[0]);
      12:inc(systat.todayzlog.userbaud[1]);
      24:inc(systat.todayzlog.userbaud[2]);
      48:inc(systat.todayzlog.userbaud[3]);
      96:inc(systat.todayzlog.userbaud[4]);
      144:inc(systat.todayzlog.userbaud[4]);
      192:inc(systat.todayzlog.userbaud[4]);
      384:inc(systat.todayzlog.userbaud[4]);
    end;

  savesystat;
  for i:=1 to 4 do macros.macro[i]:='';

End;    {End Procedure WaitForCall}


End.
