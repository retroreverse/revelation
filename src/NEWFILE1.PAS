{ÖÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ·
 º ú                        Revelation BBS Systems                          ú º
 º                          ÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍ                            º
 º                                                                            º
 º FileName   : NEWFILE1.PAS                                                  º
 º Description: New File System Shit                                          º
 º Version    : v0.2000                                                       º
 º                                                                            º
 º ú                                                                        ú º
 ÓÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ½}

{$A+,B+,E+,F+,I+,L+,N-,O+,R-,S+,V-}
Unit NewFile1;

Interface

Uses Dos,Crt,Overlay,Myio,Common,Archive;

Procedure pbn(WriteToMaster:boolean;var abort,next:boolean);
Procedure pfn(WriteToMaster:boolean;fnum:integer; f:ulfrec; var abort,next:boolean);
Procedure ConfigureFileListings(Toggles:String);
Procedure VerifyPreviousConfig;
Procedure FileScan(ShellOnly:Boolean);
Procedure NewFileScan(Options:astr);
Procedure FileSearch_Name;
Procedure FileSearch_Both;
Procedure Master_FileList(DestFile:string);
Procedure ReceiveList;
Procedure ZIPView(num:integer;InComingFileName:astr);
Procedure PlusBatch(Num:Integer);

Implementation

Uses NewFile2,Misc1,File0,File1,File8,File9,File11,file6,execbat,file7;

Var
 AbortScan:Boolean;  { Cancellation requested }
 MasterFile:text;  { Working text stream }
 LineCount:Byte;  { Line count }

{ Print the file area heading. }
Procedure pbn(WriteToMaster:boolean;var abort,next:boolean);
Var
 s,s1:astr;
Begin
  if (not bnp) then begin

   s1:=getmsg('FBCLBAR',''); s:=getmsg('FBCLNO0','');
   If thisuser.flistcfg[1]=1 then s:=s+getmsg('FBCLNO1','');
   If thisuser.flistcfg[2]=1 then s:=s+getmsg('FBCLNO2','');
   If thisuser.flistcfg[3]=1 then s:=s+getmsg('FBCLNO3','');
   If thisuser.flistcfg[4]=1 then s:=s+getmsg('FBCLNO4','');
   If thisuser.flistcfg[5]=1 then s:=s+getmsg('FBCLNO5','');
   If thisuser.flistcfg[6]=1 then s:=s+getmsg('FBCLNO6','');
   If thisuser.flistcfg[7]=1 then s:=s+getmsg('FBCLNO7','');
   If thisuser.flistcfg[8]=1 then s:=s+getmsg('FBCLNO8','');
   If thisuser.flistcfg[9]=1 then s:=s+getmsg('FBCLNO9','');
   If thisuser.flistcfg[10]=1 then s:=s+getmsg('FBCLNO10','');
   If thisuser.flistcfg[11]=1 then s:=s+getmsg('FBCLNO11','');

   If (WriteToMaster) then begin
     Writeln(MasterFile,StripColor(s));
     Writeln(MasterFile,StripColor(s1));
   End Else begin
     cls;
     printacr(s, abort, next);
     printacr(s1, abort, next);
   End;

  end;
  bnp:=TRUE;
End;

{ Format the extended file listing. }
procedure pfndd(WriteToMaster:boolean;fnum:integer; ts:astr; f:ulfrec; var abort,next:boolean);
var s,s1,dd,dd2:astr;
    v:verbrec;  { Extended file description }
    u:userrec;  { Caller account }
    li:longint;
    tmp,i:integer;
    vfo:boolean;  { Extended description file was open }
    tempstr2,tempstr1,tempstr:string;
    fname:string[8];  { File name }
    fnumber,ext:string[4];  { File record number, File extension }
    number,outof:string[2];  { Numeric parameter, Outof text }

  { Replace a matching substring. }
  function substone(iscaps:boolean; src,old,new:astr):astr;
  var p:integer;
  begin
		if (old<>'') then begin
      if (iscaps) then new:=allcaps(new);
      p:=pos(allcaps(old),allcaps(src));
      if (p>0) then begin
        insert(new,src,p+length(old));
        delete(src,p,length(old));
      end;
    end;
    substone:=src;
  end;

begin
  loaduboard(fileboard);
  if (f.daten>=daynum(newdate)) then s:=#3#8 else s:=#3#5;
  str(fnum,fnumber);
  fnumber:=fnumber+'.';
  for tmp:=4 downto length(fnumber) do fnumber:=fnumber+' ';
  s:=s+fnumber;
  fname:=copy(f.filename,1,pos('.',f.filename));
  ext:=copy(f.filename,pos('.',f.filename),4);

  if thisuser.flistcfg[1]=1 then s:=s+#3#1+fname;
  if thisuser.flistcfg[2]=1 then s:=s+#3#1+ext+' ';

  If thisuser.flistcfg[3]=1 then begin
    if ((resumelater in f.filestat) or (notval in f.filestat)) then s:=s+getmsg('FBCLNOTA','')
     else begin
      If f.filepoints>0 then begin
        s:=s+#3#5+cstr(f.filepoints);
        for tmp:=4 downto length(cstr(f.filepoints)) do s:=s+' ';
      end else s:=s+getmsg('FBCLFREE','');
    end;
  End;

  If thisuser.flistcfg[4]=1 then begin
   if (isrequest in f.filestat) then s:=s+getmsg('FBCLISRQ','')
   else if (resumelater in f.filestat) then s:=s+getmsg('FBCLRESL','')
   else if (notval in f.filestat) then s:=s+getmsg('FBCLNOTV','')
   else begin
    li:=f.blocks; li:=(li*128) div 1000;
		tempstr:=#3#5+cstrl(li);
    for tmp:=3 downto length(cstrl(li)) do tempstr:=' '+tempstr;
    s:=s+tempstr+'k ';
   end;
  end;

  If thisuser.flistcfg[5]=1 then begin
   tempstr:=f.description;
   while length(stripcolor(tempstr))>30 do delete(tempstr,length(stripcolor(tempstr)),1);
   while length(stripcolor(tempstr))<30 do tempstr:=tempstr+' ';
   s:=s+#3#3+tempstr+' ';
  end;

  If thisuser.flistcfg[6]=1 then s:=s+#3#3+f.date+' ';

  If thisuser.flistcfg[7]=1 then begin
   tempstr:=+cstr(f.nacc);
   for tmp:=2 downto length(tempstr) do tempstr:=' '+tempstr;
   s:=s+#3#5+tempstr+' ';
  end;

  If thisuser.flistcfg[8]=1 then begin
   if (aacs(memuboard.nameacs)) then tempstr:=caps(f.stowner){+' #'+cstr(f.owner)}
   else tempstr:=getmsg('FBCLANON','');
   while length(stripcolor(tempstr))>19 do delete(tempstr,length(stripcolor(tempstr)),1);
   while length(stripcolor(tempstr))<20 do tempstr:=tempstr+' ';
   s:=s+#3#5+tempstr;
  end;

  If thisuser.flistcfg[9]=1 then begin
   str(f.disknums[1],number);
   str(f.disknums[2],outof);
   tempstr:=getmsg('FBCLDISK',number+'~'+outof);
   for tmp:=7 downto length(stripcolor(tempstr)) do tempstr:=tempstr+' ';
   s:=s+tempstr;
  end;

  If thisuser.flistcfg[10]=1 then begin
   if f.FileInfo<>'' then tempstr:=getmsg('FBCLFINF',f.FileInfo) else tempstr:=' ';
   for tmp:=8 downto length(stripcolor(tempstr)) do tempstr:=tempstr+' ';
	 s:=s+tempstr;
  end;

  If thisuser.flistcfg[11]=1 then begin
   tempstr:=f.CrackGroup;
   s:=s+#3#7+tempstr;
  end;

  {Key command - prints entire line for particular file record}
  If (WriteToMaster) then Writeln(MasterFile,StripColor(s)) Else printacr(s,abort,next);

  {Verbose listing procedure}

  if (f.vpointer<>-1) then begin
    {$I-} reset(verbf); {$I+}
    if (ioresult=0) then begin
      {$I-} seek(verbf,f.vpointer); read(verbf,v); {$I+}
      if (ioresult=0) then
        for i:=1 to 10 do
          if (v.descr[i]='') then i:=10 else begin
						Inc(LineCount);
            dd:=substone(TRUE,v.descr[i],ts,#3#0+allcaps(ts)+#3#4);
            s:=getmsg('FBCLVERB',dd);
            If (WriteToMaster) then Writeln(MasterFile,StripColor(s)) Else printacr(s,abort,next);
          end;
      if (filerec(verbf).mode<>fmclosed) then close(verbf);
    end;
  end;


{Resume Later shit}
(*
  if ((resumelater in f.filestat) and (f.owner=usernum) and (thisuser.flistopt<>69)) then
    printacr(#3#8+'>'+#3#7+'>> '+#3#3+'You '+#3#5+'MUST RESUME'+#3#3+
             ' this file to receive credit for it',abort,next);
*)

End;     {End pfndd}

{ Display a file listing entry. }
procedure pfn(WriteToMaster:boolean;fnum:integer; f:ulfrec; var abort,next:boolean);
begin
  pfndd(WriteToMaster,fnum,'',f,abort,next);
end;

{ Set file listing preferences. }
Procedure ConfigureFileListings(Toggles:String);
var
 cnt:integer;  { Number of entries }
 temp:byte;

 { Edit file display options. }
 procedure dofilecfg;
  var
   tostr:string;  { Tostr text }
   temp,maxtotal,actual:integer;  { Maximum entry count, Actual entry count }
   c:char;
   doit:boolean;  { Operation requested }

  { Refresh the configuration panel. }
  Procedure RedrawCfg(doline:boolean);
  var
   s,s1:string;
	begin
    s1:=getmsg('FBCLBAR',''); s:=getmsg('FBCLNO0','');
    If thisuser.flistcfg[1]=1 then s:=s+getmsg('FBCLNO1','');
    If thisuser.flistcfg[2]=1 then s:=s+getmsg('FBCLNO2','');
    If thisuser.flistcfg[3]=1 then s:=s+getmsg('FBCLNO3','');
    If thisuser.flistcfg[4]=1 then s:=s+getmsg('FBCLNO4','');
    If thisuser.flistcfg[5]=1 then s:=s+getmsg('FBCLNO5','');
    If thisuser.flistcfg[6]=1 then s:=s+getmsg('FBCLNO6','');
    If thisuser.flistcfg[7]=1 then s:=s+getmsg('FBCLNO7','');
    If thisuser.flistcfg[8]=1 then s:=s+getmsg('FBCLNO8','');
    If thisuser.flistcfg[9]=1 then s:=s+getmsg('FBCLNO9','');
    If thisuser.flistcfg[10]=1 then s:=s+getmsg('FBCLNO10','');
    If thisuser.flistcfg[11]=1 then s:=s+getmsg('FBCLNO11','');
    movexy(1,2);
    sprompt(#27+'[K');
    sprompt(s);
    if doline then begin
      movexy(1,3);
      sprompt(s1);
    end;
	end;

	{ Count matching files. }
	procedure scantotal(showit:boolean);
  begin
   maxtotal:=74;
   actual:=0;
   if thisuser.flistcfg[1]=1 then actual:=actual+8;
   if thisuser.flistcfg[2]=1 then actual:=actual+5;
   if thisuser.flistcfg[3]=1 then actual:=actual+5;
   if thisuser.flistcfg[4]=1 then actual:=actual+6;
   if thisuser.flistcfg[5]=1 then actual:=actual+31;
   if thisuser.flistcfg[6]=1 then actual:=actual+9;
   if thisuser.flistcfg[7]=1 then actual:=actual+4;
   if thisuser.flistcfg[8]=1 then actual:=actual+20;
   if thisuser.flistcfg[9]=1 then actual:=actual+8;
   if thisuser.flistcfg[10]=1 then actual:=actual+9;
   if thisuser.flistcfg[11]=1 then actual:=actual+6;
   if showit then begin
    movexy(53,6);
    str(actual,tostr);
		sprompt(#3#5+tostr);
	 end;
	end;

  { Toggle the selected option. }
  procedure toggleopt(which:byte);
  var
   stringres:string;  { Argument to sprompt }
   ok:boolean;  { Operation succeeded }
  begin
   ok:=FALSE;
   if thisuser.flistcfg[which]=0 then begin
    thisuser.flistcfg[which]:=1;
    scantotal(FALSE);
    if actual<=maxtotal then ok:=TRUE else begin
     thisuser.flistcfg[which]:=0;
     movexy(20,22);cl(5);
     prfmsg('FBISSTAO','');
     delay(1700);
     movexy(20,22);
     sprompt(#27+'[K');
		end;
   end else begin
		thisuser.flistcfg[which]:=0;
    ok:=TRUE;
   end;
    If Ok then begin
     movexy(3,7+which);
     if thisuser.flistcfg[which]=0 then cl(3) else cl(5);
     If which=10 then stringres:='0' else
       if which=11 then stringres:='!' else
         str(which,stringres);
     sprompt(stringres);
     scantotal(TRUE);
   end;
  end;

 { Draw the file listing. }
 procedure drawit;
 var
  i:integer;
  s:string;

 begin
	cls;
  cl(3);
  sprompt('[40m^M');
  sprompt('[39m[40m^M');
  sprompt('[39m[40m^M');
  sprompt('[39m[40m^M');
  sprompt(#3#9'[39mÉÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÑÍÍÍÍÍÍ»  ÉÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍ»^M');
  sprompt('º[26C³[6Cº  º[34Cº^M');
  sprompt('ÇÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÅÄÄÄÄÄÄ¶  ÈÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍ¼^M');
  sprompt('º[26C³[6Cº^M');
  sprompt('º[26C³[6Cº^M');
  sprompt('º[26C³[6Cº^M');
  sprompt('º[26C³[6Cº  ÉÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍ»^M');
  sprompt('º[26C³[6Cº  º[34Cº^M');
  sprompt('º[26C³[6Cº  ÈÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍ¼^M');
  sprompt('º[26C³[6Cº^M');
  sprompt('º[26C³[6Cº^M');
  sprompt('º[26C³[6Cº^M');
	sprompt('º[26C³[6Cº^M');(*  ÛßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßÛ^M');*)
  sprompt('º[26C³[6Cº^M');(*  Û[34CÛ^M');*)
	sprompt('ÈÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍ¼^M'); (*  ÛÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÛ^M');*)
  sprompt('[0m^M');
  movexy(3,6);
  sprompt(#3#5+'Configuration Option');
  movexy(30,6);
  sprompt(#3#5+'Cost');
  movexy(41,6);  str(actual,tostr);  sprompt(#3#3+'Total Used: '+#3#5+tostr);
  movexy(58,6);  str(maxtotal,tostr);  sprompt(#3#3+'Maximum: '+#3#5+tostr);

(*  movexy(43,18);  sprompt(#3#3+SoftwareName+SoftwareInfo+' 1991,92'); *)

  for i:=1 to 11 do begin
   movexy(2,7+i);   s:=#3#2+'[';
   case i of
     1:begin
         if thisuser.flistcfg[1]=1 then s:=s+#3#5 else s:=s+#3#3;
         s:=s+'1'+#3#2+'] '+#3#3+'Filename';
         sprompt(s);
				 movexy(30,7+i);
         s:=#3#7+'['+#3#5+'08'+#3#7+']';
			 end;
     2:begin
         if thisuser.flistcfg[2]=1 then s:=s+#3#5 else s:=s+#3#3;
         s:=s+'2'+#3#2+'] '+#3#3+'Extension';
         sprompt(s);
         movexy(30,7+i);
         s:=#3#7+'['+#3#5+'05'+#3#7+']';
       end;
     3:begin
         if thisuser.flistcfg[3]=1 then s:=s+#3#5 else s:=s+#3#3;
         s:=s+'3'+#3#2+'] '+#3#3+'File Points';
         sprompt(s);
         movexy(30,7+i);
         s:=#3#7+'['+#3#5+'05'+#3#7+']';
       end;
     4:begin
         if thisuser.flistcfg[4]=1 then s:=s+#3#5 else s:=s+#3#3;
         s:=s+'4'+#3#2+'] '+#3#3+'File Size';
				 sprompt(s);
         movexy(30,7+i);
				 s:=#3#7+'['+#3#5+'06'+#3#7+']';
       end;
     5:begin
         if thisuser.flistcfg[5]=1 then s:=s+#3#5 else s:=s+#3#3;
         s:=s+'5'+#3#2+'] '+#3#3+'Description';
         sprompt(s);
         movexy(30,7+i);
         s:=#3#7+'['+#3#5+'31'+#3#7+']';
       end;
     6:begin
         if thisuser.flistcfg[6]=1 then s:=s+#3#5 else s:=s+#3#3;
         s:=s+'6'+#3#2+'] '+#3#3+'Date Uploaded';
         sprompt(s);
         movexy(30,7+i);
         s:=#3#7+'['+#3#5+'09'+#3#7+']';
       end;
     7:begin
         if thisuser.flistcfg[7]=1 then s:=s+#3#5 else s:=s+#3#3;
				 s:=s+'7'+#3#2+'] '+#3#3+'Times Downloaded';
         sprompt(s);
				 movexy(30,7+i);
         s:=#3#7+'['+#3#5+'04'+#3#7+']';
       end;
     8:begin
         if thisuser.flistcfg[8]=1 then s:=s+#3#5 else s:=s+#3#3;
         s:=s+'8'+#3#2+'] '+#3#3+'Uploaded by';
         sprompt(s);
         movexy(30,7+i);
         s:=#3#7+'['+#3#5+'20'+#3#7+']';
       end;
     9:begin
         if thisuser.flistcfg[9]=1 then s:=s+#3#5 else s:=s+#3#3;
         s:=s+'9'+#3#2+'] '+#3#3+'Disk Numbers';
         sprompt(s);
         movexy(30,7+i);
         s:=#3#7+'['+#3#5+'08'+#3#7+']';
        end;
     10:begin
				 if thisuser.flistcfg[10]=1 then s:=s+#3#5 else s:=s+#3#3;
         s:=s+'0'+#3#2+'] '+#3#3+'File Info';
				 sprompt(s);
         movexy(30,7+i);
         s:=#3#7+'['+#3#5+'09'+#3#7+']';
        end;
     11:begin
         if thisuser.flistcfg[11]=1 then s:=s+#3#5 else s:=s+#3#3;
         s:=s+'!'+#3#2+'] '+#3#3+'Group Info';
         sprompt(s);
         movexy(30,7+i);
         s:=#3#7+'['+#3#5+'06'+#3#7+']';
        end;
   end;
   sprompt(s);
  end;
  movexy(41,12);  sprompt(#3#2+'['+#3#3+'Selection [Q,#]'+#3#2+']: ');
  doit:=TRUE;
 end;

 begin
  scantotal(FALSE);
	drawit;
  repeat
   RedrawCfg(doit);
   doit:=FALSE;
   movexy(60,12);
   sprompt(' '^H);
   cl(3);
   forceonek:=TRUE;
   onekcr:=FALSE;
   onek(c,'1234567890!Q'^M);
   case c of
    '1':toggleopt(1);
    '2':toggleopt(2);
    '3':toggleopt(3);
    '4':toggleopt(4);
    '5':toggleopt(5);
    '6':toggleopt(6);
    '7':toggleopt(7);
		'8':toggleopt(8);
    '9':toggleopt(9);
		'0':toggleopt(10);
    '!':toggleopt(11);
     ^M:drawit;
   end;
  until (hangup) or (c='Q');
  movexy(1,21);
  dosansion:=FALSE;
 end;

begin
 If toggles='' then begin
	 If OkAnsi then begin
		 dofilecfg;
     exit;
   end else toggles:='1+2+4+5+7+9+11+';
 end;
 for cnt:=0 to 255 do thisuser.flistcfg[cnt]:=0;
 repeat
	 temp:=bytevalue(copy(toggles,1,pos('+',toggles)-1));
	 If temp<>0 then thisuser.flistcfg[temp]:=1;
	 delete(toggles,1,pos('+',toggles));
 until (toggles='') or (pos('+',toggles)=0);
End;

{Makes sure the user has configured their list type already}
{ Validate the prior listing settings. }
Procedure VerifyPreviousConfig;
Begin
	if thisuser.didconfig=0 then begin
    prfmsg('FBPCYFL','');
		delay(1500);
		thisuser.didconfig:=1;
		ConfigureFileListings('');
	end;
End;

{Configurable file listing prompt}
{ Scan file area records. }
Procedure FileScan(ShellOnly:Boolean);
var f:ulfrec;  { File directory entry }
		v:verbrec;      (* Used for command 'Z' *)
		filenum:array[1..20] of integer;  { File record number }
		InputFileNum:string[5];  { Entered file number }
		s:astr;
		ti,t,i,a1,a2,numadd,pl,topp,otopp:integer;  { Files added, File record position or block count, Current and previous page positions }
		perpage:byte;  { Entries per page }
		c:char;
		moved,UFo, subit,abort,next,done,done1,showlist,tempok,fini,ulffopenb4:boolean;  { Loop control, cancellation and selection state }
		ff:file;  { Working binary file }
		tempf:text;  { Working text stream }
		u:userrec;  { Caller account }
		scanprompt,zipfile,txtinzip,zip:string;  { Scan selection prompt, Archive filename, Text member inside archive, Postal code }

	{ Display a page of files. }
	procedure listpage;
	begin
		abort:=FALSE; next:=FALSE;
		if (topp>pl) then done:=true;
		otopp:=topp;
		bnp:=FALSE;
		LineCount:=0;

		ulffopenb4:=(filerec(ulff).mode<>fmclosed);
		{$I-} reset(ulff); {$I+}   {LineCount used for Verbose}
		while (topp-otopp<perpage-LineCount) and (topp<=pl) and
					(not abort) and (not hangup) do begin
			if (topp<=pl) then begin
				seek(ulff,topp); read(ulff,f);

				pbn(FALSE,abort,next);
				pfn(FALSE,topp,f,abort,next);
			end;
			inc(topp);
		end;
		if not ulffopenb4 then close(ulff);
	end;


Begin
	perpage:=(thisuser.pagelen) - 5;
	fiscan(pl);  { loads memuboard }
	If Not ShellOnly then Begin
   prfmsg('FBFISPV',memuboard.name+'~'+cstrl(pl));
	 if (pl=0) then exit;
   prfmsg('FBFSRNG',cstr(pl));
   inu(topp);
	 if (badini) then topp:=1;
	 if ((topp<1) or (topp>pl)) then exit;
	 ShowList:=TRUE
	End Else Begin
	 ShowList:=FALSE;
	 topp:=pl+1;
	End;

	done:=FALSE; otopp:=topp;

	Repeat
	 if (showlist) then listpage;
		showlist:=FALSE; abort:=FALSE; next:=FALSE;
	 If not done then begin
    prfmsg('FBFISPP','');
    scanprompt:=getmsg('FBFSPRT','');

		ReplaceCode('PC',cstr(topp),0,ScanPrompt);
		ReplaceCode('PT',cstr(pl),0,ScanPrompt);

		sprompt(scanprompt);

		input(s,5);
		{If user enters filenumber -- display info.}
		if ((value(s)>=1) and (value(s)<=pl)) and (s[1]<>'+') then begin
			nl;

			ulffopenb4:=(filerec(ulff).mode<>fmclosed);
			{$I-} reset(ulff); {$I+}
			seek(ulff,value(s)); read(ulff,f);
			if not ulffopenb4 then close(ulff); {95á17 - restore ulff to original state.}

			fileinfo(f,FALSE,abort,next);
			s:='xxxx';
		end;
		while (copy(s,1,1)=' ') do delete(s,1,1);                       {iM Test 95á6}
		if (length(s)>=1) then c:=s[1] else c:=^M;
		i:=value(copy(s,2,length(s)-1));
		case c of
			'?':begin
						for t:=1 to 12 do begin
						 case t of
              1:prfmsg('FBFSH1','');
              2:If Not ShellOnly then prfmsg('FBFSH2A','') Else prfmsg('FBFSH2B','');
              3:If Not ShellOnly then prfmsg('FBFSH3','');
              4:If Not ShellOnly then prfmsg('FBFSH4','');
              5:;
              6:prfmsg('FBFSH6','');
              7:prfmsg('FBFSH7','');
              8:If Not ShellOnly then prfmsg('FBFSH8A','') Else prfmsg('FBFSH8B','');
              9:if (fso) then prfmsg('FBFSH9','');
             10:if (fso) then prfmsg('FBFSH10','');
             11:prfmsg('FBFSH11','');
             12:if (fso) then prfmsg('FBFSH12','');
{             12:if (fso) then sprint('^2[^3M^2] ^3Move A File'); }
						 end;
						end;
					end;
			^M:If Not ShellOnly then showlist:=TRUE {* do nothing *}
				 Else Done:=TRUE;
			'-':If Not ShellOnly then begin
						dec(topp,perpage*2);
						if (topp<1) then topp:=1;
						showlist:=TRUE;
					end;
			'E':If fso then begin
					 EditFileList(i);
					 fiscan(pl);
					end;
			'I':begin
(*
						if (i>=1) and (i<=pl) then begin
							abort:=FALSE; next:=FALSE;
							lfin(i,abort,next);
						end
						else lfii;
*)
						fiscan(pl);
					end;
			'J':If Not ShellOnly then begin
						if ((i<1) or (i>pl)) then begin
							i:=0;
              prfmsg('FBGOTOWH',cstr(pl)); inu(i);
							if (badini) then i:=0;
						end;
						if (i>=1) and (i<=pl) then topp:=i;
						showlist:=TRUE;
					end;

			'+':Begin
						if (i>=1) and (i<=pl) then PlusBatch(I) else Idl('');
						fiscan(pl);
					end;

			'D':Begin
(*	  			if (i>=1) and (i<=pl) then PlusBatch(I) else Idl('');
						fiscan(pl);
*)
						if (i>=1) and (i<=pl) then begin

							ulffopenb4:=(filerec(ulff).mode<>fmclosed);
							{$I-} reset(ulff); {$I+}
							seek(ulff,i); read(ulff,f);
							if not ulffopenb4 then close(ulff);
							abort:=FALSE;

							dlx(f,i,abort);

						end else idl('');

					end;

			'T':TypeTextFile('PK',i);
{      'M':if fso then begin
						moved:=false;
						movefiles(i,moved);
						if moved then begin
							done:=TRUE;
							abortscan:=TRUE;
						end;
					end; }
			'R':if fso then begin
						If (i<=0) then begin
              prfmsg('FBFN2DEL','');
							Input(InputFileNum,4);
							i:=Value(InputFileNum);
						End;
						If (i>0) and (i<=pl) then begin
              If (f.owner<>usernum) and (not fso) then prfmsg('FBYOUCDT','')
							Else begin
								ulffopenb4:=(filerec(ulff).mode<>fmclosed);
								{$I-} reset(ulff); {$I+}
								seek(ulff,i); read(ulff,f);
								if not ulffopenb4 then close(ulff);

								{$I-} reset(userf); {$I+}
								Seek(UserF,F.Owner); Read(UserF,u);
								if (filerec(userf).mode<>fmclosed) then close(userf);
                prfmsg('FBDELDIS',cstr(i)+'~'+sqoutsp(f.filename));
								If yn then Begin
									deleteff(i,pl,TRUE);
									dec(lrn);
									s:='Removed "'+sqoutsp(f.filename)+'" from Dir#'+cstr(fileboard);
									if (not exist(memuboard.dlpath+f.filename)) then
                    prfmsg('FBDELFNE','')
									else If (fso) then Begin
                    prfmsg('FBDELAFA','');
										if yn then begin
											assign(ff,memuboard.dlpath+f.filename);
											{$I-} erase(ff); {$I+}
											if (ioresult=0) then s:=s+' [FILE DELETED]' else
													s:='Error deleting "'+sqoutsp(f.filename)+'" from Dir#'+cstr(fileboard);
										end;
									End;
									subit:=(allcaps(f.stowner)=allcaps(u.name));
									if (fso) then
										if (not subit) then begin
                      prfmsg('FBDELUNL','');
										end else begin
                      prfmsg('FBDELRCF',u.name);
											subit:=yn;
										end;
									if (subit) then begin
										if (f.owner=usernum) then u:=thisuser;
										with u do begin
											uk:=uk-(f.blocks div 8);
                      dec(uploads);
                      if (uk<0) then uk:=0;
                      if (uploads<0) then uploads:=0;
                    end;
                    {$I-} reset(userf); {$I+}
                    seek(UserF,f.owner); write(UserF,u);
										if (filerec(userf).mode<>fmclosed) then close(userf);
                    if (f.owner=usernum) then thisuser:=u;
									end;
									sysoplog(s);
                End;
								If (filerec(userf).mode<>fmclosed) then Close(UserF);
              End;
            end else prfmsg('FBNOFILE','');
          end;
      'U':begin
            iul;
						fiscan(pl);
					end;
			'V':ZIPView(i,'');
			'Z':if fso then begin
						If (i<=0) then begin
              prfmsg('FBFN4DIZ','');
							Input(InputFileNum,4);
							i:=Value(InputFileNum);
						End;
						If (i>0) and (i<=pl) then begin

							ulffopenb4:=(filerec(ulff).mode<>fmclosed);
							{$I-} reset(ulff); {$I+}
							seek(ulff,i); read(ulff,f);
							FILE_ID_DIZ(f.filename,False,v,f);
							writefv2(f,v);   {Save Verbose}
							seek(ulff,i); write(ulff,f);
							if not ulffopenb4 then close(ulff);

						End;
					end;
			'Q':begin
					 done:=TRUE;
					 AbortScan:=TRUE;
					end;
    end;
   end;
  Until (done) or (hangup);

	{ KEEP IN MIND - IF NEWSCANNING, ULFF MUST BE KEPT OPEN! }
	If (Not ShellOnly) and (filerec(ulff).mode<>fmclosed) then close(ulff);
End;

{ List newly added files. }
Procedure DoNewScan(b:integer; var abort,next:boolean);
Var
 f:ulfrec;  { File directory entry }
 oldboard,pl,rn:integer;  { Previous selection to restore, File record position or block count, Record number }
 FilesFound:Boolean;  { Matching file count }
Begin
  oldboard:=fileboard;
  If (fileboard<>b) then changefileboard(b);

  If (fileboard=b) then begin
    fiscan(pl);
    if (baddlpath) then exit;
    rn:=1;
    BlockAbort:=TRUE;
    PrintF('NEWSCANF');
    FilesFound:=FALSE;
    LineCount:=0;
    While (rn<=pl) and (not abort) and (not AbortScan) and (not hangup) do begin
			{Hopefully reopen if needed..}
			if (filerec(ulff).mode=fmclosed) then reset(ulff);
			seek(ulff,rn); read(ulff,f);
			If ((cansee(f)) and (f.daten>=daynum(newdate))) or ((notval in f.filestat) and (cansee(f))) then begin
        FilesFound:=TRUE;
        Inc(LineCount);
        pbn(FALSE,abort,next);
        pfn(FALSE,rn,f,abort,next);
      End;
      inc(rn);
      If LineCount>=18 then begin
        FileScan(TRUE);
        LineCount:=0;
      End;
    End;
    if (filerec(ulff).mode<>fmclosed) then Close(ulff);
    If LineCount>0 then FileScan(TRUE);
  End;
  fileboard:=oldboard;
  abort:=FALSE;
  next:=FALSE;
End;

{This Procedure is undefined}
{ Scan all areas for new files. }
Procedure DoGlobalNewScan;
Var
	abort,next:boolean;  { Cancellation requested, Skip to the next entry }
	b:integer;
Begin
	sysoplog('Global NewScan of file bases');
	abort:=FALSE; next:=FALSE;
	AbortScan:=FALSE;
	b:=0;
	nl;
	While (not abort) and (not AbortScan) and (b<=maxfboard) and (not hangup) do begin
		if ((fbaseac(fconfpk^[b])) and (checkzscanf(fconfpk^[b]))) then
			DoNewScan(fconfpk^[b],abort,next);
		inc(b);
		wkey(abort,next);
		if not abort then wkey(AbortScan,next);
		if (next) then begin abort:=FALSE; next:=FALSE; end;
	End;
End;

{ Scan for files added since the last check. }
Procedure NewFileScan(Options:astr);
Var
 Abort,Next:Boolean;  { Cancellation requested, Skip to the next entry }
Begin
	VerifyPreviousConfig;
	Options:=AllCaps(Options);
	If (Options='C') then DoNewScan(Board,Abort,Next) Else
		If (Options='G') then DoGlobalNewScan Else Begin
      prfmsg('FBNEWFSP','');
			abort:=FALSE; next:=FALSE;
      If pynq(getmsg('FBSCANED','')) then DoGlobalNewScan Else
				DoNewScan(fileboard,abort,next);
		End;
End;

{ Search the selected file area. }
Procedure searchb(b:integer; fn:astr; filestats:boolean; var abort,next:boolean);
Var
  f:ulfrec;  { File directory entry }
  li,totfils,totsize:longint;  { Result of f.blocks, File count, Combined file size }
  oldboard,pl,rn:integer;  { Previous selection to restore, File record position or block count, Record number }
  FilesFound:Boolean;  { Matching file count }
Begin
  oldboard:=fileboard;
  if (fileboard<>b) then changefileboard(b);
  if (fileboard=b) then begin
    totfils:=0; totsize:=0;
    recno(fn,pl,rn);
    if (baddlpath) then exit;
    FilesFound:=FALSE;
    while ((rn<=pl) and (not abort) and (not hangup) and (rn<>0)) do begin
      {$I-} reset(ulff); {$I+}
      seek(ulff,rn); read(ulff,f);
      if (filerec(ulff).mode<>fmclosed) then close(ulff);
      if (cansee(f)) then begin
        FilesFound:=TRUE;
        pbn(FALSE,abort,next);
        pfn(FALSE,rn,f,abort,next);
        if (filestats) then begin
          inc(totfils);
          li:=f.blocks; li:=li*128; inc(totsize,li);
        end;
      end;
      nrecno(fn,pl,rn);
    end;
    if ((filestats) and (not abort) and (totfils>0)) then
      nl;
    prfmsg('FBSCANTT',cstr(totfils)+'~'+cstr(totsize));
    if (filerec(ulff).mode<>fmclosed) then close(ulff);
  end;
  If FilesFound then FileScan(TRUE);
  fileboard:=oldboard;
end;

{ Search filenames. }
Procedure FileSearch_Name;
Var
  fn:astr;  { File name }
  bn:integer;  { Board number }
  abort,next:boolean;  { Cancellation requested, Skip to the next entry }
Begin
  prfmsg('FBSRCFMP','');
  gfn(fn);
  bn:=0; abort:=FALSE; next:=FALSE;
  AbortScan:=FALSE;
  while (not abort) and (not AbortScan) and (bn<=maxfboard) and (not hangup) do begin
    if (fbaseac(fconfpk^[bn])) then searchb(fconfpk^[bn],fn,TRUE,abort,next);
    inc(bn);
    wkey(abort,next);
    if not abort then wkey(AbortScan,next);
    if (next) then begin abort:=FALSE; next:=FALSE; end;
  end;
End;

{ Search the selected file area. }
Procedure searchbd(b:integer; ts:astr; var abort,next:boolean);
Var
  oldboard,pl,rn,i:integer;  { Previous selection to restore, File record position or block count, Record number }
  f:ulfrec;  { File directory entry }
  ok:boolean;  { Operation succeeded }
  v:verbrec;  { Extended file description }
  FilesFound:Boolean;  { Matching file count }

Begin
  oldboard:=fileboard;
  if (fileboard<>b) then changefileboard(b);
  if (fileboard=b) then begin
    {$I-} reset(verbf); {$I+}
    fiscan(pl);
    if (baddlpath) then exit;
    rn:=1;
    FilesFound:=FALSE;
    while (rn<=pl) and (not abort) and (not hangup) do begin
      {$I-} reset(ulff); {$I+}
      seek(ulff,rn); read(ulff,f);
      if (filerec(ulff).mode<>fmclosed) then close(ulff);
      if (cansee(f)) then begin
        ok:=((pos(ts,allcaps(f.description))<>0) or
             (pos(ts,allcaps(f.filename))<>0));
        if (not ok) then
          if (f.vpointer<>-1) then begin
            {$I-} seek(verbf,f.vpointer); read(verbf,v); {$I+}
            if (ioresult=0) then begin
              i:=1;
              while (v.descr[i]<>'') and (i<=10) and (not ok) do begin
                if pos(ts,allcaps(v.descr[i]))<>0 then ok:=TRUE;
                inc(i);
              end;
            end;
          end;
      end;
      if (ok) then begin
        FilesFound:=TRUE;
        pbn(FALSE,abort,next);
        pfndd(FALSE,rn,ts,f,abort,next);
      end;
      inc(rn);
    end;
    if (filerec(ulff).mode<>fmclosed) then close(ulff);
    if (filerec(verbf).mode<>fmclosed) then close(verbf);
  end;
  If FilesFound then FileScan(TRUE);
  fileboard:=oldboard;
End;

{ Search filenames and descriptions. }
Procedure FileSearch_Both;
Var
  s:astr;
  bn:integer;  { Board number }
  abort,next:boolean;  { Cancellation requested, Skip to the next entry }
Begin
  prfmsg('FBSRCTSP','');
  mpl(20); input(s,20);
  if (s<>'') then begin
    prfmsg('FBSRCMSG',s);
    if pynq(getmsg('FBSRCHAD','')) then begin
      bn:=0; abort:=FALSE; next:=FALSE;
      AbortScan:=FALSE;
      while (not abort) and (not AbortScan) and (bn<=maxfboard) and (not hangup) do begin
        if (fbaseac(fconfpk^[bn])) then searchbd(fconfpk^[bn],s,abort,next);
        inc(bn);
        wkey(abort,next);
        if not abort then wkey(AbortScan,next);
        if (next) then begin abort:=FALSE; next:=FALSE; end;
      end;
    end else begin
      abort:=FALSE; next:=FALSE;
      searchbd(fileboard,s,abort,next);
    end;
  end;
End;

{ Write master listing entries. }
Procedure MasterListWrite(b:integer; fn:astr; filestats:boolean; var abort,next:boolean);
Var
  f:ulfrec;  { File directory entry }
  li,totfils,totsize:longint;  { Result of f.blocks, File count, Combined file size }
  oldboard,pl,rn:integer;  { Previous selection to restore, File record position or block count, Record number }
  FilesFound:Boolean;  { Matching file count }
Begin
  oldboard:=fileboard;
  if (fileboard<>b) then changefileboard(b);
  if (fileboard=b) then begin

    writeln(MasterFile);
    writeln(MasterFile,'ÄÄÄÄ'+StripColor(memuboard.name)+' ['+cstr(memuboard.res[1])+']');
    writeln(MasterFile);

    totfils:=0; totsize:=0;
    recno(fn,pl,rn);
    if (baddlpath) then exit;
    FilesFound:=FALSE;
    while ((rn<=pl) {and (not abort)} and (not hangup) and (rn<>0)) do begin
      {$I-} reset(ulff); {$I+}
      seek(ulff,rn); read(ulff,f);
      if (filerec(ulff).mode<>fmclosed) then close(ulff);
      if (cansee(f)) then begin
        FilesFound:=TRUE;
        pbn(TRUE,abort,next);
        pfn(TRUE,rn,f,abort,next);
        inc(totfils);
        li:=f.blocks; li:=li*128; inc(totsize,li);
      end;
      nrecno(fn,pl,rn);
    end;

    If (totfils>0) then begin
     writeln(MasterFile);
     writeln(MasterFile,'ÄÄÄÄ'+mln(cstr(totfils)+' files',12)+'  '+cstr(totsize)+' bytes total');
     writeln(MasterFile);
    End;

    if (filerec(ulff).mode<>fmclosed) then close(ulff);
  end;
  fileboard:=oldboard;
end;

{ Build the master file listing. }
Procedure Master_FileList(DestFile:string);
Var
  fn:astr;  { File name }
  bn,conftemp:integer;  { Board number, Result of fileconf }
  abort,next:boolean;  { Cancellation requested, Skip to the next entry }
  conferencetrack:integer;  { Conference scan position }
Begin
  conftemp:=fileconf;
  fileconf:=0;
  fn:='*.*';
  bn:=0; abort:=FALSE; next:=FALSE;
  AbortScan:=FALSE;

  Assign(MasterFile,DestFile);
  {$I-} Rewrite(MasterFile); {$I+}
  If (IOResult<>0) or (DestFile='') then begin
    prfmsg('FBIVUML',DestFile);
  End Else begin
    prfmsg('FBMLINFM','');
    SetC(25);
    sprint(Justify_L(getmsg('FBMLSCPR',''),50));
    SetGraph(MaxULB+1);
    while (Not Abort) and (bn<=maxulb) and (not hangup) do begin
      If (fbaseac(bn)) then MasterListWrite(bn,fn,FALSE,abort,next);
      Inc(bn);
      IncrementGraph;
      wkey(abort,next);
    end;
    FillGraph;
    Close(MasterFile);
    prfmsg('FBMLBOTM','');
  End;
  fileconf:=conftemp;
end;

(* BY THE MASTER *)
{ Receive a file list. }
procedure receivelist;
var
  dok,kabort,abort,done,addbatch:boolean;  { Operation succeeded, Cancellation requested, Loop exit flag, Queue for batch transfer }
  inttext:text;  { Input text stream }
  i,j:byte;
  filename:string[12];  { File name }
  brdrec:ulrec;  { File area settings }
  filrec,p:ulfrec;  { File directory entry }
begin
  prfmsg('FBRVFREQ','');
  i:=fileboard;
  addbatch:=false;
  kabort:=false;
  dok:=true;
  receive1('RVFREQ.LST',false,false,dok,kabort,addbatch);
  if ((not kabort) and (not hangup) and (not addbatch) and (exist('RVFREQ.LST'))) then begin
    assign(inttext,'RVFREQ.LST');
    reset(inttext);
    while not eof(inttext) do begin
      readln(inttext,filename);
      fileboard:=0;
      reset(ulf);
      while fileboard<>maxulb do begin
        loaduboard(fileboard);
        if aacs(memuboard.acs) then begin
          assign(ulff,systat.systempath+memuboard.filename+'.DIR');
          reset(ulff);
          read(ulff,p);
          j:=1;
          while j<=p.blocks do begin
            read(ulff,filrec);
            if (allcaps(filrec.filename)=allcaps(align(filename))) then
              if okdl(filrec) then ymbadd(memuboard.dlpath+filrec.filename);    {add file to batch queue}
            inc(j);
          end;
          close(ulff);
        end;
        inc(fileboard);
      end;
    end;
    close(inttext);
    erase(inttext);
    listbatchfiles;
		batchdl;
  end;
  fileboard:=i;
  loaduboard(fileboard);
end;

{ List ZIP archive members. }
Procedure ZIPView(num:integer;InComingFileName:astr);
Var TempOK,Fini:Boolean;  { Argument to execbatch, Scan complete }
    zip,txtinzip:string;  { Postal code, Text member inside archive }
    FileName:String[12];  { File name }
    TempF:text;  { Stream for WOrkPath }
    rn,pl:integer;  { Record number, File record position or block count }
    f:ulfrec;  { File directory entry }

Begin
  fini:=TRUE; TEMPOK:=FALSE; txtinzip:='';
  if ((num <= 0) and (InComingFileName = '')) then begin
    prfmsg('FBWZIPV','');
    mpl(12);
    input(FileName,12);
	end else if (InComingFileName='') then filename:=cstr(num);
  if (InComingFileName<>'') then filename:=InComingFileName;
  fiscan(pl);
  if (baddlpath) then exit;
  If (Value(FileName)>0) and (Length(FileName)=Length(cstr(Value(FileName)))) then begin
    rn:=Value(FileName);
    If rn>pl then rn:=0;
  End Else begin
    FileName:=Align(FileName);
    RecNo(FileName,pl,rn);
  End;
  Setc(7);
  If (rn=0) then Begin
    prfmsg('FBNOFILE','');
  End Else begin
    fiscan(pl);
    seek(ulff,rn); read(ulff,f);
    purgedir(WorkPath+'1\');
    if arctype(f.filename)=0 then begin   {95á10}
      prfmsg('FBNATMAV','');
      exit;
    end;
    shel1;

    execbatch(tempok,TRUE,'arcview.BAT','view.$$$',WorkPath+'1\',
              arcmci(Systat.ArchivePath+systat.filearcinfo[arctype(f.filename)].listline,memuboard.dlpath+f.filename,''),
              systat.filearcinfo[arctype(f.filename)].succlevel);
    shel2;
    if tempok and pynq(getmsg('FBWLDEXT',allcaps(f.filename))) then begin
      while fini do begin
        prfmsg('FBWCHEXT','');
        input(txtinzip,12); txtinzip:=stripspaces(txtinzip);
        if (txtinzip<>'') and (length(txtinzip)>0) then begin
          if (pos('?',txtinzip)=0) and (pos('*',txtinzip)=0) then begin {Make sure * and ? are not used}
              while (pos('-',txtinzip)=1) do delete(txtinzip,1,1);
              arcdecomp(tempok,arctype(f.filename),memuboard.dlpath+f.filename,txtinzip);

              if tempok then
                printfile(WorkPath+'1\'+txtinzip)
							else
                prfmsg('FBSRYNEX','');
              assign(tempf,WOrkPath+'1\'+txtinzip);
              if exist(WorkPath+'1\'+txtinzip) then
                erase(tempf);
              fini:=pynq(getmsg('FBEXTAF',''));
          end else begin
            fini:=FALSE;
            prfmsg('FBNOWC4E','');
          end;
        end else fini:=FALSE;
      end;
		end;
	end;
end;

{ Add a listing selection to the batch. }
Procedure PlusBatch(Num:Integer);
Var f:ulfrec;  { File directory entry }
		s:astr;
		a1,a2,numadd,pl:integer;  { Files added, File record position or block count }
		done,abort:boolean;  { Loop exit flag, Cancellation requested }

Begin
	if memuboard.basetype=1 then begin
    prfmsg('FBNOPLUO','');
		exit;
	end;
	fiscan(pl);
	{$I-} reset(ulff); {$I+}
	seek(ulff,num); read(ulff,f);
	if (filerec(ulff).mode<>fmclosed) then close(ulff);
  prfmsg('FBOKPLUS','');
	if (okdl(f)) then begin
    if (pynq(getmsg('FBDLNOW',''))) then begin
			abort:=FALSE;
			dlx(f,num,abort);
		end else begin
			if (okdl(f)) then ymbadd(memuboard.dlpath+f.filename);
      prfmsg('FBFADDED',allcaps(f.filename));
		end;
	end;
end;


End.
