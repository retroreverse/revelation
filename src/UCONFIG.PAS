{ÖÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ·
 º ú                        Revelation BBS Systems                          ú º
 º                          ÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍ                            º
 º                                                                            º
 º FileName   : UCONFIG.PAS                                                   º
 º Description: Full-Screen Personal User Configuration                       º
 º Version    : v0.1500                                                       º
 º                                                                            º
 º ú                                                                        ú º
 ÓÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ½}
{$A+,B+,E+,F+,I+,L-,N-,O+,R-,S+,V-}
unit uconfig;

interface

uses
	crt, dos, common, Misc1, misc3, cuser, cfglists;

Procedure UserList(ListInfo:string; MsgAccess:Boolean);
procedure setupnewuser(var user:userrec);
procedure configureuser(var user:userrec);
procedure userconfig(var user:userrec);

implementation


{ List caller accounts. }
Procedure UserList(ListInfo:string; MsgAccess:Boolean);
Var
 u:userrec; UserF1:file of userrec;  { Caller account, File of caller accounts }
 TotalLD,UserCount,UserTotal:integer;  { Total ld value, Number of accounts, Account count }
 Abort,Next,FoundFile:Boolean;  { Cancellation requested, Skip to the next entry, Match located }
 InF:Text;  { Stream for ListInfo }
 Temp,Work:String;  { Result of Temp }
 Security:astr;  { Account access level }
 UseSL,UseDSL:String;  { Argument to ReplaceCode }

Begin
 Abort:=False;
 assign(userf1,systat.systempath+'USER.LST');
 Reset(UserF1);
 ListInfo:=AllCaps(ListInfo);
 If Msgaccess then Security:=MemBoard.Acs
 Else If (Pos(';',ListInfo)>0) then begin
	Security:=Copy(ListInfo,1,Pos(';',ListInfo)-1);
	Delete(ListInfo,1,Pos(';',ListInfo));
 End
 Else begin
	Security:=ListInfo;
	ListInfo:='';
 End;

 ListInfo:=GetTextFileName(ListInfo);
 If ListInfo='' then FoundFile:=FALSE
								Else FoundFile:=TRUE;

 if FoundFile then begin
	Assign(InF,ListInfo);
	Reset(InF);
 end;

 CfgListTOP(FoundFile, InF, 3);

 UserTotal:=0;  TotalLD:=0;
 UserCount:=1;

 if FoundFile then ReadLn(InF, Temp);

 While (Not Abort) and (UserCount<=FileSize(UserF1)-1) do begin
	Seek(UserF1,UserCount);
	Read(UserF1,u);
	If (Not u.Deleted) and (Not u.LockedOut) and (Not u.HideName)
	 and aacs1(u,UserCount,Security) then begin

	 If ThisUser.SL>=(u.SL) then UseSL:=cstr(u.SL) Else UseSL:='PRI';
	 If ThisUser.DSL>=(u.DSL) then UseDSL:=cstr(u.DSL) Else UseDSL:='PRI';

   If Not FoundFile then begin
    varstr:=u.name+'~'+u.accountnote+'~'+usesl+'~'+u.ph;
    prfmsg('UCFULST',varstr);
   End Else begin
		Work:=Temp;
		ReplaceCode('UA',Copy(u.AccountNote,1,25),25,Work);
		ReplaceCode('UD',UseDSL,3,Work);
		ReplaceCode('UP',Copy(u.ph,1,3),3,Work);
		ReplaceCode('US',UseSL,3,Work);
		ReplaceCode('UU',Copy(u.Name,1,30),30,Work);
		PrintAcr(Work,Abort,Next);
	 End;
	 If ((Copy(Systat.BBSPhone,1,3))<>(Copy(u.ph,1,3))) then Inc(TotalLD);
	 Inc(UserTotal);
	End;
	Inc(UserCount);
 End;
 Close(UserF1);

 CfgListBOT(FoundFile,InF,3);

 If FoundFile then Close(InF);
 prfmsg('UCFULSTB',cstr(usertotal)+'~'+cstr(totalld));
End;

{ Edit caller macros. }
procedure macroedit;
begin
  cls;
  mmacro;
end;

{ Set initial account options. }
Procedure SetupNewUser(Var User:UserRec);
Var
 InF:Text;  { Working text stream }
 InFName : String;  { Input filename }
 ReadChar:Char;  { Character read }
 CommandStr:String[2];  { Entered command }

 { Read the selected setting. }
 Procedure GetIt(Which:Byte);
 Var
  InS:String;  { Insert mode enabled }
  c:Char;
  i:Integer;

	{ Prompt for a yes or no setting. }
	Function DoYN:Boolean;
  Begin
   Repeat
    GetKey(c);
		c:=UpCase(c);
   Until (c in ['Y','N',^M]) or (hangup);
   If c='Y' then begin
    sprompt('Y');
    DoYN:=TRUE
   End
	 Else begin
    sprompt('N');
    DoYN:=FALSE;
   End;
	End;

 Begin
  Case Which of
   1:Begin
      cstuff(7,1,user);
		 End;
   2:Begin
      cstuff(9,1,user);
     End;
	 3:Begin
      InputL(User.RealName,30);
     End;
(*   4:Begin
      InputL(User.Reference1,26);
     End;
	 5:Begin
      InputL(User.Reference2,26);
     End; *)
   6:Begin
			InputL(User.Computer,26);
     End;
(*   7:Begin
      InputL(User.ModemType,26);
     End; *)
   8:Begin
			InputL(User.Ph,12);
     End;
   9:Begin
      InputL(User.Bday,8);
		 End;
  10:Begin
      InputMain(InS,2,'LU');
      If (Value(InS)<10) or (Value(InS)>50) then begin
       For i:=1 to Length(InS) do prompt(^H' '^H);
       InS:='25';
			 sprompt(InS);
      End;
      User.PageLen:=Value(InS);
     End;
	11:Begin
      Repeat
       GetKey(c);
       c:=UpCase(c);
      Until (c in ['F','M',^M]) or (hangup);
      If c = 'F' Then User.Sex := 'F'
			Else User.Sex := 'M';
      sprint(User.Sex);
     End;
  20:Begin
			If DoYN then User.ac:=User.AC+[Pause]
      Else User.AC:=User.AC-[Pause];
     End;
  21:Begin
      If DoYN then User.ac:=User.AC+[OneKey]
      Else User.AC:=User.AC-[OneKey];
		 End;
  22:Begin
      If DoYN then User.ClsMsg:=TRUE
      Else User.ClsMsg:=FALSE;
		 End;
  23:Begin
      If DoYN then User.ac:=User.AC-[Novice]
      Else User.AC:=User.AC+[Novice];
     End;
  24:Begin
			If DoYN then begin
        User.Ac:=User.AC+[Avatar];
        User.AC:=User.AC-[Avatar];
      end Else begin
				User.AC:=User.AC-[Avatar];
        User.ac:=User.ac+[ansi];
      end;
     End;
  25:Begin
       If doyn then user.ac:=user.ac+[color]
			 else user.ac:=user.ac-[color];
     end;
  26:InputL(User.Accountnote,30);
  27:If doyn then macroedit;
	End;
 End;

Begin   {Procedure SetupNewUser}
 Cls;

 User.LineLen:=Systat.LineLen;
 User.AccountNote:='New User ['+date+']';
 User.Note:='New User - '+time+' / '+date;
 User.LockedFile:='LOCKOUT';
 User.HeaderNumber:=0;
 User.AreaListNumber:=0;
 User.HideName:=FALSE;

 User.RealName:=User.Name;     { *RN  3}
(* User.Reference1:='';          { *R1  4}
 User.Reference2:='';          { *R2  5} *)
 User.Computer:='';            { *CT  6}
(* User.ModemType:='';           { *MT  7} *)
 User.Ph:='000-000-0000';      { *PH  8}
 User.Bday:='00-00-00';        { *BD  9}
 User.PageLen:=25;             { *PL  10}
 User.Sex:=' ';                { *SX  11}
 If Systat.Default_Onek then user.ac:=user.ac+[onekey]
 Else User.AC:=User.AC-[onekey];    { *HK  20}
 If Systat.Default_Pause then User.AC:=User.AC+[Pause]
 Else User.AC:=User.AC+[pause];     { *SP  21}
 If Systat.Default_ClrMsg then User.ClsMsg:=TRUE
 Else User.ClsMsg:=FALSE;               { *CM  22}
 If Systat.Default_Expert then User.AC:=User.AC-[Novice]
 Else User.AC:=User.AC+[novice];    { *EX  23}


 InFName := GetTextFileName('NEWUSERC');
 If InFName <> '' Then Begin
  Assign(InF,InFName);
	{$I-} Reset(InF); {$I+}
  If IOResult <> 0 Then InFName := '';
 End;
 If InFName <> '' Then begin
  While Not Eof(InF) do begin
   Read(InF,ReadChar);
   If ReadChar<>'*' then sprompt(ReadChar)
   Else begin
    Read(InF,CommandStr);
    CommandStr:=AllCaps(CommandStr);

    If CommandStr='UH' then GetIt(1)
    Else If CommandStr='UP' then GetIt(2)

    Else If CommandStr='RN' then GetIt(3)
(*    Else If CommandStr='R1' then GetIt(4)
    Else If CommandStr='R2' then GetIt(5) *)
    Else If CommandStr='CT' then GetIt(6)
(*    Else If CommandStr='MT' then GetIt(7) *)
    Else If CommandStr='PH' then GetIt(8)
    Else If CommandStr='BD' then GetIt(9)
    Else If CommandStr='PL' then GetIt(10)
    Else If CommandStr='SX' then GetIt(11)

    Else If CommandStr='HK' then GetIt(20)
    Else If CommandStr='SP' then GetIt(21)
    Else If CommandStr='CM' then GetIt(22)
    Else If CommandStr='EX' then GetIt(23)
    Else If CommandStr='AV' then GetIt(24)
    Else If CommandStr='CO' then GetIt(25)
    Else If CommandStr='UN' then GetIt(26)
    Else If CommandStr='MA' then GetIt(27);
   End;
  End;
  Close(InF);
 End
 Else begin
  prfmsg('UCFNEW1','');
  prfmsg('UCFNEW2','');
  prfmsg('UCFNEWQ1',''); GetIt(10); NL;
  prfmsg('UCFNEWQ2',''); GetIt(21); NL;
  prfmsg('UCFNEWQ3',''); GetIt(22); NL;
  prfmsg('UCFNEW3','');
  prfmsg('UCFNEWQ4',''); GetIt(1); NL;
  prfmsg('UCFNEWQ5',''); GetIt(2); NL;
  prfmsg('UCFNEWQ6',''); GetIt(3);
  prfmsg('UCFNEWQ7',''); GetIt(8);
  prfmsg('UCFNEWQ8',''); GetIt(11);
  prfmsg('UCFNEWQ9',''); GetIt(9);
  prfmsg('UCFNEWQA',''); GetIt(6);
(*  sprompt(' |09Modem Speed|01/|09Type |08Ä |14'); GetIt(7);
  sprint('|01ÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ');
  sprint(' |12Two |04(|122|04) |12Vouchers');
  sprint('|01ÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ');
  sprompt(' |01[|03.|091|03.|01] |08Ä |14'); GetIt(4);
  sprompt(' |01[|03.|092|03.|01] |08Ä |14'); GetIt(5); *)
  prfmsg('UCFNEW4','');
 End;
End;   {Procedure SetupNewUser}

{ Edit account settings. }
Procedure ConfigureUser(Var User:UserRec);
Var
 InF:Text;  { Working text stream }
 InFName : String;  { Input filename }
 ReadChar:Char;  { Character read }
 CommandStr:String[2];  { Entered command }

 { Read the selected setting. }
 Procedure GetIt(Which:Byte);
 Var
  InS:String;  { Insert mode enabled }
  c:Char;
  i:Integer;

  { Prompt for a yes or no setting. }
  Function DoYN:Boolean;
  Begin
   Repeat
    GetKey(c);
    c:=UpCase(c);
   Until (c in ['Y','N',^M]) or (hangup);
   If c='Y' then begin
    sprompt('Y');
    DoYN:=TRUE
   End
   Else begin
    sprompt('N');
    DoYN:=FALSE;
   End;
  End;

 Begin
  Case Which of
   1:Begin
      cstuff(7,1,user);
     End;
   2:Begin
      cstuff(9,1,user);
     End;
   3:Begin
      InputL(User.RealName,30);
     End;
(*   4:Begin
      InputL(User.Reference1,26);
     End;
   5:Begin
      InputL(User.Reference2,26);
     End; *)
   6:Begin
      InputL(User.Computer,26);
     End;
(*   7:Begin
      InputL(User.ModemType,26);
     End; *)
   8:Begin
      InputL(User.Ph,12);
     End;
   9:Begin
      InputL(User.Bday,8);
     End;
  10:Begin
      InputMain(InS,2,'LU');
      If (Value(InS)<10) or (Value(InS)>50) then begin
       For i:=1 to Length(InS) do prompt(^H' '^H);
       InS:='25';
       sprompt(InS);
      End;
      User.PageLen:=Value(InS);
     End;
  11:Begin
      Repeat
       GetKey(c);
       c:=UpCase(c);
      Until (c in ['F','M',^M]) or (hangup);
      If c = 'F' Then User.Sex := 'F'
      Else User.Sex := 'M';
      sprint(User.Sex);
     End;
  20:Begin
      If DoYN then User.ac:=User.AC+[Pause]
      Else User.AC:=User.AC-[Pause];
     End;
  21:Begin
      If DoYN then User.ac:=User.AC+[OneKey]
      Else User.AC:=User.AC-[OneKey];
     End;
  22:Begin
      If DoYN then User.ClsMsg:=TRUE
      Else User.ClsMsg:=FALSE;
     End;
  23:Begin
      If DoYN then User.ac:=User.AC-[Novice]
      Else User.AC:=User.AC+[Novice];
     End;
  24:Begin
      If DoYN then begin
        User.Ac:=User.AC+[Avatar];
        User.AC:=User.AC-[Avatar];
      end Else begin
        User.AC:=User.AC-[Avatar];
        User.ac:=User.ac+[ansi];
      end;
     End;
  25:Begin
       If doyn then user.ac:=user.ac+[color]
       else user.ac:=user.ac-[color];
     end;
  26:InputL(User.Accountnote,30);
  27:if doyn then macroedit;
  End;
 End;

Begin   {Procedure SetupNewUser}
 Cls;

 InFName := GetTextFileName('USERCFG');
 If InFName <> '' Then Begin
  Assign(InF,InFName);
  {$I-} Reset(InF); {$I+}
  If IOResult <> 0 Then InFName := '';
 End;
 If InFName <> '' Then begin
  While Not Eof(InF) do begin
   Read(InF,ReadChar);
   If ReadChar<>'*' then sprompt(ReadChar)
   Else begin
    Read(InF,CommandStr);
    CommandStr:=AllCaps(CommandStr);

    If CommandStr='UH' then GetIt(1)
    Else If CommandStr='UP' then GetIt(2)

    Else If CommandStr='RN' then GetIt(3)
(*    Else If CommandStr='R1' then GetIt(4)
      Else If CommandStr='R2' then GetIt(5) *)
    Else If CommandStr='CT' then GetIt(6)
(*    Else If CommandStr='MT' then GetIt(7) *)
    Else If CommandStr='PH' then GetIt(8)
    Else If CommandStr='BD' then GetIt(9)
    Else If CommandStr='PL' then GetIt(10)
    Else If CommandStr='SX' then GetIt(11)

    Else If CommandStr='HK' then GetIt(20)
    Else If CommandStr='SP' then GetIt(21)
    Else If CommandStr='CM' then GetIt(22)
    Else If CommandStr='EX' then GetIt(23)
    Else If CommandStr='AV' then GetIt(24)
    Else If CommandStr='CO' then GetIt(25)
    Else If CommandStr='UN' then GetIt(26)
    Else If CommandStr='MA' then GetIt(27);
   End;
  End;
  Close(InF);
 End
 Else begin
   prfmsg('UCFNEW1','');
   prfmsg('UCFNEW2','');
   prfmsg('UCFNEWQ1',''); GetIt(10); NL;
   prfmsg('UCFNEWQ2',''); GetIt(21); NL;
   prfmsg('UCFNEWQ3',''); GetIt(22); NL;
   prfmsg('UCFNEW3','');
   (* No Handle Here *)
   prfmsg('UCFNEWQ5',''); GetIt(2); NL;
   prfmsg('UCFNEWQ6',''); GetIt(3);
   prfmsg('UCFNEWQ7',''); GetIt(8);
   prfmsg('UCFNEWQ8',''); GetIt(11);
   prfmsg('UCFNEWQ9',''); GetIt(9);
   prfmsg('UCFNEWQA',''); GetIt(6);
   prfmsg('UCFNEW4','');
 End;
End;   {Procedure ConfigureUser}


{ Run the preferences menu. }
procedure userconfig(var user:userrec);
var
 c:char;
 redraw:boolean;  { Refresh required }

 { Clear the command line. }
 procedure clrcommand;
 var
  i:integer;
 begin
  movexy(40,14);
  for i:=1 to 33 do sprompt(' ');
  movexy(40,14);
 end;

 { Handle the selected command. }
 procedure command;
 begin
  clrcommand;
  prfmsg('UCFEPMT','');
 end;

 { Edit the user note. }
 procedure noteedit;
 var note:string[30];  { Field being edited }
 begin
   cls; note:='';
   printf('EDITNOTE');
   prfmsg('UCFUNOT',thisuser.accountnote);
   mpl(30); inputl(note,30);
   if stripspaces(note)<>'' then thisuser.accountnote:=note else
     prfmsg('UCFNOCHG','');
   redraw:=TRUE;
 end;

 { Edit caller macros. }
 procedure macroedit;
 begin
  cls;
  mmacro;
  redraw:=TRUE;
 end;

 { Change the caller's password. }
 procedure changepass;
 var
  i:integer;
  s,t:astr;

 { Read password input. }
 function inputpass(prm:string):string;
 var
  tmp:string;
 begin
   clrcommand;
   prt(prm);
   echo:=FALSE;
   input(tmp,20);
   echo:=TRUE;
   inputpass:=tmp;
 end;

 begin
   s:=inputpass(getmsg('UCFOPASS',''));
   if allcaps(s)=allcaps(user.pw) then begin
    s:=inputpass(getmsg('UCFNPASS',''));
    t:=inputpass(getmsg('UCFRPASS',''));
    clrcommand;
    if s=t then begin
     user.pw:=s;
     prfmsg('UCFPWCOK','');
    end
    else prfmsg('UCFPWNOK','');
   end
   else begin
    clrcommand;
    prfmsg('UCFPWFAB','');
   end;
   delay(2500);
   command;
 end;

 { Toggle the selected option. }
 procedure toggleopt(which:byte);
 var
  s:string;
  i:integer;
  u:userrec;  { Caller account }
  b,ufo:boolean;  { User file was open }

 begin
 cl(5);
 with user do begin
  case which of
   1:begin
      movexy(25,6);
      AvatarColorAdjust:=FALSE;

      if (avatar in ac) then begin
       ac:=ac-[avatar];
       ac:=ac+[ansi];
      end
      else if (ansi in ac) then begin
       ac:=ac+[avatar];
       ac:=ac-[ansi];
{       avadjust:=2;}
      end
      else ac:=ac+[ansi];
      if (avatar in user.ac) then prfmsg('UCFAVATR','')
      else if (ansi in user.ac) then prfmsg('UCFANSI','')
      else prfmsg('UCFERROR','');
     end;
   2:begin
      movexy(25,7);
      If (color in ac) then ac:=ac-[color]
      Else ac:=ac+[color];
      If (color in ac) then prfmsg('UCFON','')
      Else prfmsg('UCFOFF','');
     end;
   3:begin
      movexy(59,6);
      if (nomail in user.ac) then user.ac:=user.ac-[nomail]
      else user.ac:=user.ac+[nomail];
      if (nomail in user.ac) then prfmsg('UCFCLOSD','')
      else prfmsg('UCFOPEN','');
     end;
   4:begin
      movexy(27,8);
      sprompt(#8#32#8#8#32#8);
      user.linelen:=systat.linelen;
      input(s,2);
      if (value(s)>=10) and (value(s)<=50) then pagelen:=value(s)
      else begin
       movexy(27,8);
       sprompt(#8#32#8#8#32#8);
       str(user.pagelen,s);  sprompt(s);
      end;
     end;
(*
  5:begin
     movexy(59,7); sprompt('      ');  movexy(59,7);
     input(s,4);
     i:=value(s);
     movexy(59,7); sprompt('    ');  movexy(59,7);
     if (i=0) then begin
      sprompt('No One');
      user.forusr:=0;
     end
     else begin
      ufo:=(filerec(UserF).mode<>fmclosed);
      if (not ufo) then reset(UserF);
      b:=TRUE;
      if (i>=filesize(UserF)) then b:=FALSE
      else begin
        seek(UserF,i); read(UserF,u);
        if (u.deleted) or (nomail in u.ac) then b:=FALSE;
      end;
      if (i=usernum) then b:=FALSE;
      if (b) then begin
        user.forusr:=i;
        sprompt('#'+cstr(i));
        sysoplog('Started forwarding mail to '+caps(u.name)+' #'+cstr(i));
      end else begin
       user.forusr:=0;
       sprompt('No One');
      end;
      if (not ufo) then close(UserF);
     end;
    end;
*)
   6:begin
      movexy(25,9);
      if (onekey in ac) then ac:=ac-[onekey]
      else ac:=ac+[onekey];
      If (onekey in ac) then prfmsg('UCFONEKY','')
      else prfmsg('UCFFULLI','');
     end;
   7:begin
      movexy(25,10);
      if (pause in ac) then ac:=ac-[pause]
      else ac:=ac+[pause];
      if (pause in user.ac) then prfmsg('UCFON','')
      else prfmsg('UCFOFF','');
     end;
   8:begin
      movexy(25,11);
      if clsmsg then clsmsg:=FALSE
      else clsmsg:=TRUE;
      if (clsmsg) then prfmsg('UCFON','')
      else prfmsg('UCFOFF','');
     end;

  end;

 end;
 end;


{ Draw the preferences screen. }
procedure drawconfig;
 { Show current settings. }
 procedure drawcfg;
 var
  tempstr:string;
 begin
  movexy(3,6);
  sprompt(#3#9+'['+#3#2+'T'+#3#9+']'+#3#1+'erminal Emulation: '+#3#5);
  if (avatar in user.ac) then prfmsg('UCFAVATR','')
  else if (ansi in user.ac) then prfmsg('UCFANSI','')
  else prfmsg('UCFERROR','');

  movexy(40,6);
  sprompt(#3#9+'['+#3#2+'M'+#3#9+']'+#3#1+'ailbox Status : '+#3#5);
  if (nomail in user.ac) then prfmsg('UCFCLOSD','')
  else prfmsg('UCFOPEN','');

  movexy(3,7);
  sprompt(#3#9+'['+#3#2+'U'+#3#9+']'+#3#1+'se Color         : '+#3#5);
  If (color in user.ac) then prfmsg('UCFON','')
  Else prfmsg('UCFOFF','');

(*
  movexy(40,7);
  sprompt(#3#9+'['+#3#2+'F'+#3#9+']'+#3#1+'orward Mail to: '+#3#5);
  if user.forusr=0 then tempstr:=('No One')
  else begin
   str(user.forusr,tempstr);
   tempstr:='#'+tempstr+'    ';
  end;
  sprompt(tempstr);
*)

  movexy(3,8);
  sprompt(#3#9+'['+#3#2+'P'+#3#9+']'+#3#1+'age Length       : '+#3#5);
  sprompt(cstr(user.pagelen));

  movexy(3,9);
  sprompt(#3#9+'['+#3#2+'D'+#3#9+']'+#3#1+'efault Input Mode: '+#3#5);
  If (onekey in user.ac) then prfmsg('UCFONEKY','')
  else prfmsg('UCFFULLI','');

  movexy(3,10);
  sprompt(#3#9+'['+#3#2+'S'+#3#9+']'+#3#1+'creen Pause      : '+#3#5);
  if (pause in user.ac) then prfmsg('UCFON','')
  else prfmsg('UCFOFF','');

  movexy(3,11);
  sprompt(#3#9+'['+#3#2+'!'+#3#9+']'+#3#1+'MSG Screen Clear : '+#3#5);
  if (user.clsmsg) then prfmsg('UCFON','')
  else prfmsg('UCFOFF','');

  movexy(3,13);
  sprompt(#3#9+'['+#3#2+'C'+#3#9+']'+#3#1+'hange Password');

  if aacs(systat.unoteEditSL) then begin
    movexy(25,13); sprompt(#3#9+'['+#3#2+'N'+#3#9+']'+#3#1+'ote');
  end;

  movexy(3,14);
  sprompt(#3#9+'['+#3#2+'*'+#3#9+']'+#3#1+'Load Macro Editor');

 end;

begin
 CLS;
 NL; NL;
 sprompt(#3#9'ÉÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍ»  ÉÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍ»^M');
 sprompt(#3#9'º[33Cº  º[34Cº^M');
 sprompt(#3#9'ÇÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ¶  ÇÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ¶^M');
 sprompt(#3#9'º[33Cº  º[34Cº^M');
 sprompt(#3#9'º[33Cº  º[34Cº^M');
 sprompt(#3#9'º[33Cº  ÈÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍ¼^M');
 sprompt(#3#9'º[33Cº^M');
 sprompt(#3#9'º[33Cº^M');
 sprompt(#3#9'º[33Cº^M');
 sprompt(#3#9'ÇÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ¶^M');
 sprompt(#3#9'º[33Cº  ÉÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍ»^M');
 sprompt(#3#9'º[33Cº  º[34Cº^M');
 sprompt(#3#9'ÈÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍ¼  ÈÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍ¼^M');
 movexy(3,4); cl(5);
 sprompt('Configuration Options');
 movexy(40,4);
 sprompt('Mailbox Status / Mail Forwarding');
 drawcfg;
 command;
end;

Begin
  redraw:=TRUE;
  repeat
   if redraw then drawconfig;
   redraw:=FALSE;
   movexy(57,14); sprompt('  '^H);
   cl(3);
   forceonek:=TRUE;
   onekcr:=FALSE;
   onek(c,'QTUMPFDS!CN*'^M);
   case c of
    'T':toggleopt(1);
    'U':toggleopt(2);
    'M':toggleopt(3);
    'P':toggleopt(4);
    'F':toggleopt(5);
    'D':toggleopt(6);
    'S':toggleopt(7);
    '!':toggleopt(8);
    'C':changepass;
    'N':if aacs(systat.UNoteEditSL) {systat.caneditunote} then noteedit;
    '*':macroedit;
     ^M:drawconfig;
   end;
  until (hangup) or (c='Q');
 movexy(1,16);
 dosansion:=FALSE;
End;

End.
