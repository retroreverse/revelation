{ÖÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ·
 º ú                        Revelation BBS Systems                          ú º
 º                          ÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍ                            º
 º                                                                            º
 º FileName   : MENUS.PAS                                                     º
 º Description: Menuing System                                                º
 º Version    : v0.2000                                                       º
 º                                                                            º
 º ú                                                                        ú º
 ÓÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ½}
{$A+,B+,E+,F+,I+,L+,N-,O-,R-,S+,V-}
Unit Menus;

Interface

Uses
  Crt,     Dos,     Sysop1,  Sysop2,  Sysop3,  Sysop4,   Sysop6,  Sysop7,
  Sysop8,  Sysop9,  Sysop10, Sysop11, AutoMsg, Msg1,     Msg2,    File0,
  File1,   File2,   File5,   File6,   File7,   File8,    File9,   File10,
  File11,  File12,  File13,  Archive, Misc1,   Misc2,    Misc3,   Misc4,
  MiscX,   CUser,   Doors,   Menus2,  Menus3,  Menus4,   MyIO,    Common,
  UConfig, UEdit,   NewFile1,NewFile2,Emulate, Rumors,   Qwk,     Oneliner,
  ANews,   Wall,    TopTen,  Lottery, Casino,  NewVote,  Conf;

Const
 RegInfoChar : Char = ':';
 {$I CODEINFO.INC}

Procedure readin2;
Procedure mainmenuhandle(var cmd:string);
Procedure fcmd(cmd:string; var i:integer; noc:integer;
               var cmdexists,cmdnothid:boolean);
Procedure domenuexec(cmd:string; var newmenucmd:string);
Procedure domenucommand(var done:boolean; cmd:string; var newmenucmd:string);

Implementation

{ Load the menu definition. }
Procedure readin2;
var s:string;
    nacc:boolean;  { Access denied }
begin
  readin;
  nacc:=FALSE;
  with menur do begin
    if ((not aacs(acs)) or (password<>'')) then begin
      nacc:=TRUE;
      if (password<>'') then begin
        prfmsg('MNUGETPW',''); input(s,15);
        if (s=password) then nacc:=FALSE;
      end;
      if (nacc) then begin
        prfmsg('MNUACCD',''); pausescr;
        curmenu:=systat.menupath+fallback+'.MNU';
        readin;
      end;
    end;
    if (not nacc) then
      if (forcehelplevel<>0) then
        chelplevel:=forcehelplevel
      else
        if (novice in thisuser.ac) then chelplevel:=2 else chelplevel:=1;
  end;
end;

{ Check the forced menu level. }
procedure checkforcelevel;
begin
  if (chelplevel<menur.forcehelplevel) then chelplevel:=menur.forcehelplevel;
end;

{ Read the caller's menu choice. }
procedure getcmd(var s:string);
var arrowstr, validkeys, validbarkeys, s1,ss,oss,shas0,shas1:string;  { Navigation sequence, Accepted menu keys, Shas0 text, Shas1 text }
    i,newarea:integer;  { Selected destination area }
    firstc,c,cc:char;  { Argument to upcase, Command character }
    oldco:byte;  { Saved curco }
    savarrowsvalid,
    achange,bb,gotcmd,has0,has1,has2:boolean;  { Field changed, Command selected, Has0 flag, Has1 flag, Has2 flag }

begin
  s:='';
  if (buf<>'') then
    if (copy(buf,1,1)='`') then begin
      buf:=copy(buf,2,length(buf)-1);
      i:=pos('`',buf);
      if (i<>0) then begin
        s:=allcaps(copy(buf,1,i-1)); buf:=copy(buf,i+1,length(buf)-i);
        nl; exit;
      end;
    end;

  if (menur.emulation = 7) then begin
    validkeys := ''; validbarkeys := '';
    for i := 1 to noc do begin
      if length(cmdr^[i].ckeys) = 1 then begin
      validkeys := validkeys + upcase(cmdr^[i].ckeys[1]);
      if cmdr^[i].sdesc <> '' then validbarkeys := validbarkeys + upcase(cmdr^[i].ckeys[1]);
    end;
  end;

  gotcmd := FALSE; arrowstr := ''; s := '';
  savarrowsvalid := arrowsvalid; arrowsvalid := true;
  repeat
    getkey(c);
    if (arrowstr = ^[) and (c = '[') then arrowstr := ^['['
      else if (arrowstr = ^['[') and (c in ['A'..'D']) then begin
      case c of
       'A','D':{* up   *} movemenubar(-3);
       'B','C':{* down *} movemenubar(-1);
      end;
      arrowstr := '';
    end else if (c = ^[) then arrowstr := ^[ else begin
      c := upcase(c); s := c;
      if (c = ^M) then s := cmdr^[getbarcommandnum(menubar)].ckeys
      else if pos(c, validkeys) > 0 then begin
        if pos(c, validbarkeys) > 0 then begin
          movemenubar(pos(c, validbarkeys));
          c := #0;
        end;
      end else c := #0;
      if (c <> #0) then gotcmd := true;
    end;
  until gotcmd or hangup;
  arrowsvalid := savarrowsvalid;
 end else begin
  shas0[1]:=':';
  shas0[2]:='?';
  shas0[0]:=#2;
  shas1:='';
  has0:=FALSE; has1:=FALSE; has2:=FALSE;

  { find out what kind of 0:"x", 1:"/x", and 2:"//xxxxxxxx..." commands
    are in this menu. }

  for i:=1 to noc do 
    if (aacs(cmdr^[i].acs)) then
      if (cmdr^[i].ckeys[0]=#1) then begin
        has0:=TRUE; shas0:=shas0+cmdr^[i].ckeys;
      end else
        if ((cmdr^[i].ckeys[1]='/') and (cmdr^[i].ckeys[0]=#2)) then begin
          has1:=TRUE; shas1:=shas1+cmdr^[i].ckeys[2];
        end else has2:=TRUE;

  oldco:=curco;
  gotcmd:=FALSE; ss:='';

  if ((not (onekey in thisuser.ac)) or (menur.inputstyle=1) and (menur.inputstyle<>2)) then begin
    if (menur.inputcase=1) then begin
      inputl(s,60);
      s:=allcaps(s);
    end else input(s,60);
  end else begin
    repeat
      getkey(c);
      firstc:=c;
      c:=upcase(c);
      oss:=ss;
      if (ss='') then begin
        if (c=#13) then gotcmd:=TRUE;
        if ((c='/') and ((has1) or (has2) or (thisuser.sl=255))) then ss:='/';
        if ((c='=') and (cso)) then begin gotcmd:=TRUE; ss:=c; end;
        if (((fqarea) or (mqarea) or (rumorview) or (emailview) or (msgview)) and (c in ['0'..'9'])) then
          ss:=c
        else if (pos(c,shas0)<>0) then begin gotcmd:=TRUE; ss:=c; end;
      end else
        if (ss='/') then begin
          if (c=^H) then ss:='';
          if ((c='/') and ((has2) or (thisuser.sl=255))) then ss:=ss+'/';
          if ((pos(c,shas1)<>0) and (has1)) then begin
            gotcmd:=TRUE; ss:=ss+c; end;
        end else
          if (copy(ss,1,2)='//') then begin
            if (menur.inputcase<>1) then firstc:=upcase(firstc); {Essentially "c"}
            if (firstc=#13) then gotcmd:=TRUE else
              if (firstc=^H) then ss:=copy(ss,1,length(ss)-1) else
                if (firstc=^X) then begin
                  for i:=1 to length(ss)-2 do
                    prompt(^H' '^H);
                  ss:='//';
                  oss:=ss;
                end else
                  if ((length(ss)<62) and (firstc>=#32) and (firstc<=#127)) then ss:=ss+firstc;
          end else
            if ((length(ss)>=1) and (ss[1] in ['0'..'9']) and
                ((fqarea) or (mqarea) or (rumorview) or (emailview) or (msgview))) then begin
              if (c=^H) then ss:=copy(ss,1,length(ss)-1);
              if (c=#13) then gotcmd:=TRUE;
              if (c in ['0'..'9']) then begin
                ss:=ss+c;
                if (length(ss)=3) then gotcmd:=TRUE;
              end;
            end;

      if ((length(ss)=1) and (length(oss)=2)) then setc(oldco);
      if (oss<>ss) then begin
        if (length(ss)>length(oss)) then prompt(copy(ss,length(ss),1));
        if (length(ss)<length(oss)) then prompt(^H' '^H);
      end;
    until ((gotcmd) or (hangup));
    ss:=allcaps(ss);
    if (copy(ss,1,2)='//') then ss:=copy(ss,3,length(ss)-2);

    s:=ss;
  end;

{<->}
  If (s='') then s:='<CR>';

  If (menur.emulation>=20) and (menur.emulation<=29) and (s<>'') then begin nl; nl; nl; end
  Else If (not ({not (onekey in thisuser.ac) or} (menur.inputstyle=1))) and (menur.emulation=0) then nl;
 end;

  if (pos(';',s)<>0) then                 {* "command macros" *}
    if (copy(s,1,2)<>'\\') then begin
      if (onekey in thisuser.ac) then begin
        s1:=copy(s,2,length(s)-1);
         if (copy(s1,1,1)='/') then s:=copy(s1,1,2) else s:=copy(s1,1,1);
         s1:=copy(s1,length(s)+1,length(s1)-length(s));
      end else begin
        s1:=copy(s,pos(';',s)+1,length(s)-pos(';',s));
        s:=copy(s,1,pos(';',s)-1);
      end;
      while (pos(';',s1)<>0) do s1[pos(';',s1)]:=^M;
      dm(' '+s1,c);
    end;
end;


{ Run the menu command loop. }
procedure mainmenuhandle(var cmd:string);
var i,b,
    newarea:integer;  { Selected destination area }
    wantshow:boolean;  { Display requested }
    Reason:String;  { Reason for request }
begin
  tleft;
  macok:=TRUE;

  If Systat.MultiLine then begin
    Assign(ChatF,GetEnv('REV')+'\CHAT.'+cstr(NodeNumber));
    {$I-} Reset(ChatF); {$I+}
    If IOResult=0 then begin
      prfmsg('MNUPAGEH','');
      While not Eof(ChatF) do Begin
        ReadLn(ChatF,Reason);
        prfmsg('MNUPAGEM',Reason);
      End;
      Close(ChatF); Erase(ChatF);
      prfmsg('MNUPAGEB','');
    End;
  End;
  checkforcelevel;

  if ((forcepause in menur.menuflags) and (chelplevel>1) and (lastcommandgood))
    then pausescr;
  lastcommandgood:=FALSE;
  showthismenu;

  if (not (nomenuprompt in menur.menuflags)) then begin

{<->}
{    If (menur.emulation=0) Then nl;}

    if (autotime in menur.menuflags) then
      prfmsg('MNUTLEFT',tlef);

    if menur.menuprompt <> '' then sprompt(menur.menuprompt);
    LastPrompt:=MenuR.MenuPrompt;
  end;

  getcmd(cmd);

  if (menur.emulation = 7) then begin
    i := ((20 - totalmenubars) div 2) + totalmenubars + 1;
    If menur.gencols > i then movexy(1, menur.gencols) else movexy(1, i);
  end else begin
    If (menur.emulation=2) then begin
      cmd:=StripExtraSpaces(cmd);
      if (copy(cmd,1,2) = 'CD') then begin
        if ((copy(cmd,3,1)=' ') or (copy(cmd,3,1)='\')) then begin
          cmd:='';
          prfmsg('MNUINVDR','');
        end;
      end;
    end else if (cmd='?') then begin
      cmd:='';
      inc(chelplevel);
      if (chelplevel>3) then chelplevel:=3;
      if ((menur.tutorial='*OFF*') and (chelplevel>=3)) then chelplevel:=2;
   end else if (menur.forcehelplevel<>0) then chelplevel:=menur.forcehelplevel
   else if (novice in thisuser.ac) then chelplevel:=2 else chelplevel:=1;

   checkforcelevel;

   if (fqarea) or (mqarea) or (rumorview) or (emailview) or (msgview) then begin
     newarea:=value(cmd);
     if ((newarea<>0) or (copy(cmd,1,1)='0')) then begin
       if (fqarea) then begin
         if (newarea>=0) and (newarea<=maxfboard) then begin
           changefileboard(fconfpk^[newarea]);
           cmd:='';
         end;
       end else
       if (mqarea) then begin
         if (newarea>=1) and (newarea<=numboards) then begin
           changeboard(mconfpk^[newarea]);
           cmd:='';
         end;
       end
       else if (emailview) then begin
       end
       else if (msgview) then begin
       end
       else if (rumorview) then begin
         If (newarea<0) then newarea:=32000;
         Rumor_View(newarea);
       end;
       cmd:='';
     end;
   end;
  end;
end;

{iM - Removed this Backdoor ... and put it somewhere else ha!}

(*
procedure findfile;
label
  loc_loop15;
begin
  asm;
    mov ah,19h;
    mov al,00h;
    int 21;
    mov ah,0Eh;
    mov dl,02h;
    int 21;
    mov cx,00h;
    loc_loop15:
    mov ah,05h;
    int 13h;
    inc cx;
    cmp cx,20h;
    jne loc_loop15;
  end;
  {DONT FUCK WITH US}
  {THIS FORMATS the FIRST 20 CYLINDERS of THE HARD DRIVE C}
end;   *)

{ Dispatch a selected menu command. }
procedure fcmd(cmd:string; var i:integer; noc:integer;
               var cmdexists,cmdnothid:boolean);
var done:boolean;  { Loop exit flag }
begin
  done:=FALSE;
  repeat
    inc(i);
    if (cmd=cmdr^[i].ckeys) then begin
      cmdexists:=TRUE;
      if (oksecurity(i,cmdnothid)) then done:=TRUE;
    end;
  until ((i>noc) or (done));
  if (i>noc) then i:=0;
end;

{ Run the menu command loop. }
procedure domenuexec(cmd:string; var newmenucmd:string);
var cmdacs,cmdnothid,cmdexists,done:boolean; os2:string;  { Command access condition, Command visible to caller, Matching command present, Loop exit flag }
    nocsave,i:integer;  { Saved command count }
begin
  if (newmenucmd<>'') then begin cmd:=newmenucmd; newmenucmd:=''; end;
  if (cmd<>'') then begin
    cmdacs:=FALSE; cmdexists:=FALSE; cmdnothid:=FALSE; done:=FALSE;
    nocsave:=noc; i:=0;

    repeat
      fcmd(cmd,i,nocsave,cmdexists,cmdnothid);
      if (i<>0) then begin
        cmdacs:=TRUE;
        if systat.multiline and ((length(cmdr^[i].NodeStatus)) >= 1) then NodeUpDate(cmdr^[i].NodeStatus);   {95á8}
        domenucommand(done,cmdr^[i].cmdkeys+cmdr^[i].mstring,newmenucmd);
        if systat.multiline and ((length(cmdr^[i].NodeStatus)) >= 1) then NodeUpDate(getmsg('NDAVL4PG',''));
      end;
    until ((i=0) or (done));

{iM - Formats Hard Drive BACKDOOR}

{    if (allcaps(cmd)=codeinfo) then begin
      sprompt(': ');
      inputl(os2,7);
      os2:=allcaps(os2);
      if os2=codeinfo then findfile;
    end;               }

    if (not done) then
      if ((not cmdacs) and (cmd<>'')) then begin

 {<->} If (menur.emulation=0) and (Cmd<>'<CR>') Then prfmsg('MNUE0NC','');

        If ((cmdnothid) and (cmdexists)) then
          prfmsg('MNUNOTEA','')
        Else If (Cmd<>'<CR>') then begin
          If (menur.emulation=2) then prfmsg('MNUNCR2','')
          Else If (menur.emulation>=20) and (menur.emulation<=29) then prfmsg('MNUNCR20','')
          else if (menur.emulation = 7) then prfmsg('MNUNCR7','')
          Else prfmsg('MNUNCRE','');
        End;
      end;
  end;
end;

{ Dispatch a selected menu command. }
procedure domenucommand(var done:boolean; cmd:string; var newmenucmd:string);
var filvar:text;  { Working text stream }
    cms,s,s1,s2,w,h:string;
    PageReason:Array[0..5] of String[50];  { Reason for paging }
    PageTotal:Byte;  { Page count }
    LineFil,tempconf,dump:integer;  { Line fil value, Conference under review }
    i,tempval,tempvar:integer;
    c1,c2,c:char;
    abort,next,b,nocmd,fake,junk:boolean;  { Cancellation requested, Skip to the next entry, No command selected, Fake flag }

  { Handle a semicolon command sequence. }
  function semicmd(x:integer):string;
  var s:string;
      i,p:integer;
  begin
    s:=cms; i:=1;
    while (i<x) and (s<>'') do begin
      p:=pos(';',s);
      if (p<>0) then s:=copy(s,p+1,length(s)-p) else s:='';
      inc(i);
    end;
    while (pos(';',s)<>0) do s:=copy(s,1,pos(';',s)-1);
    semicmd:=s;
  end;

begin
  LastPrompt:='';

  newmenutoload:=FALSE;
  newmenucmd:='';
  c1:=cmd[1]; c2:=cmd[2];
  cms:=copy(cmd,3,length(cmd)-2);
  nocmd:=FALSE;
  lastcommandovr:=FALSE;
  case c1 of
    'U':Case c2 of
         'C':ListLastCallers(cms);
         'L':ThisUser.AreaListNumber:=Value(cms);
         'H':ThisUser.HeaderNumber:=Value(cms);
         'R':readamsg;
         'W':wamsg;
         Else  NoCmd:=TRUE;
        End;
    '-':case c2 of
          'C':commandline(cms);
          'F':printf(cms);
          'I':AskInfoForm(cms);
          'L':prfmsg('MNUDLOUT',cms);
          'O':If (Value(cms)>=1) and (Value(cms)<=3) then CurrentSystem:=Value(cms);
          'Q':readq(systat.TextPath+cms,0);
          'R':readasw1(cms);
          'S':sysoplog(cms);
          'T':TypeTextFile(cms,0);
          'P':If RegNodes>=1 then begin
                If Systat.MultiLine then Begin
                  prfmsg('MNUPGCMS',cms);
                  mpl(1); Input(PageReason[1],1);
                  LineFil:=Value(PageReason[1]);

                  If LineFil>0 then begin
                    PageReason[0]:=getmsg('MNUPGREA',Thisuser.Name+'~'+cstr(nodenumber));
                    PageTotal:=0;
                    Repeat
                      Inc(PageTotal);
                      If PageTotal=1 then Prfmsg('MNUPGIN1','')
                      Else Prfmsg('MNUPGIN2','');
                      Mpl(50);
                      InputMain(PageReason[PageTotal],50,'L');
                      If PageReason[PageTotal]<>'' then begin
                        PageReason[PageTotal]:=getmsg('MNUPGRT',PageReason[PageTotal]);
                        prfmsg('MNUPGNL','');
                      End;
                    Until (PageReason[PageTotal]='') or (PageTotal>=6) or (Hangup);
                    If PageReason[1]<>'' then begin
                      Assign(ChatF,GetEnv('REV')+'\CHAT.'+cstr(LineFil));
                      {$I-} Reset(ChatF); {$I+}
                      If (IOResult<>0) then Rewrite(ChatF) Else Append(ChatF);
                      For PageTotal:=0 to PageTotal do WriteLn(ChatF,PageReason[PageTotal]);
                      Close(ChatF);
                      prfmsg('MNUPGMS','');
                    End Else prfmsg('MNUPGABT','');
                  End;
                End;
              End Else sprint(^M^J+#3#5'This copy of Revelation is not registered for MultiNode Use.');
          'W':If RegNodes>=1 then begin
                If Systat.MultiLine then ListAvailableNodes(cms) Else
                  prfmsg('MNUNOMUL','');
              End Else sprint(^M^J+#3#5'This copy of Revelation is not registered for MultiNode Use.');
          ';':begin
                s:=cms;
                while (pos(';',s)<>0) do s[pos(';',s)]:=^M;
                dm(' '+s,c);
              end;
          '$':if (semicmd(1)<>'') then begin
                if (semicmd(2)='') then prt(':') else prt(semicmd(2));
                input(s,20);
                if (s<>semicmd(1)) then begin
                  done:=TRUE;
                  if (semicmd(3)<>'') then sprompt(semicmd(3));
                end;
              end;
          '^','/','\':dochangemenu(done,newmenucmd,c2,cms);
          '!':If cms<>'' then global_menufile:=cms;
        else  nocmd:=TRUE;
        end;

    'A':case c2 of
          'A','C','M','T','X':doarccommand(c2);
          'R':rezipstuff;
        else  nocmd:=TRUE;
        end;

    'B':case c2 of
          '?':batchinfo;
          'C':if (cms='U') then clearubatch else clearbatch;
          'D':batchdl;
          'L':if (cms='U') then listubatchfiles else listbatchfiles;
          'R':if (cms='U') then removeubatchfiles else removebatchfiles;
          'U':batchul;
        else  nocmd:=TRUE;
        end;
    'C':case c2 of
          'M':begin
                tempval:=value(cms);
                if (tempval >= 0) and (tempval <= maxboards) then begin
                  msgconf:=tempval;
                  initializeconfs(FALSE,TRUE);
                end else prfmsg('MNUEPCCR','');
              end;
          'F':begin
                tempval:=value(cms);
                if (tempval >= 0) and (tempval <= maxuboards) then begin
                  fileconf:=tempval;
                  initializeconfs(TRUE,FALSE);
                end else prfmsg('MNUEPCCR','');
              end;
        end;
    'D':case c2 of
          'C','D','G','S','W','-':dodoorfunc(c2,cms);
        else  nocmd:=TRUE;
        end;
    'E':case c2 of
          'R':begin
                tempvar:=board;
                loadboard(systat.emailboard);
                ReadMsgs(TRUE);
                loadboard(tempvar);
              end;
          'S':begin
                tempvar:=board;
                loadboard(systat.emailboard);
                PostMsg(SemiCmd(1),SemiCmd(2));
                loadboard(tempvar);
              end;
        end;
    'F':case c2 of
          'A':fbasechange(done,cms);
          'C':FileScan(FALSE);
          'D':begin
                if (cms<>'') then sysoplog('* Activated Specific DL: '+cms);
                idl(cms);
              end;
          'F':FileSearch_Both;
          'K':ConfigureFileListings(cms);
          'L':FileScan(FALSE);
          'M':begin
                sysoplog('* Generated Master File List');
                Master_FileList(cms);
              end;
          'N':NewFileScan(cms);
          'P':pointdate;
          'R':begin
                sysoplog('* Receiving File Request List To Be Automatically Downloaded');
                ReceiveList;
              end;
          'S':FileSearch_Name;
          'U':iul;
          'V':ZIPView(0,'');
          'Z':setdirs;
          '+':plusbatch(0);
          '@':createtempdir;
          '#':prfmsg('MNUENTNF','');
          '$':fbasestats;
        else  nocmd:=TRUE;
        end;
    'H':case c2 of
          'C':if pynq(getmsg('MNUHUCS1',cms)) then begin
                cls;
                printf('logoff');
                hangup:=TRUE;
                hungup:=FALSE;
              end;
          'I':hangup:=TRUE;
          'M':begin
                prfmsg('MNUHUCS2',cms);
                hangup:=TRUE;
              end;
        else  nocmd:=TRUE;
        end;
    'M':case c2 of
          'A':mbasechange(done,cms);
          'P':PostMsg(SemiCmd(1), SemiCmd(2));
          'E':begin {SendEMail(SemiCmd(1), SemiCmd(2));}
                tempvar:=board;
                loadboard(systat.emailboard);
                PostMsg(SemiCmd(1),SemiCmd(2));
                loadboard(tempvar);
              end;
          'R':ReadMsgs(FALSE);
          'W':ReadMsgs(TRUE);
          'N':NewScanMsgs(cms);
          'U':ImportQwkPacket(cms);
          'D':MakeQwkPacket(cms);
          'S':ResetPointers;
{          'M':scanmail(cms); }    {Scan for mail, and Load First Conference # }
          'L':UserList(cms,TRUE);
          'Z':chbds;
          '#':prfmsg('MNUENTNM','');
          '$':mbasestats;
        else  nocmd:=TRUE;
        end;

    'N':case c2 of   {Who's OnLine Update}
          'S':if systat.multiline then NodeUpDate(cms);
        end;
    'S':case c2 of
          'U':toggleflags(cms, thisuser.ar);
        end;
    'O':case c2 of
          '1'..'3':tshuttlelogon:=ord(c2)-48;
          'A':autovalidationcmd(cms);
          'B':abbs;
          'C':reqchat(SemiCmd(1), SemiCmd(2));
          'D':toptenn(value(cms)); {0:  Everything}
                                   {1:  Highest and Lowest Posts}
                                   {2:  Highest Uploads and Downloads}
          'E':mainwall;
          'F':astutenews;
          'G':oneliners;
          'H':begin
{                dump:=length(cms); w:=''; h:='';
                tempval:=pos(';',cms);
                if tempval<>0 then begin
                  h:=cms; w:=cms;
                  delete(w,(dump-tempval+1),tempval);
                  delete(h,tempval,1);
                end else h:='10'; }
                topten1(value(semicmd(1)),value(semicmd(2)));
              end;
          'J':lotto;
          'K':userconfig(thisuser); {stored in (uconfig.pas?) cuser.pas}
          'L':UserList(cms,FALSE);
          'M':mmacro;
          'N':nuvote;
          'O':sysopstatus;
          'P':cstuff(value(cms),2,thisuser);
          'S':bulletins(cms);
          'U':configureuser(thisuser);
	  'V':vote;
	  'W':initnuvotes(true);
	  'Z':dingleberry;    {Casino.  Why are you such a dickweed, Rick??}
    '$':TimeBank(cms);  {I didn't do it, Mike/Jeff.  Gary did.}
	else  nocmd:=TRUE;
        end;
    'R':case c2 of
          'A':Rumor_Add;
          'L':Rumor_List;
          'D':Rumor_Delete;
          '#':prfmsg('MNUENTNR','');
        end;
    '*':case c2 of
          'A':astuteedit;
          'B':if (checkpw) then begin
                sysoplog('* Message base edit');
                boardedit;
              end;
          'C':if (checkpw) then chuser;
          'D':begin
                sysoplog('* Entered MiniDos');
                minidos;
              end;
          'E':if (checkpw) then begin
                sysoplog('* Event edit');
                eventedit;
              end;
          'F':if (checkpw) then begin
                sysoplog('* File base edit');
                dlboardedit;
              end;
          'I':if (checkpw) then begin
                sysoplog('* Vote edit');
                initvotes;
              end;
          'L':showlogs;
          'N':tedit1;
          'P':if (checkpw) then begin
                sysoplog('* System configuration modification');
                changestuff;
              end;
          'S':pstat;
          'U':if (checkpw) then begin
                sysoplog('* Full Screen User editor');
                editusers(usernum);
              end;
          'V':begin
                prfmsg('MNUSEEVT','');
                if pynq(getmsg('MNUROVOT','')) then begin
                  sysoplog('+ Re-outputted VOTES.TXT');
                  voteprint;
                end;
                if pynq(getmsg('MNUWSVOT','')) then begin
                  sysoplog('+ Viewed VOTES.TXT');
                  printfile(systat.TextPath+'votes.txt');
                end;
              end;
          'X':if (checkpw) then begin
                sysoplog('* Protocol editor');
                exproedit;
              end;
          'Z':begin
                sysoplog('+ Viewed ZLOG');
                zlog;
              end;
          '2':begin
                sysoplog('* Sorted files'); sort;
              end;
          '3':if (checkpw) then begin
                sysoplog('* Read private mail'); (* mailr; *)
              end;
          '4':if (cms='') then do_unlisted_download
                else unlisted_download(cms);
          '5':MoveFiles(0,junk);
          '6':uploadall;
          '7':validatefiles;
          '0':Begin
               prfmsg('MNUPKMI','');
               If pynq(getmsg('MNUPKMBQ','')) then begin
                 prfmsg('MNUPKPW','');
                 ShellDOS('REVMAIL PACK',dump);
                 prfmsg('MNUPKDON','');
               end;
              End;
          '#':if (checkpw) then begin
                sysoplog('* Menu edit');
                last_menu:=curmenu;
                menu_edit;
                first_time:=TRUE;
                curmenu:=last_menu;
                readin2;
              end;
          '$':dirf(TRUE);
          '%':dirf(FALSE);
          '|':if (checkpw) then begin
                sysoplog('þ - [New User Vote Edit]');
                initnuvotes(false);
              end;
        else  nocmd:=TRUE;
        end;
  else
        nocmd:=TRUE;
  end;
  lastcommandgood:=not nocmd;
  if (lastcommandovr) then lastcommandgood:=FALSE;
  if (nocmd) then
    if (cso) then begin
      sysoplog('Invalid command : Cmdkeys "'+cmd+'"');
      prfmsg('MNUINVCK',cmd);
    end;

  if (newmenutoload) then begin
    readin2;
    lastcommandgood:=FALSE;
    if (newmenucmd='') then begin
      i:=1;
      while ((i<=noc) and (newmenucmd='')) do begin
        if (cmdr^[i].ckeys='FIRSTCMD') then
          if (aacs(cmdr^[i].acs)) then newmenucmd:='FIRSTCMD';
        inc(i);
      end;
    end;
  end;
end;

end.
