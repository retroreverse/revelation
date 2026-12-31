{ÖÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ·
 º ú                        Revelation BBS Systems                          ú º
 º                          ÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍ                            º
 º                                                                            º
 º FileName   : NEWFILE2.PAS                                                  º
 º Description: New File Shit                                                 º
 º Version    : v0.2000                                                       º
 º                                                                            º
 º ú                                                                        ú º
 ÓÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ½}

{$A+,B+,E+,F+,I+,L+,N-,O+,R-,S+,V-}
Unit NewFile2;

Interface

Uses Dos,Crt,Overlay,Myio,Common,Miscx,
     File0,File1,File2,File9,UEdit,Msg1;

Procedure EditFileList(num:integer);
Procedure MoveFiles(num:integer;var moved:boolean);

Implementation

{This Procedure is undefined}
{ Credit the uploader for the file. }
Procedure creditfile(var u:userrec; un:integer; var f:ulfrec; credit:boolean);
Var
  rfpts:real;  { File credit before rounding }
  gotpts:longint;  { Points awarded }

Begin
  if (not systat.fileptratio) then
    gotpts:=0
  else begin
    rfpts:=(f.blocks/8)/systat.fileptcompbasesize;
    gotpts:=round(rfpts*fpcomp[thisuser.sl]);
    if (gotpts<1) then gotpts:=1;
  end;
  if (credit) then
    prfmsg('FBAWARDC','')
  else
    prfmsg('FBTAKEAC','');
  prfmsg('FBCREF1',cstrl(f.blocks div 8));
  if (credit) then begin
    inc(u.uploads);
    inc(u.uk,f.blocks div 8);
  end else begin
    dec(u.uploads);
    dec(u.uk,f.blocks div 8);
  end;
  if (systat.fileptratio) then begin
    prfmsg('FBCREF2','');
    if (credit) then
      inc(u.filepoints,gotpts)
    else
      dec(u.filepoints,gotpts);
  end;
  prfmsg('FBCREFL','');
  saveurec(u,un);
  if (un=usernum) then showudstats;
End;

{ Edit file directory entries. }
Procedure EditFileList(num:integer);
Var
  ff:file;  { Working binary file }
  u:userrec;  { Caller account }
  f,f1:ulfrec;  { File directory entry }
  v:verbrec;  { Extended file description }
  fn,fd,s,sel:astr;  { File name }
  fsize:longint;  { File size in bytes }
  t,count,cnt,pl,rn,i,x:integer;  { Number of entries, File record position or block count, Record number }
  c,c1:char;
  ClearLine,dontshowlist,done,done2,abort,next,last:boolean;  { Loop control, cancellation and selection state }

{ Draw the file editing window. }
Procedure DrawEditBox;
Begin
  cls;
  nl;
  sprompt(#3#9'ÉÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍ»^M');
  sprompt(#3#9'º[45Cº^M');
  sprompt(#3#9'º[45Cº^M');
  sprompt(#3#9'º[45Cº^M');
  sprompt(#3#9'º[45Cº^M');
  sprompt(#3#9'º[45Cº^M');
  sprompt(#3#9'º[45Cº^M');
  sprompt(#3#9'º[45Cº^M');
  sprompt(#3#9'º[45Cº^M');
  sprompt(#3#9'º[45Cº^M');
  sprompt(#3#9'º[45Cº^M');
  sprompt(#3#9'ÌÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍ¹^M');
  sprompt(#3#9'º[45Cº^M');
  sprompt(#3#9'ÈÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍ¼^M');
End;

{ Display details of the selected file. }
Procedure ShowFileInfo(Var FileRec:ulfrec);
Var
 x:LongInt;
 i:Integer;
 tempstr:string;
Begin
  DrawEditBox;

  With FileRec do Begin
    MoveXY(3,3); x:=blocks; x:=x*128;
    sprompt(#3#9'['#3#2'1'#3#9']'#3#1' Filename: '#3#5+filename+'      '+cstrl(x)+' bytes');
    MoveXY(3,4);
    sprompt(#3#9'['#3#2'2'#3#9']'#3#1' Points  : '#3#5+cstr(filepoints));

    MoveXY(26,4);
    if (notval in filestat) then sprompt(#3#9'['#3#2'Unval'#3#9']');
    if (isrequest in filestat) then sprompt(#3#9'['#3#2'Off'#3#9']');
    if (resumelater in filestat) then sprompt(#3#9'['#3#2'ResL'#3#9']');

    MoveXY(3,5);
    sprompt(#3#9'['#3#2'3'#3#9']'#3#1' Descript: '#3#5+copy(description,1,30));
    MoveXY(3,6);
    sprompt(#3#9'['#3#2'4'#3#9']'#3#1' UL Date : '#3#5+date);
    MoveXY(3,7);
    sprompt(#3#9'['#3#2'5'#3#9']'#3#1' DLs     : '#3#5+cstr(nacc));
    MoveXY(3,8);
    sprompt(#3#9'['#3#2'6'#3#9']'#3#1' UL''d by : '#3#5+copy(stowner,1,29));

    MoveXY(3,9);
    tempstr:=cstr(disknums[1])+#3#3+'/'+#3#5+cstr(disknums[2]);
    sprompt(#3#9'['#3#2'7'#3#9']'#3#1' Disk #''s: '#3#5+tempstr);

    MoveXY(3,10);
    tempstr:=f.FileInfo;
    sprompt(#3#9'['#3#2'8'#3#9']'#3#1' FileInfo: '#3#5+tempstr);

    MoveXY(3,11);
    tempstr:=CrackGroup;
    sprompt(#3#9'['#3#2'9'#3#9']'#3#1' Crack   : '#3#5+tempstr);

    MoveXY(3,12);
    if f.fileto=0 then tempstr:='All' else tempstr:=cstr(f.fileto);
    sprompt(#3#9'['#3#2'A'#3#9']'#3#1' Private : '#3#5+tempstr);
  End;
End;

{ Display the current command prompt. }
Procedure DrawPrompt(Var Clearit:boolean);
Var  i:integer;
Begin
  If Clearit then begin
    MoveXY(3,14);
    For i:=1 to 30 do outkey(' ');
    MoveXY(3,14);
    prfmsg('FBEDPMT','');
  End Else Begin
    MoveXY(24,14);
    sprompt('    ');
    MoveXY(24,14);
  End;
End;

Begin
  prfmsg('FBEDFILH','');
  if (num<=0) then gfn(fn) else fn:=cstr(num);

  abort:=FALSE; next:=FALSE;
{  nl;}
  fiscan(pl);
  if (baddlpath) then exit;
  If (Value(FN)>0) and (Length(FN)=Length(cstr(Value(FN)))) then begin
    rn:=Value(FN);
    If rn>pl then rn:=0;
  End Else begin
    FN:=Align(FN);
    RecNo(FN,pl,rn);
  End;
  ClearLine:=TRUE;
  dontshowlist:=false;
  if (fn='') or {(pos('.',fn)=0) or} (rn=0) then
    prfmsg('FBNOMTCF','')
  else begin
    lastcommandovr:=TRUE;
    while (rn<>0) and (not abort) and (not hangup) do begin
      if rn<>0 then begin
        {$I-} reset(ulff); {$I+}
        seek(ulff,rn); read(ulff,f);
        if (filerec(ulff).mode<>fmclosed) then close(ulff);

        abort:=FALSE; next:=FALSE; last:=FALSE;
        if not dontshowlist then begin
          prfmsg('FBSFIPRV','');
          ShowFileInfo(f);
        end else
          dontshowlist:=FALSE;

        repeat
          {$I-} reset(ulff); {$I+}
          seek(ulff,rn); read(ulff,f);
          if (filerec(ulff).mode<>fmclosed) then close(ulff);
          abort:=FALSE;
          if (next) then c:=']' else begin
            DrawPrompt(ClearLine);
            forceonek:=TRUE;
            onek(c,'Q?123456789ACEMPRTVW[]'^M);       {iM Test - added E,P}
            nl;
          end;
          case c of
            '?':begin
                 for t:=1 to 10 do begin
                  movexy(50,1+t);
                  case t of
                   1:prfmsg('FBEDHLP1','');
                   2:prfmsg('FBEDHLP2','');
                   3:prfmsg('FBEDHLP3','');
                   4:prfmsg('FBEDHLP4','');
                   5:prfmsg('FBEDHLP5','');
                   6:prfmsg('FBEDHLP6','');
                   7:prfmsg('FBEDHLP7','');
                   8:prfmsg('FBEDHLP8','');
                   9:prfmsg('FBEDHLP9','');
                   10:prfmsg('FBEDHLP0','');
                  end;
                 end;
                 dontshowlist:=TRUE;
                 ClearLine:=TRUE;
                end;
            '1':begin
                  MoveXY(17,3);
                  cl(2);
                  buf:=f.filename;
                  input(fn,12);
                  if (fn<>'') then begin
                    if not (((exist(memuboard.dlpath+fn)) and (exist(memuboard.dlpath+sqoutsp(f.filename)))))
                    then begin
                      assign(ff,memuboard.dlpath+f.filename);
                      {$I-} rename(ff,memuboard.dlpath+fn); {$I+}
                      x:=ioresult;
                      f.filename:=align(fn);
                    end;
                  end;
                  MoveXY(17,3);
                  sprompt(#3#5+f.filename);
                end;
            '2':begin
                  MoveXY(17,4);
                  cl(2);
                  buf:=cstr(f.filepoints);
                  input(s,5);
                  if (s<>'') then f.filepoints:=value(s);
                  MoveXY(17,4);
                  sprompt(#3#5+cstr(f.filepoints));
                end;
            '3':begin
                  MoveXY(17,5);
                  cl(2);
                  buf:=copy(f.description,1,30);
                  inputl(s,30);
                  if s<>'' then f.description:=s;
                  MoveXY(17,5);
                  sprompt(#3#5+F.description);
                end;
            '4':begin
                  MoveXY(17,6);
                  cl(2);
                  buf:=f.date;
                  input(s,8);
                  if (s<>'') then begin f.date:=s; f.daten:=daynum(s); end;
                  MoveXY(17,6);
                  sprompt(#3#5+f.date);
                end;
            '5':begin
                  MoveXY(17,7);
                  cl(2);
                  buf:=cstr(f.nacc);
                  input(s,5);
                  if (s<>'') then f.nacc:=value(s);
                  MoveXY(17,7);
                  sprompt(#3#5+cstr(f.nacc));
                end;
            '6':begin
                  MoveXY(17,8);
                  cl(2);
                  buf:=f.stowner;
                  finduser(s,x);
                  if (x<>0) then begin
                    f.owner:=x;
                    loadurec(u,x);
                    f.stowner:=u.name;
                  end;
                  MoveXY(17,8);
                  sprompt(#3#5+f.stowner);
                end;

            '7':with f do begin
                 prfmsg('FBEDTHDN','');
                 input(s,3);
                 if (bytevalue(s)>=1) and (bytevalue(s)<=255)
                   or ((bytevalue(s)=0) and (s='0')) then disknums[1]:=bytevalue(s);
                 prfmsg('FBEDTODN','');
                 input(s,3);
                 if (bytevalue(s)>=1) and (bytevalue(s)<=255)
                   or ((bytevalue(s)=0) and (s='0')) then disknums[2]:=bytevalue(s);
                end;
            '8':with f do begin
                 MoveXY(17,10);
                 cl(2);
                 buf:=f.FileInfo;
                 inputl(s,6);
                 f.FileInfo:=s;
                 MoveXY(17,10);
                 sprompt(#3#5+f.FileInfo);
                end;
            '9':with f do begin
                 MoveXY(17,11);
                 cl(2);
                 buf:=CrackGroup;
                 inputl(s,6);
                 CrackGroup:=s;
                 MoveXY(17,11);
                 sprompt(#3#5+CrackGroup);
                end;
            'A':with f do begin
                  MoveXY(17,12);
                  cl(2);
                  buf:=cstr(fileto);
                  inputl(s,5);
                  fileto:=value(s);
                  MoveXY(17,12);
                  sprompt(#3#5+CStr(FileTo));
                end;
            'C':begin
                  loadurec(u,f.owner);
                  prfmsg('FBEDFPED',cstr(u.filepoints));
                  mpl(6); input(s,6);
                  if (s<>'') then begin
                    inc(u.filepoints,value(s));
                    saveurec(u,f.owner);
                  end;
                end;
            'E':if cso then begin                      {iM Test}
                  Search4User(f.stowner,x);
                  EditUsers(x);      { User Editor w/ Current Uploader }
                  ShowFileInfo(f);
                end;
            'M':with f do begin
                  if (isrequest in filestat) then filestat:=filestat-[isrequest]
                    else filestat:=filestat+[isrequest];
                    ShowFileInfo(f);
                end;
            'P':if fso then begin
                  SendEMail(f.stowner,'Upload of: '+f.filename);    {iM Test}
                  ShowFileInfo(f);
                end;
            'R':with f do begin
                  if (resumelater in filestat) then filestat:=filestat-[resumelater]
                    else filestat:=filestat+[resumelater];
                    ShowFileInfo(f);
                end;
            'T':begin
                  with f do
                    if (notval in filestat) then filestat:=filestat-[notval]
                      else filestat:=filestat+[notval];

                  loadurec(u,f.owner);

                  if (not aacs1(u,f.owner,systat.ulvalreq)) then
                    creditfile(u,f.owner,f,not (notval in f.filestat));
                  ShowFileInfo(f);
                end;
            'V':begin
                  if (f.vpointer=-1) then begin
                    prfmsg('FBEDNOVB','');
                    if pynq(getmsg('FBEDCVEQ','')) then begin
                      v.descr[1]:='';
                      f.vpointer:=nfvpointer;
                      assign(verbf,systat.SystemPath+'verbose.dat');
                      reset(verbf); seek(verbf,f.vpointer); write(verbf,v);
                      reset(verbf);
                    end;
                  end;
                  if (f.vpointer<>-1) then begin
                    dontshowlist:=FALSE;
                    repeat
                      if (not dontshowlist) then begin
                        nl;
                        verbfileinfo(f.vpointer,TRUE,abort,next);
                        {$I-} reset(verbf); {$I+}
                        seek(verbf,f.vpointer); read(verbf,v);
                        close(verbf);
                        nl;
                      end;
                      dontshowlist:=FALSE;
                      sel:=^M'Q?DP';
                      for x:=1 to 10 do begin
                        sel:=sel+chr(x+48);
                        if v.descr[x]='' then x:=10;
                      end;
                      prfmsg('FBEDVEPT',sel[length(sel)]);
                      onek(c1,sel);
                      prfmsg('FBEDVEZZ','');
                      case c1 of
                        '?':begin
                              prfmsg('FBEDVEHP',sel[length(sel)]);
                              dontshowlist:=TRUE;
                            end;
                        '1'..':':
                            begin
                              prfmsg('FBEDVENL','');
                              mpl(76); inputl(s,76);
                              if (s<>'') then begin
                                if (s=' ') then
                                  if pynq(getmsg('FBSETNUL','')) then s:='';
                                v.descr[ord(c1)-48]:=s;
                                if (c1=sel[length(sel)]) and (c1<>':') then
                                  v.descr[ord(c1)-47]:='';
                                {$I-} reset(verbf); {$I+}
                                {$I-} seek(verbf,f.vpointer); {$I+}
                                if (ioresult=0) then write(verbf,v);
                                if (filerec(verbf).mode<>fmclosed) then close(verbf);
                              end;
                            end;
                        'D':if pynq(getmsg('FBARESUR','')) then begin
															v.descr[1]:='';
															{$I-} reset(verbf); {$I+}
                              {$I-} seek(verbf,f.vpointer); {$I+}
															if (ioresult=0) then write(verbf,v);
															if (filerec(verbf).mode<>fmclosed) then close(verbf);
															f.vpointer:=-1;
															c1:='Q';
														end;
												'P':begin
															{Open verbose for "FileSize" command}
															{$I-} reset(verbf); {$I+}
															{$I-} seek(verbf,f.vpointer); {$I+}
                              prfmsg('FBEDVECP',cstr(filesize(verbf)-1));
                              mpl(5); input(s,10);
															if (s<>'') then begin
																val(s,i,x);
																if ((i>=-1) and (i<=filesize(verbf)-1)) then
																	f.vpointer:=i;
															end;
															if (filerec(verbf).mode<>fmclosed) then close(verbf);
														end;
											end;
										until (c1 in ['Q',' ',^M]) or (hangup) or (f.vpointer=-1);
										if (filerec(verbf).mode<>fmclosed) then close(verbf);
										dontshowlist:=FALSE;
                  end;
                end;
            'W':begin
                  loadurec(u,f.owner);
                  prfmsg('FBEDWCWN','');
                  if pynq(getmsg('FBEDWCQ','')) then
                    creditfile(u,f.owner,f,FALSE);
                end;
             '[':if num<=0 then last:=TRUE;  {Only works if no file # given. 95á9}
          else next:=TRUE;
          end;
          {$I-} reset(ulff); {$I+}
          seek(ulff,rn); write(ulff,f);
          if (filerec(ulff).mode<>fmclosed) then close(ulff);
        until (c in ['Q',' ']) or (hangup) or (next) or (last);
        if (c='Q') then abort:=TRUE;
      end;
      if last then lrecno(fn,pl,rn) else nrecno(fn,pl,rn);
    end;
    if (filerec(ulff).mode<>fmclosed) then close(ulff);
  end;
  dosansion:=FALSE;
End;

{ Move the selected files. }
Procedure MoveFiles(num:integer;var moved:boolean);
Var
  ff:file;  { Input binary file }
  f,f1:ulfrec;  { File directory entry }
  v:verbrec;  { Extended file description }
  s,s1,s2,s3,fl,fn:astr;  { Archive file list, File name }
  x,x1,i:longint;
  pl,rn,dbn,oldfileboard,oldf:integer;  { File record position or block count, Record number, File area to check, Previous selection to restore, Saved fileboard }
  c:char;
  espace,nospace,done,abort,next,ok:boolean;  { Loop control, cancellation and selection state }
  ram:integer;

Begin
  fiscan(pl); moved:=false;
  prfmsg('FBMVFILH','');
  if (num<=0) then gfn(fn) else fn:=cstr(num);
  abort:=FALSE; next:=FALSE;
{  nl;}
  fiscan(pl);
  if (baddlpath) then exit;
  If (Value(FN)>0) and (Length(FN)=Length(cstr(Value(FN)))) then begin
    rn:=Value(FN);
    If rn>pl then rn:=0;
  End Else begin
    FN:=Align(FN);
    RecNo(FN,pl,rn);
  End;
{  recno(fn,pl,rn);
  if (baddlpath) then exit; }
  if (fn='') or {(pos('.',fn)=0) or} (rn=0) then
    prfmsg('FBNOMTCF','')
  else begin
    lastcommandovr:=TRUE;
    c:=#0;
    while (rn<>0) and (pl<>0) and (rn<=pl) and
	  (not abort) and (not hangup) do begin
     moved:=false;
     if (rn<>0) and (pl<>0) then begin
	{$I-} reset(ulff); {$I+}
	seek(ulff,rn); read(ulff,f);
	if (filerec(ulff).mode<>fmclosed) then close(ulff);
	if (c<>'?') then begin
	  nl;
	  fileinfo(f,FALSE,abort,next);
	  nl;
	end;
  if (next) then c:='N' else begin
    prfmsg('FBMVFPMT','');
    onek(c,'QMN?'^M);
	end;
	case c of
	  ^M:c:=#0;  {* do nothing *}
    '?':prfmsg('FBMVFHLP','');
	  'M':begin
{conftemp:=fileconf;}
{fileconf:=0;}
{nl;}
{fbaselist;} {iM Test 95á6}
          done:=FALSE;
          repeat
            prfmsg('FBMVFPT2','');
            input(s1,3); dbn:=value(s1);
            if (s1='?') then begin fbaselist; {nl;} end else
            if (s1='Q') or ((dbn=0) and (s1<>'0')) then done:=TRUE else
            if (dbn<0) or (dbn>maxulb) then prfmsg('FBCANTMT','')
            else begin
              oldfileboard:=fileboard;
              oldf:=fileboard;
              dbn:=fconfpk^[dbn];   {iM Test 95á6 - loads CONF PACKED vars}
              if fbaseac(dbn) then ram:=ram; {LOADS THE BOARD UP}
              fileboard:=dbn;
              if (fileboard=oldfileboard) then prfmsg('FBCANTMT','')
              else begin
                fileboard:=oldfileboard;
                done:=TRUE;
                loaduboard(fileboard);   {From Base}
                fl:=memuboard.dlpath+f.filename;
                s2:=fexpand(bslash(FALSE,memuboard.dlpath));
                loaduboard(dbn);         {To Base}
                s3:=fexpand(bslash(FALSE,memuboard.dlpath));
                ok:=TRUE;
                varstr:=memuboard.name+'~'+s2+'~'+cstrl(freek(exdrv(s2)));
                varstr:=varstr+'~'+s3+'~'+cstrl(freek(exdrv(s3)));
                prfmsg('FBMOVEST',varstr);

                if (s2=s3) or (exist(s3+'\'+f.filename)) then begin
                  if (s2=s3) then prfmsg('FBNMNDPS','');
                  if (exist(s3+'\'+f.filename)) then prfmsg('FBNMNFAE','');
                  if not pynq(getmsg('FBNMNMDA','')) then exit;
                  espace:=TRUE;
                  ok:=TRUE;
                end else
                if (exist(fl)) then begin
                  espace:=TRUE;
                  assign(ff,fl);
                  {$I-}
                  reset(ff,1); i:=trunc(filesize(ff)/1024.0)+1;
                  close(ff);
                  {$I+}
                  x1:=exdrv(memuboard.dlpath);  { uboards[dbn] *}
                  prfmsg('FBMVPRG','');
                  movefile(ok,nospace,TRUE,fl,memuboard.dlpath+f.filename);
                                             { ^^^^^^^^^ uboards[dbn] }
                  moved:=true;
                  if (ok) then prfmsg('FBMOVOK','');
                  if (not ok) then begin
                    if (not nospace) then prfmsg('FBMOVF1','') else
                    prfmsg('FBMOVF2',chr(x1+64));
                  end;
                end else
                  prfmsg('FBMVFNAE','');
                if ((espace) and (ok)) or (not exist(fl)) then begin
                  prfmsg('FBMVFREC','');
                  moved:=TRUE;
                  fiscan(pl);
                  deleteff(rn,pl,FALSE);
                  oldfileboard:=fileboard; fileboard:=dbn;
                  fiscan(pl);
                  if (baddlpath) then exit;
                  v.descr[1]:=#1#1#0#1#1;
                  newff(f,v);
                  fileboard:=oldfileboard;
                  dec(lrn); fiscan(pl);
                  if (baddlpath) then exit;
                  sysoplog('Moved "'+sqoutsp(f.filename)+'" From Dir #'+
                     cstr(fileboard)+' To Dir #'+cstr(dbn));
                end;
                prfmsg('FBMVDONE','');
                c:='N';
              end;
            end;
          until ((done) or (hangup));
	      end;
	end;
	if (c<>'?') {and (not moved)} then nrecno(fn,pl,rn);
	abort:=FALSE; next:=FALSE;
	if (c='Q') then abort:=TRUE;
      end;
    end;
  end;
End;

End.
