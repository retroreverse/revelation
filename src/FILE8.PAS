{ Transfer limits, logging and protocol invocation. }
{$A+,B+,E+,F+,I+,L+,N-,O+,R-,S+,V-}
unit file8;

interface

uses
  crt,dos,overlay,myio,
  file0,  file7,  execbat,   common;

procedure ymbadd(fname:astr);
procedure send1(fn:astr; var dok,kabort:boolean);
procedure receive1(fn:astr; msgupload,resumefile:boolean; var dok,kabort,addbatch:boolean);

implementation

Uses file6;

{ Sound the terminal bell. }
procedure abeep;
var a,b,c,i,j:integer;
begin
  for j:=1 to 3 do begin
    for i:=1 to 3 do begin
      a:=i*500;
      b:=a;
      while (b>a-300) do begin
        sound(b);
        dec(b,50);
        c:=a+1000;
        while (c>a+700) do begin
          sound(c); dec(c,50);
          delay(2);
        end;
      end;
    end;
    delay(50);
    nosound;
  end;
end;

{ Check the caller's download allowance. }
function checkfileratio:integer;
var i,r,t:real;
    j:integer;
    badratio:boolean;  { Transfer ratio exceeded }
begin
  t:=thisuser.dk;
  if (numbatchfiles<>0) then
    for j:=1 to numbatchfiles do begin
      loaduboard(batch[j].section);
      if (not (fbnoratio in memuboard.fbstat)) then
        t:=t+(batch[j].blks div 8);
    end;
  badratio:=FALSE;
  r:=(t+0.001)/(thisuser.uk+0.001);
  if (r>dlkratio[thisuser.sl]) then badratio:=TRUE;
  i:=(thisuser.downloads+numbatchfiles+0.001)/(thisuser.uploads+0.001);
  if (i>dlratio[thisuser.sl]) then badratio:=TRUE;
  if ((aacs(systat.nodlratio)) or (fnodlratio in thisuser.ac)) then
    badratio:=FALSE;
  if (not systat.uldlratio) then badratio:=FALSE;
  checkfileratio:=0;
  if (badratio) then
    if (numbatchfiles=0) then checkfileratio:=1 else checkfileratio:=2;
  if (fileboard<>-1) then loaduboard(fileboard);
  if (fbnoratio in memuboard.fbstat) then checkfileratio:=0;
end;

{ Add a file to the transfer queue. }
procedure ymbadd(fname:astr);
var t1,t2:real;
    f:file of byte;  { File of byte records }
    ff:ulfrec;  { File directory entry }
    dt:datetimerec;  { Calendar and clock fields }
    sof:longint;  { File length }
    ior:word;
    slrn,rn,pl,fblks:integer;  { Saved transfer log entry, Record number, File record position or block count, File block count }
    slfn:astr;  { Saved transfer log entry }
begin
  nl;
  fname:=sqoutsp(fname);
  if (exist(fname)) then begin
    assign(f,fname);
    {$I-} reset(f); {$I+}
    sof:=filesize(f);
    fblks:=trunc((sof+127.0)/128.0);
    t1:=rte*fblks;
    close(f);
    t2:=batchtime+t1;
    if (t2>nsl) then prfmsg('FBNETINQ','') else
      if (numbatchfiles=20) then prfmsg('FBBQFULL','') else begin
        inc(numbatchfiles);
        with batch[numbatchfiles] do begin
          if (fileboard<>-1) then begin
            slrn:=lrn; slfn:=lfn;
            recno(stripname(fname),pl,rn);
            {$I-} reset(ulff); {$I+}
            seek(ulff,rn); read(ulff,ff);
            fiscan(pl);
            if (filerec(ulff).mode<>fmclosed) then close(ulff);
            lrn:=slrn; lfn:=slfn;
            pts:=ff.filepoints;
            blks:=ff.blocks;
          end else begin
            pts:=unlisted_filepoints;
            blks:=fblks;
          end;
          fn:=sqoutsp(fname);
          tt:=t1;
          section:=fileboard;
          batchtime:=t2;

          sysoplog('Added '+stripname(fn)+' To Batch Queue.');
          prfmsg('FBBADD','');
          r2dt(batchtime,dt);
          varstr:=cstr(numbatchfiles)+'~'+longtim(dt);
          prfmsg('FBBATCH',varstr);
        end;
      end;
  end else prfmsg('FBFDEXT','');
end;

{ Log the completed transfer. }
procedure addtologupdown;
var s:astr;
begin
  s:='  ULs: '+cstr(trunc(thisuser.uk))+'k in '+cstr(thisuser.uploads)+' file';
  if thisuser.uploads<>1 then s:=s+'s';
  s:=s+'  -  DLs: '+cstr(trunc(thisuser.dk))+'k in '+cstr(thisuser.downloads)+' file';
  if thisuser.downloads<>1 then s:=s+'s';
  sysoplog(s);
end;

{ Send files through the selected protocol. }
procedure send1(fn:astr; var dok,kabort:boolean);
var f:text;  { Working text stream }
    ff:file;  { Working binary file }
    f1:ulfrec;  { File directory entry }
    nfn,cp,slfn,s:astr;  { Destination filename, Result of bproline1, Saved transfer log entry }
    st:real;  { Timer sample }
    filsize:longint;  { File size in bytes }
    dcode:word; { dos exit code }
    p,i,sx,sy,t,pl,rn,slrn,errlevel:integer;  { Saved cursor position, File record position or block count, Record number, Saved transfer log entry, Process exit status }
    g,c:char;
    done1,foundit:boolean;  { Loop exit flag, Match located }
begin
  done1:=FALSE;
  reset(xf);
    repeat
      prfmsg('FBPROTP','');
      mpkey(s);
      if (s='?') then begin
        prfmsg('FBPINFP','');
        showprots(FALSE,TRUE,FALSE,FALSE);
      end else begin
        p:=findprot(s,FALSE,TRUE,FALSE,FALSE);
        if (p=-99) then prfmsg('FBPINVE','') else done1:=TRUE;
      end;
    until (done1) or (hangup);

  dok:=TRUE; kabort:=FALSE;
  if (-p in [1,2,3,4,12]) or (p in [1..200]) then
    case checkfileratio of
      1:begin
        varstr:=cstr(trunc(thisuser.dk))+'~'+cstr(thisuser.downloads)+'~'+cstr(trunc(thisuser.uk))+'~'+cstr(thisuser.uploads);
          varstr:=varstr+'~'+cstr(dlratio[thisuser.sl])+'~'+cstr(dlkratio[thisuser.sl]);
          prfmsg('FBBADRA',varstr);
          sysoplog('Tried to download while ratio out of balance:');
          addtologupdown;
          p:=-11;
        end;
      2:begin
          prfmsg('FBBADRB','');
          sysoplog('Tried to add to batch queue while ratio out of balance:');
          addtologupdown;
          p:=-11;
        end;
    end;
  if (p>=0) then begin seek(xf,p); read(xf,protocol); end;
  close(xf);
  lastprot:=p;
  case p of
   -12:ymbadd(fn);
   -11:;
   -10:begin dok:=FALSE; kabort:=TRUE; end;
   -1:sendascii(fn);
   else
      if (incom) then begin
        cp:=bproline1(Systat.ProtocolPath+protocol.dlcmd);
        bproline(cp,sqoutsp(fn));

        if (useron) then prfmsg('FBSNDRDY','');
        If (useron) then shel(caps(thisuser.name)+' is downloading!') else
                       shel('Sending file(s)...');

        NodeUpDate(getmsg('NDDLFILE',''));
        pexecbatch(FALSE,'tgtemp2.bat','tgtest2.$$$',start_dir,cp,errlevel);
        NodeUpDate(getmsg('NDAVL4PG',''));

        shel2;

        foundit:=FALSE; i:=0;
        while ((i<6) and (not foundit)) do begin
          inc(i);
          if (value(protocol.dlcode[i])=errlevel) then foundit:=TRUE;
        end;
        dok:=TRUE;
        if ((foundit) and (not (xbxferokcode in protocol.xbstat))) then dok:=FALSE;
        if ((not foundit) and (xbxferokcode in protocol.xbstat)) then dok:=FALSE;
      end;
  end;

  if (not useron) and (not kabort) then begin
    cursoron(FALSE);
    setwindow(ShellWindow,36,8,80,12,4,0,1);
    gotoxy(3,2); tc(14);
    if dok then write('Transfer Successful.') else
                write('Transfer Unsuccessful.');
    st:=timer;
    while (not keypressed) and (tcheck(st,5)) do abeep;
    if keypressed then c:=readkey;
    removewindow(ShellWindow);
    cursoron(TRUE);
    incom:=FALSE; outcom:=FALSE;
  end;
end;

{ Receive files through the selected protocol. }
procedure receive1(fn:astr; msgupload,resumefile:boolean; var dok,kabort,addbatch:boolean);
var cp,nfn,s:astr;  { Result of bproline1, Destination filename }
    st:real;  { Timer sample }
    filsize:longint;  { File size in bytes }
    p,i,t,fno,sx,sy,nof,errlevel:integer;  { Saved cursor position, Process exit status }
    c:char;
    b,done1,foundit:boolean;  { Loop exit flag, Match located }
begin
  done1:=FALSE;
  reset(xf);
  repeat
    prfmsg('FBPROTP','');
    mpkey(s);
    if (s='?') then begin
      prfmsg('FBPINFP','');
      showprots(TRUE,FALSE,FALSE,resumefile);
    end else begin
      p:=findprot(s,TRUE,FALSE,FALSE,resumefile);
      if not msgupload then
        if (p=-99) then prfmsg('FBPINVE','') else done1:=TRUE
      else if ((p=-99) or (p=-11) or (p=-12)) then prfmsg('FBPINVE','') else done1:=TRUE;
    end;
  until (done1) or (hangup);

  if (not useron) then begin incom:=TRUE; outcom:=TRUE; end;
  dok:=TRUE; kabort:=FALSE;
  if (p>=0) then begin seek(xf,p); read(xf,protocol); end;
  close(xf);
  case p of
   -12:addbatch:=TRUE;
   -11,-10:begin dok:=FALSE; kabort:=TRUE; end;
   -1:recvascii(fn,dok,rte);
  else
      if (incom) then begin
        cp:=bproline1(Systat.ProtocolPath+protocol.ulcmd);
        bproline(cp,sqoutsp(fn));

        if (useron) then prfmsg('FBRCVRDY','');
        if (useron) then shel(thisuser.name+' is uploading!') else
                       shel('Receiving file(s)...');
        b:=systat.swapshell; systat.swapshell:=FALSE;
        NodeUpDate(getmsg('NDULFILE',''));
        pexecbatch(FALSE,'tgtemp2.bat','tgtest2.$$$',start_dir,cp,errlevel);
        NodeUpDate(getmsg('NDAVL4PG',''));
        systat.swapshell:=b;
        shel2;

        foundit:=FALSE; i:=0;
        while ((i<6) and (not foundit)) do begin
          inc(i);
          if (value(protocol.ulcode[i])=errlevel) then foundit:=TRUE;
        end;

        dok:=TRUE;
        if ((foundit) and (not (xbxferokcode in protocol.xbstat))) then dok:=FALSE;
        if ((not foundit) and (xbxferokcode in protocol.xbstat)) then dok:=FALSE;
      end;
  end;

  if (not useron) and (not kabort) then begin
    cursoron(FALSE);
    setwindow(ShellWindow,36,8,80,12,4,0,1);
    gotoxy(3,2); tc(14);
    if (dok) then write('Transfer Successful.') else
      write('Transfer Unsuccessful.');
    st:=timer;
    while (not keypressed) and (tcheck(st,5)) do abeep;
    if (keypressed) then c:=readkey;
    removewindow(ShellWindow);
    cursoron(TRUE);
    incom:=FALSE; outcom:=FALSE;
  end;
end;

end.
