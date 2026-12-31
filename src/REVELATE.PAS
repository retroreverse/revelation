{ÖÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ·
 º ú                        Revelation BBS Systems                          ú º
 º                          ÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍ                            º
 º                                                                            º
 º FileName   : REVELATE.PAS                                                  º
 º Description: The Main File                                                 º
 º Version    : v0.2000                                                       º
 º                                                                            º
 º ú                                                                        ú º
 ÓÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ½}
{$A+,B+,E+,F+,G+,I+,L-,N-,O+,R-,S+,V-}
{$M 60000,0,500000}      { Memory Allocation Sizes old - 655360}

Program Revelation;
Uses
  Crt,      Dos,      OverLay,  DESQview,  RevInit,  Sysop1,
  SysOp2,   Sysop3,   Sysop4,   Sysop6,    Sysop7,   Sysop8,
  Sysop9,   Sysop10,  Sysop11,  File5,     File6,    File7,
  File8,    File9,    File10,   File11,    File12,   File13,
  Archive,  Misc1,    Misc2,    Misc3,     Misc4,    MiscX,
  Cuser,    Doors,    Menus2,   Menus3,    Menus4,   MyIO,
  Logon1,   Logon2,   NewUsers, Menus,     NewVote,  TimeJunk,
  TmpCom,   FSE,      Common,   Common1,   Common2,  Common3,
  Mmodem,   UEdit,    Emulate,  NewFile1,  NewFile2, Wfc,
  ScrlBk;

{$O Common1   } {$O Common2   } {$O Common3   } {$O RevInit   }
{$O TimeJunk  } {$O Sysop1    } {$O Sysop2    } {$O SysOp2A   }
{$O Sysop2b   } {$O SysOp2C   } {$O Sysop2d   } {$O Sysop2e   }
{$O Sysop2f   } {$O Sysop2fa  } {$O Sysop2g   } {$O Sysop2i   }
{$O Sysop2z   } {$O Sysop3    } {$O Sysop4    } {$O Sysop6    }
{$O Sysop7    } {$O Sysop7m   } {$O Sysop8    } {$O Sysop9    }
{$O Sysop10   } {$O Sysop11   } {$O AUTOMSG   } {$O Casino    }
{$O MSG0      } {$O MSG1      } {$O MSG2      } {$O QWK       }
{$O File0     } {$O File1     } {$O File2     } {$O File5     }
{$O File6     } {$O File7     } {$O File8     } {$O File9     }
{$O File10    } {$O File11    } {$O File12    } {$O File13    }
{$O Archive   } {$O Logon1    } {$O NewVote   } {$O FSE       }
{$O Logon2    } {$O NewUsers  } {$O Misc1     } {$O Misc2     }
{$O Misc3     } {$O Misc4     } {$O MiscX     } {$O CUser     }
{$O Doors     } {$O ExecBat   } {$O MyIO      } {$O Menus2    }
{$O Menus3    } {$O Menus4    } {$O UEdit     } {$O Emulate   }
{$O NewFile1  } {$O NewFile2  } {$O Wfc       } {$O Oneliner  }
{$O Anews     } {$O Wall      } {$O TopTen    } {$O Lottery   }

Const
  OvrMaxSize      = 60000;
  BBSMaxHeapSpace = 40000;

(* $I LCBBS.PAS *)

Var
  ExitSave  : Pointer;  { Previous exit handler }
  ExecFirst : Boolean;  { Initial command state }
  NewMenuCmd: String;  { Pending menu command }

{ Handle a runtime error. }
Procedure ErrorHandle;
{*****************************************************************************
 * Note: if error occurs IN THIS PROCEDURE,                                  *
 * it is NOT executed again!  That way an infinite loop is *avoided*....     *
 *****************************************************************************}
Var
  T:Text;  { Stream for LogPath }
  F:File;  { Stream for LogPath }
  S:String[80];
  VidSeg:Word;  { Text video segment }
  X,Y:Integer;
  C:Char;
Begin
  ExitProc:=ExitSave;
  If (ErrorAddr<>Nil) then
  Begin
    chdir(start_dir);
    if (textrec(sysopf).mode=fmoutput) then
    begin
      writeln(sysopf,#3#8+'¯>¯'+#3#7+' Runtime error '+cstr(exitcode)+
              ' at '+date+' '+time+#3#8+' ®<®'+#3#5+
              ' (Check ERROR.LOG)');
      flush(sysopf); close(sysopf);
    end;
    if (textrec(trapfile).mode=fmoutput) then
    begin
      writeln(trapfile,'¯>¯ Runtime error '+cstr(exitcode)+' at '+date+' '+
              time+' ®<®');
      flush(trapfile); close(trapfile);
    end;

    assign(t,LogPath+'ERROR.LOG');
    {$I-} append(t); {$I+}
    if (ioresult<>0) then
    begin
      rewrite(t);
      append(t);
      writeln(t,'ÕÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍ¸');
      writeln(t,'³ÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ '+SoftwareName+SoftwareInfo+' ÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ³');
      writeln(t,'ÃÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ´');
      writeln(t,'³ Critical Error Log File - The cursor position at the time of error is shown ³');
      writeln(t,'³ by the "²" character.  Any repetive errors may adversely affect the system, ³');
      writeln(t,'³ and it is best advised that they are taken care of as soon as possible.     ³');
      writeln(t,'ÔÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍ¾');
      writeln(t);
    end;
    writeln(t);
    writeln(t,'¯¯¯ RunTime Error #'+cstr(exitcode)+' on '+date+' at '+time+'  Revision: '+ver+VerStatus+' ®®®');
    writeln(t,'Heap Memory Free At This Time: ',MEMAVAIL);
    if (useron) then begin
      if (spd<>'KB') then s:='['+connectspd+' baud]' else s:='[Local]';
      writeln(t,'¯¯¯ User "'+allcaps(thisuser.name)+' #'+cstr(usernum)+
              '" - '+s+' ®®®');
    end;
    writeln(t,'®®®®®®®®®®®®®®®®®®®®®®®®®®®® <®- Screen Image: -¯> ¯¯¯¯¯¯¯¯¯¯¯¯¯¯¯¯¯¯¯¯¯¯¯¯¯¯¯¯');
    if (mem[$0000:$0449]=7) then vidseg:=$B000 else vidseg:=$B800;
    for y:=1 to 25 do
    begin
      s:='';
      for x:=1 to 80 do
      begin
        c:=chr(mem[vidseg:(160*(y-1)+2*(x-1))]);
        if (c=#0) then c:=#32;
        if ((x=wherex) and (y=wherey)) then c:=#178;
        if ((x<>80) or ((x=80) and (c<>#32))) then s:=s+c;
      end;
      writeln(t,s);
    end;
    writeln(t,'®®®®®®®®®®®®®®®®®®®®®®®®®®®®®®®®®®®®®®®*¯¯¯¯¯¯¯¯¯¯¯¯¯¯¯¯¯¯¯¯¯¯¯¯¯¯¯¯¯¯¯¯¯¯¯¯¯¯¯');
    close(t);

    freemem(fconfpk,2*maxuboards);    {Clear The Heap Space}
    freemem(mconfpk,2*maxboards);    {Clear The Heap Space}
    Dispose(cmdr);

    assign(f,LogPath+AllCaps(SoftwareFileName)+'.ERR'); rewrite(f); close(f); setfattr(f,dos.hidden);
    prfmsg('REVERROR',date+'~'+time);
    delay(750);
    term_ready(TRUE); remove_port; {removeint(modemr.comport);}
    writeln('¯¯¯ System error '+cstr(exitcode)+' at '+date+' '+time+' ®®®');
    if (exiterrors<>-1) then halt(exiterrors) else halt(254);
    {* CRITICAL ERROR ERRORLEVEL *}
  end;
end;

{ Run the menu command loop. }
Procedure MenuExec;
Var
  Dt    : LDateTimeRec;  { Calendar and clock fields }
  Cmd,s : String;  { Command text }
  I     : Integer;
  Aa,Abort,Next,Done:Boolean;  { Cancellation requested, Skip to the next entry, Loop exit flag }
Begin
  If (ExecFirst) then Begin
    ExecFirst:=FALSE;
    Cmd:=NewMenuCmd;
    NewMenuCmd:='';
  End Else MainMenuHandle(Cmd);

  if ((copy(cmd,1,2)='\\') and (thisuser.sl=255)) then begin
   domenucommand(done,copy(cmd,3,length(cmd)-2),newmenucmd);
   if (newmenucmd<>'') then cmd:=newmenucmd else cmd:='';
  end;

  If (Cmd=RegInfoChar) then begin
   If (Not Registered(TRUE)) then Halt Else prfmsg('REVPRC','');
   lastcommandgood:=TRUE;
  End
  else if ((cmd='=') and (cso)) then showmenucmds
  else if (cmd<>'') then begin
   newmenucmd:='';
   repeat domenuexec(cmd,newmenucmd) until (newmenucmd='');
  end;
end;

Var
  OvrPath         : String;  { Path to overlays }
  I,RCode         : Integer;  { Process exit status }
  ElapTime        : Real;  { Elapsed session time }
  NeedToHangup    : Boolean;  { Disconnect pending }
  SyStatF         : File of SystatRec;  { File of systat records }
  savemode        : integer;  { Saved mode }
Begin
  okscrollback:=false;  {Scrollback is off initially}
  beforeview:=false;    {Another Scrollback Boolean}

  usefossil:=false;
  if lastmode and 256 <> 0 then savemode:=256 else savemode:=lo(lastmode);
  textmode(co80);
  {Save the current textmode}

  exitsave:=exitproc;
  exitproc:=@errorhandle;

  MaxHeapSpace:=BBSMaxHeapSpace;
  checksnow:=TRUE; directvideo:=FALSE;

  useron:=FALSE; usernum:=0;
  getdir(0,start_dir);
{  start_dir:=GetEnv('REV'); }
  RegNodes:=0;

  For i:=1 to 4 do
   Case i of
    1:Ver[i]:='0';
    2:Ver[i]:='.';
    3:Ver[i]:='9';
    4:Ver[i]:='6';
   End;
  Ver[0]:=Chr(i);

  VerStatus:='á4'; {  VerStatus = RRelease áBeta àAlpha âGamma äSigma }

  For i:=1 to 10 do
   Case i of
     1:SoftwareName[i]:='R';
     2:SoftwareName[i]:='e';
     3:SoftwareName[i]:='v';
     4:SoftwareName[i]:='e';
     5:SoftwareName[i]:='l';
     6:SoftwareName[i]:='a';
     7:SoftwareName[i]:='t';
     8:SoftwareName[i]:='i';
     9:SoftwareName[i]:='o';
    10:SoftwareName[i]:='n';
   End;
  SoftwareName[0]:=Chr(i);

  For i:=1 to 8 do
   Case i of
    1:SoftwareFileName[i]:='R';
    2:SoftwareFileName[i]:='E';
    3:SoftwareFileName[i]:='V';
    4:SoftwareFileName[i]:='E';
    5:SoftwareFileName[i]:='L';
    6:SoftwareFileName[i]:='A';
    7:SoftwareFileName[i]:='T';
    8:SoftwareFileName[i]:='E';
   End;
  SoftwareFileName[0]:=Chr(i);

  For i:=1 to 12 do
   Case i of
    1:SoftwareInfo[i]:=' ';
    2:SoftwareInfo[i]:='B';
    3:SoftwareInfo[i]:='B';
    4:SoftwareInfo[i]:='S';
    5:SoftwareInfo[i]:=' ';
    6:SoftwareInfo[i]:='S';
    7:SoftwareInfo[i]:='y';
    8:SoftwareInfo[i]:='s';
    9:SoftwareInfo[i]:='t';
    10:SoftwareInfo[i]:='e';
    11:SoftwareInfo[i]:='m';
    12:SoftwareInfo[i]:='s';
   End;
  SoftwareInfo[0]:=Chr(i);

  For i:=1 to 70 do
    Case i of
      1:SoftwareRights[i]:='C';
      2:SoftwareRights[i]:='o';
      3:SoftwareRights[i]:='p';
      4:SoftwareRights[i]:='y';
      5:SoftwareRights[i]:='r';
      6:SoftwareRights[i]:='i';
      7:SoftwareRights[i]:='g';
      8:SoftwareRights[i]:='h';
      9:SoftwareRights[i]:='t';
     10:SoftwareRights[i]:=' ';
     11:SoftwareRights[i]:='(';
     12:SoftwareRights[i]:='C';
     13:SoftwareRights[i]:=')';
     14:SoftwareRights[i]:=' ';
     15:SoftwareRights[i]:='1';
     16:SoftwareRights[i]:='9';
     17:SoftwareRights[i]:='9';
     18:SoftwareRights[i]:='2';
     19:SoftwareRights[i]:='-';
     20:SoftwareRights[i]:='5';
     21:SoftwareRights[i]:=' ';
     22:SoftwareRights[i]:='G';
     23:SoftwareRights[i]:='a';
     24:SoftwareRights[i]:='r';
     25:SoftwareRights[i]:='y';
     26:SoftwareRights[i]:=' ';
     27:SoftwareRights[i]:='G';
     28:SoftwareRights[i]:='a';
     29:SoftwareRights[i]:='n';
     30:SoftwareRights[i]:='n';
     31:SoftwareRights[i]:=' ';
     32:SoftwareRights[i]:='a';
     33:SoftwareRights[i]:='n';
     34:SoftwareRights[i]:='d';
     35:SoftwareRights[i]:=' ';
     36:SoftwareRights[i]:='R';
     37:SoftwareRights[i]:='i';
     38:SoftwareRights[i]:='c';
     39:SoftwareRights[i]:='k';
     40:SoftwareRights[i]:=' ';
     41:SoftwareRights[i]:='H';
     42:SoftwareRights[i]:='a';
     43:SoftwareRights[i]:='d';
     44:SoftwareRights[i]:='s';
     45:SoftwareRights[i]:='a';
     46:SoftwareRights[i]:='l';
     47:SoftwareRights[i]:='l';
     48:SoftwareRights[i]:='.';
     49:SoftwareRights[i]:=' ';
     50:SoftwareRights[i]:=' ';
     51:SoftwareRights[i]:='A';
     52:SoftwareRights[i]:='l';
     53:SoftwareRights[i]:='l';
     54:SoftwareRights[i]:=' ';
     55:SoftwareRights[i]:='R';
     56:SoftwareRights[i]:='i';
     57:SoftwareRights[i]:='g';
     58:SoftwareRights[i]:='h';
     59:SoftwareRights[i]:='t';
     60:SoftwareRights[i]:='s';
     61:SoftwareRights[i]:=' ';
     62:SoftwareRights[i]:='R';
     63:SoftwareRights[i]:='e';
     64:SoftwareRights[i]:='s';
     65:SoftwareRights[i]:='e';
     66:SoftwareRights[i]:='r';
     67:SoftwareRights[i]:='v';
     68:SoftwareRights[i]:='e';
     69:SoftwareRights[i]:='d';
     70:SoftwareRights[i]:='.';
    End;
  SoftwareRights[0]:=Chr(i);

  For i:=1 to 62 do
    Case i of
      1:SoftwareTeam[i]:='A';
      2:SoftwareTeam[i]:='d';
      3:SoftwareTeam[i]:='d';
      4:SoftwareTeam[i]:='i';
      5:SoftwareTeam[i]:='t';
      6:SoftwareTeam[i]:='i';
      7:SoftwareTeam[i]:='o';
      8:SoftwareTeam[i]:='n';
      9:SoftwareTeam[i]:='a';
     10:SoftwareTeam[i]:='l';
     11:SoftwareTeam[i]:=' ';
     12:SoftwareTeam[i]:='C';
     13:SoftwareTeam[i]:='o';
     14:SoftwareTeam[i]:='d';
     15:SoftwareTeam[i]:='i';
     16:SoftwareTeam[i]:='n';
     17:SoftwareTeam[i]:='g';
     18:SoftwareTeam[i]:=' ';
     19:SoftwareTeam[i]:='a';
     20:SoftwareTeam[i]:='n';
     21:SoftwareTeam[i]:='d';
     22:SoftwareTeam[i]:=' ';
     23:SoftwareTeam[i]:='S';
     24:SoftwareTeam[i]:='u';
     25:SoftwareTeam[i]:='p';
     26:SoftwareTeam[i]:='p';
     27:SoftwareTeam[i]:='o';
     28:SoftwareTeam[i]:='r';
     29:SoftwareTeam[i]:='t';
     30:SoftwareTeam[i]:=' ';
     31:SoftwareTeam[i]:='b';
     32:SoftwareTeam[i]:='y';
     33:SoftwareTeam[i]:=' ';
     34:SoftwareTeam[i]:='J';
     35:SoftwareTeam[i]:='e';
     36:SoftwareTeam[i]:='f';
     37:SoftwareTeam[i]:='f';
     38:SoftwareTeam[i]:=' ';
     39:SoftwareTeam[i]:='R';
     40:SoftwareTeam[i]:='o';
     41:SoftwareTeam[i]:='u';
     42:SoftwareTeam[i]:='t';
     43:SoftwareTeam[i]:='l';
     44:SoftwareTeam[i]:='e';
     45:SoftwareTeam[i]:='d';
     46:SoftwareTeam[i]:='g';
     47:SoftwareTeam[i]:='e';
     48:SoftwareTeam[i]:=' ';
     49:SoftwareTeam[i]:='a';
     50:SoftwareTeam[i]:='n';
     51:SoftwareTeam[i]:='d';
     52:SoftwareTeam[i]:=' ';
     53:SoftwareTeam[i]:='M';
     54:SoftwareTeam[i]:='i';
     55:SoftwareTeam[i]:='k';
     56:SoftwareTeam[i]:='e';
     57:SoftwareTeam[i]:=' ';
     58:SoftwareTeam[i]:='W';
     59:SoftwareTeam[i]:='o';
     60:SoftwareTeam[i]:='o';
     61:SoftwareTeam[i]:='d';
     62:SoftwareTeam[i]:='.';
    End;
  SoftwareTeam[0]:=Chr(i);


  For i:=1 to 4 do
   Case i of
    1:DateInfo[i]:='1';
    2:DateInfo[i]:='9';
    3:DateInfo[i]:='9';
    4:DateInfo[i]:='5';
   End;
  DateInfo[0]:=Chr(i);

  ovrinit(SoftwareFileName+'.OVR');
  ovrpath:=fsearch(SoftwareFileName+'.OVR',getenv('PATH'));
  if (ovrresult<>ovrok) then
  begin
    clrscr; writeln('Critical error: Overlay manager error.'); halt(1);
  end;
  if (systat.EMS_Overlay) then
  begin
    ovrinitems; if (ovrresult=ovrok) then overlayinems:=TRUE;
  end;
  ovrsetbuf(ovrmaxsize); ovrsetretry(ovrmaxsize div 2);

  InitParameters;

  If Exist(Start_Dir+'\'+SoftwareFileName+'.DAT') then Assign(systatf,Start_Dir+'\'+SoftwareFileName+'.DAT')
  Else Assign(systatf,GetEnv('REV')+'\'+SoftwareFileName+'.DAT');
  {$I-} Reset(systatf); {$I+}
  If (ioresult<>0) then
  begin
    writeln;
    writeln('The '+AllCaps(SoftwareFileName)+'.DAT file can not be found.  This file');
    writeln('is absolutely necessary for the system to operate!!'^G^G);
    if (exiterrors<>-1) then halt(exiterrors) else halt(254);
  end else begin
    {$I-} read(systatf,systat); {$I+}
    close(systatf);
  end;

(*
  If (RegisteredNodes>0) then begin
   If Systat.MultiLine then begin
    If Not ExistDir(Start_Dir+'\LINE'+cstr(NodeNumber)) then begin
     WriteLn;
     WriteLn('Node Directory for specified line does not exist!');
     WriteLn('Please Create the Directory '+Start_Dir+'\LINE'+cstr(NodeNumber));
     WriteLn(' in order to operate under this node address.'^G^G);
     Halt;
    End;
   End;
  End
*)

  init;

  if (packbasesonly) then
  begin
    InitializeVars;
    ShellDOS('REVMAIL PACK',rcode);
    thisuser.ac:=thisuser.ac-[pause];
    prfmsg('REVPACK','');
    cursoron(TRUE); halt(0);
  end;
  mailread:=FALSE; smread:=FALSE;
  needtohangup:=wascriterr;           { hang up if critical error last call! }

  blankcmnds; {Clears BBS/Modem response windows}

  AddBBSMessage(' '+softwarename+' BBS Fired Up!',false);
  if localioonly then addbbsmessage(' Local I/O only specified',false);

  repeat
    if okscrollback then begin      {Get rid of scrollback shit from memory}
      okscrollback:=false;
      freemem(scrlpt,65520);
      freemem(scrlatpt,65520);
    end;

    write_msg:=FALSE;
    wantout:=not systat.localscreensec;
    checksnow:=systat.cgasnow;

    ClearNodeFiles('','Waiting for a Call...');
    WaitForCall(NeedToHangup);

    needtohangup:=FALSE;

    useron:=FALSE; usernum:=0;
    if (not doneday) then begin
      if (getuser) then newuser;
      if (not hangup) then begin
        macok:=TRUE;
        if (not hangup) then begin
          logon;
          with thisuser do begin
            newdate:=laston;
            NodeUpDate(getmsg('NDAVL4PG',''));
            board:=1; fileboard:=0;
          end;

          batchtime:=0.0; numbatchfiles:=0; numubatchfiles:=0; hiubatchv:=0;

          menustackptr:=0; for i:=1 to 8 do menustack[i]:='';

          last_menu:=Systat.AllStartMenu+'.MNU';

          if (not exist(systat.menupath+last_menu)) then begin
            sysoplog('"'+allcaps(systat.menupath)+last_menu+'" is MISSING.  Loaded TOP.MNU instead.');
            last_menu:='TOP.MNU';
          end;
          curmenu:=systat.menupath+last_menu; readin;

          if (novice in thisuser.ac) then chelplevel:=2 else chelplevel:=1;
        end;

        newmenucmd:=''; i:=1;

        while ((i<=noc) and (newmenucmd='')) do begin
          if (cmdr^[i].ckeys='FIRSTCMD') then
            if (aacs(cmdr^[i].acs)) then newmenucmd:='FIRSTCMD';
          inc(i);
        end;
        execfirst:=(newmenucmd='FIRSTCMD');

        while (not hangup) do menuexec;    {*** main BBS loop ***}
      end;

      if (quitafterdone) then
      begin
        elevel:=exitnormal; hangup:=TRUE; doneday:=TRUE; needtohangup:=TRUE;
      end;
      logoff;
      if (not doneday) then sl1(#3#3+'Logoff '+#3#5+'['+dat+']');

      if (textrec(sysopf1).mode=fmoutput) then
      begin
        {$I-} close(sysopf1); {$I+}
        if (ioresult<>0) then writeln('Errors closing SLOGxxxx.LOG');
      end;

      if ((com_carrier) and (not doneday)) then
        if (connectspd<>'KB') and (not KeepCarrier) then needtohangup:=TRUE
        else needtohangup:=FALSE;
      if (enddayf) then endday;
      enddayf:=FALSE;
    end;
  until (doneday);
  reset(sysopf); close(sysopf);

  If (needtohangup) Then
    HangupPhoneLine;

  term_ready(TRUE);
  remove_port;

  ClearNodeFiles('','Inactive...');

  if savemode <> 256 then textmode(savemode) else textmode(co80+font8x8);
  {restore old textmode}

  freemem(fconfpk,2*maxuboards);    {Clear The Heap Space}
  freemem(mconfpk,2*maxboards);     {Clear The Heap Space}
  Dispose(cmdr);

  textcolor(7); clrscr; textcolor(15);
  Gotoxy(8,10);
  Writeln(softwarename+' BBS - Exiting with ERRORLEVEL ',elevel,' / '+date+' / '+time);
  GotoXy(1,22);
  TextColor(7);
  Halt(elevel);
End.
