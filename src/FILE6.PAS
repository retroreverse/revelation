{ Transfer protocols and batch downloads. }
{$A+,B+,E+,F+,I+,L+,N-,O+,R-,S+,V-}
unit file6;

interface

uses
	crt,dos,overlay,
  file0,
  file2,
  execbat,
	common;

procedure delbatch(n:integer);
procedure mpkey(var s:astr);
procedure CheckForUnSentDLs(var tblks:longint; var tpts:integer; var lng:longint);
procedure DisplayDLStats(tnfils:integer; var tnfils1:integer; var lng:longint;
          tpts:integer; tblks:longint; tblks1:longint; tpts1:integer);
function bproline1(cline:astr):astr;
procedure bproline(var cline:astr; filespec:astr);
function okprot(prot:protrec; ul,dl,batch,resume:boolean):boolean;
procedure showprots(ul,dl,batch,resume:boolean);
function findprot(cs:astr; ul,dl,batch,resume:boolean):integer;
procedure figuresucc(dok:boolean;readlog:boolean;var tnfils:integer;
          var tblks:longint;var tpts:integer;var tnfils1:integer;
          var tblks1:longint;var tpts1:integer;var toxfer:integer);
procedure batchdl;
procedure listbatchfiles;
procedure removebatchfiles;
procedure clearbatch;

implementation

Uses file1,file9;

{This procedure is undefined.}
{ Update batch accounting. }
procedure addnacc(i:integer; s:astr);
var f:ulfrec;  { File directory entry }
    oldboard,pl,rn:integer;  { Previous selection to restore, File record position or block count, Record number }
begin
  if (i<>-1) then begin
    oldboard:=fileboard; fileboard:=i;
    s:=sqoutsp(stripname(s));
    recno(s,pl,rn); {* opens ulff *}
    if rn<>0 then begin
      {$I-} reset(ulff); {$I+}
      seek(ulff,rn); read(ulff,f);
      inc(f.nacc);
      seek(ulff,rn); write(ulff,f);
    end;
    fileboard:=oldboard;
		if (filerec(ulff).mode<>fmclosed) then close(ulff);
  end;
end;


{ Remove a queued download. }
procedure delbatch(n:integer);
var c:integer;
begin
  if ((n>=1) and (n<=numbatchfiles)) then begin
    batchtime:=batchtime-batch[n].tt;
    if (n<>numbatchfiles) then
      for c:=n to numbatchfiles-1 do batch[c]:=batch[c+1];
    dec(numbatchfiles);
  end;
end;

{ Read a protocol selection key. }
procedure mpkey(var s:astr);
var sfqarea,smqarea:boolean;  { Result of fqarea, Result of mqarea }
begin
  sfqarea:=fqarea; smqarea:=mqarea;
	fqarea:=FALSE; mqarea:=FALSE;

  mmkey(s);

  fqarea:=sfqarea; mqarea:=smqarea;
end;


{ Look for queued files left unsent. }
procedure CheckForUnSentDLs(var tblks:longint; var tpts:integer; var lng:longint);

var s:astr;
    n:integer;

begin
  if (numbatchfiles<>0) then begin
    tblks:=0; tpts:=0;
    for n:=1 to numbatchfiles do begin
      tblks:=tblks+batch[n].blks;
      tpts:=tpts+batch[n].pts;
    end;
		lng:=tblks; lng:=lng*128;
    varstr:=cstr(numbatchfiles)+'~'+cstrl(lng);
    if (tpts<>0) then begin
      varstr:=varstr+'~'+cstr(tpts);
      prfmsg('FBNXFB',varstr);
    end else prfmsg('FBNXFA',varstr);
  end;
end;

{ Show download statistics. }
procedure DisplayDLStats(tnfils:integer; var tnfils1:integer; var lng:longint;
          tpts:integer; tblks:longint; tblks1:longint; tpts1:integer);
begin
        {The Start Of Some Bullshit, That I do Not Know If It Works}
  lng:=tblks; lng:=lng*128;
  if (tnfils=0) then varstr:='No' else varstr:=cstr(tnfils);
  varstr:=varstr+'~'+cstrl(lng);
  if (tpts<>0) then begin
    varstr:=varstr+'~'+cstr(tpts);
    prfmsg('FBDLTB',varstr);
  end else prfmsg('FBDLTA',varstr);

  if (tnfils1<>tnfils) then begin
    if (tnfils<tnfils1) then tnfils1:=tnfils;

    lng:=tblks1; lng:=lng*128;
    if (tnfils1=0) then varstr:='No' else varstr:=cstr(tnfils1);
    varstr:=varstr+'~'+cstrl(lng);
		if (tpts1<>0) then begin
      varstr:=varstr+'~'+cstr(tpts1);
      prfmsg('FBDLCB',varstr);
    end else prfmsg('FBDLCA',varstr);
  end;
        {The End Of The Bullshit That Might Not Work Properly}
end;

{ Format a protocol detail line. }
function bproline2(cline:astr):astr;
var s:astr;
begin
  s:=substall(cline,'%C',start_dir);
  s:=substall(s,'%G',copy(systat.SystemPath,1,length(systat.SystemPath)-1));
  bproline2:=s;
end;

{ Format a protocol heading. }
function bproline1(cline:astr):astr;
var s,s1:astr;
begin
  if ((not incom) and (not outcom)) then s1:=cstrl(modemr.maxbaud) else s1:=connectspd;
  s:=substall(cline,'%B',s1);
  s:=substall(s,'%L',bproline2(protocol.dlflist));
  s:=substall(s,'%P',cstr(modemr.comport));
  s:=substall(s,'%T',bproline2(protocol.templog));
  bproline1:=bproline2(s);
end;

{ Format a protocol listing entry. }
procedure bproline(var cline:astr; filespec:astr);
const lastpos:integer=-1;
begin
  if (pos('%F',cline)<>0) then begin
    lastpos:=pos('%F',cline)+length(filespec);
    cline:=substall(cline,'%F',filespec);
  end else begin
    insert(' '+filespec,cline,lastpos);
    inc(lastpos,length(filespec)+1);
  end;
end;

{ Test whether the protocol is available. }
function okprot(prot:protrec; ul,dl,batch,resume:boolean):boolean;
var s:astr;
begin
  okprot:=FALSE;
  with prot do begin
    if (ul) then s:=ulcmd else if (dl) then s:=dlcmd else s:='';
    if (s='NEXT') and ((ul) or (batch) or (resume)) then exit;
    if (s='BATCH') and ((batch) or (resume)) then exit;
    if (batch<>(xbisbatch in xbstat)) then exit;
    if (resume<>(xbisresume in xbstat)) then exit;
    if (not (xbactive in xbstat)) then exit;
    if (not aacs(acs)) then exit;
    if (s='') then exit;
  end;
  okprot:=TRUE;
end;

{ List available transfer protocols. }
procedure showprots(ul,dl,batch,resume:boolean);
var s:astr;
		i:integer;
    abort,next:boolean;  { Cancellation requested, Skip to the next entry }
begin
  nofile:=TRUE;
  if (resume) then printf('protres')
  else begin
    if (batch) and (ul) then printf('protbul');
    if (batch) and (dl) then printf('protbdl');
    if (not batch) and (ul) then printf('protsul');
    if (not batch) and (dl) then printf('protsdl');
  end;
  if (nofile) then begin
    {$I-} reset(xf); {$I+}
    seek(xf,0);
    abort:=FALSE; next:=FALSE; i:=0;
    while ((i<=filesize(xf)-1) and (not abort)) do begin
      read(xf,protocol);
      if (okprot(protocol,ul,dl,batch,resume)) then prfmsg('FBPRTDES',protocol.descr);
      if (not empty) then wkey(abort,next);
      inc(i);
		end;
  end;
end;

(* XF should be OPEN  --
   returns:
     (-1):Ascii   (xx):Xmodem   (xx):Xmodem-CRC   (xx):Ymodem
     (-10):Quit   (-11):Next    (-12):Batch       (-99):Invalid (or no access)
   else, the protocol #
*)
{ Look up the selected protocol. }
function findprot(cs:astr; ul,dl,batch,resume:boolean):integer;
var s:astr;
    i:integer;
    done:boolean;  { Loop exit flag }
begin
  findprot:=-99;
  if (cs='') then exit;
  {$I-} reset(xf); {$I+}
  seek(xf,0);
  done:=FALSE; i:=0;
	while ((i<=filesize(xf)-1) and (not done)) do begin
    read(xf,protocol);
    with protocol do
      if (cs=ckeys) then
        if (okprot(protocol,ul,dl,batch,resume)) then begin
          if (ul) then s:=ulcmd else if (dl) then s:=dlcmd else s:='';
          if (s='ASCII') then begin done:=TRUE; findprot:=-1; end
          else if (s='QUIT') then begin done:=TRUE; findprot:=-10; end
          else if (s='NEXT') then begin done:=TRUE; findprot:=-11; end
          else if (s='BATCH') then begin done:=TRUE; findprot:=-12; end
          else if (s<>'') then begin done:=TRUE; findprot:=i; end;
        end;
    inc(i);
  end;
end;

{ Determine whether the transfer succeeded. }
procedure figuresucc(dok:boolean;readlog:boolean;var tnfils:integer;
          var tblks:longint;var tpts:integer;var tnfils1:integer;
          var tblks1:longint;var tpts1:integer;var toxfer:integer);

var filestr,statstr:astr;  { Transfer log filename field, Transfer log status field }
    foundit:boolean;  { Match located }
    batfile,tfil:text;  { Working text stream }
    s:astr;
    n:integer;

  { Determine whether the transfer succeeded. }
  function wasok:boolean;
  var i:integer;
      foundcode:boolean;  { Matching result code found }
   begin
    foundcode:=FALSE; i:=0;
    while ((i<6) and (not foundcode)) do begin
      inc(i);
       if (protocol.dlcode[i]<>'') and
          (protocol.dlcode[i]=copy(statstr,1,length(protocol.dlcode[i]))) then
          foundcode := true
    end;
    wasok:=TRUE;
    if ((foundcode) and (not (xbxferokcode in protocol.xbstat))) then dok:=FALSE;
    if ((not foundcode) and (xbxferokcode in protocol.xbstat)) then dok:=FALSE;
	end;

  { Strip the remote serial field from a DSZ log entry. }
  Procedure KillRemoteSerNo(var FileStr:astr);  { Kills Remote's Serial Number from DSZLOG }
  var i:integer;
  begin
    i:=0;
    repeat
      inc(i)
    until FileStr[i] = ' ';
    Delete(FileStr,i,10);
  end;

begin
  readlog:=FALSE;
  if (protocol.templog<>'') then begin
    assign(batfile,bproline1(protocol.templog));
    {$I-} reset(batfile); {$I+}
    if (ioresult=0) then begin
      assign(tfil,bproline1(protocol.dloadlog));
       {$I-} append(tfil); {$I+}
			if (ioresult<>0) then rewrite(tfil);
       readlog:=TRUE;
      while (not eof(batfile)) do begin
        readln(batfile,s); writeln(tfil,s);
        filestr:=copy(s,protocol.logpf,length(s)-(protocol.logpf-1));
        statstr:=copy(s,protocol.logps,length(s)-(protocol.logps-1));
        if filestr[1] = ' ' then delete(filestr,1,1);
        KillRemoteSerNo(filestr);
        foundit:=FALSE; n:=0;
        while ((n<numbatchfiles) and (not foundit)) do begin
          inc(n);
          if (allcaps(batch[n].fn)=allcaps(filestr)) then foundit:=TRUE;
        end;
        if (foundit) then begin
          if (wasok) then begin
            sysoplog(#3#5+'Batch downloaded "'+stripname(batch[n].fn)+'"');
            tnfils:=tnfils+1;
            tblks:=tblks+batch[n].blks;
            tpts:=tpts+batch[n].pts;
            loaduboard(batch[n].section);

            if (not (fbnoratio in memuboard.fbstat)) then begin
              thisuser.dk:=thisuser.dk+(batch[n].blks div 8);
              thisuser.downloads:=thisuser.downloads+1;
              thisuser.filepoints:=thisuser.filepoints-batch[n].pts;
              inc(tnfils1);                 {iM Test}
              inc(tblks1,batch[n].blks);    {iM Test}
              inc(tpts1,batch[n].pts);      {iM Test}
            end;

            addnacc(batch[n].section,batch[n].fn);
            delbatch(n);
          end else
            sysoplog(#3#7+'Tried batch download "'+stripname(batch[n].fn)+'"');
        end else
          sysoplog(#3#7+'*Batch downloaded unauthorized file? "'+filestr+'"');
      end;
      close(batfile);
      close(tfil);
    end;
	end;
  if (not readlog) then begin
    while (toxfer>0) do begin
      sysoplog(#3#5+'Batch download "'+stripname(batch[1].fn)+'"');
      tnfils:=tnfils+1;
      tblks:=tblks+batch[1].blks;
      tpts:=tpts+batch[1].pts;
      loaduboard(batch[1].section);
      if (not (fbnoratio in memuboard.fbstat)) then begin
        thisuser.dk:=thisuser.dk+(batch[1].blks div 8);
        thisuser.downloads:=thisuser.downloads+1;
        thisuser.filepoints:=thisuser.filepoints-batch[1].pts;
        inc(tnfils1);                  {iM Test}
        inc(tblks,batch[n].blks);      {iM Test}
        inc(tpts1,batch[n].pts);       {iM Test}
      end;
      addnacc(batch[1].section,batch[1].fn);
      delbatch(1); dec(toxfer);
    end;
  end;
end;


{ Send the queued downloads. }
procedure batchdl;
var batfile:text; {@4 file list file}
    xferstart,xferend,tooktime,batchtime1:datetimerec;  { Calendar and clock fields }
    nfn,snfn,s,s1,s2,i,logfile:astr;  { Destination filename, Snfn text, Transfer log path }
    st,tott,tooktime1:real;  { Elapsed transfer time, Transfer time subtotal }
    pointsreqd,tblks,tblks1,cps,lng:longint;  { Credits required, Block count, Transfer subtotal, Characters per second, Data length }
    tpts,tpts1,tnfils,tnfils1:integer;  { Total points, Transfer subtotal, File count }
    sx,sy,hua,n,p,toxfer,rcode:integer;  { Saved cursor position, Pending transfer size, Process exit status }
    c:char;
    swap,done1,dok,kabort,nomore,readlog:boolean;  { Loop control, cancellation and selection state }

  { Prepare a temporary transfer file. }
  function tempfile(i:integer):astr;
  begin
    tempfile:='temp'+cstr(i)+'.$$$';
  end;

  { Select a transfer protocol. }
  procedure sprtcl(c:char; s:astr);
	var wnl:boolean;
  begin
    if copy(s,length(s),1)<>#0 then wnl:=TRUE else wnl:=FALSE;
    if not wnl then s:=copy(s,1,length(s)-1);
    prfmsg('FBPRTCL',c+'~'+s);
    if wnl then prfmsg('FBPRTCLW','');
  end;




begin
  if (numbatchfiles=0) then
    prfmsg('FBBQEMP','')
  else begin
    prfmsg('FBCBDLR','');

    tott:=0.0;
    pointsreqd:=0;
		for n:=1 to numbatchfiles do begin
      tott:=tott+batch[n].tt;
      pointsreqd:=pointsreqd+batch[n].pts
    end;

    varstr:=cstr(numbatchfiles)+'~'+ctim(tott)+'~'+ctim(nsl);
    prfmsg('FBBRBOX',varstr);

    if (thisuser.filepoints<pointsreqd) and (pointsreqd>0) and
       (not aacs(systat.nofilepts)) and         {No FP Checking for user}
       (not (fnofilepts in thisuser.ac)) and    {User Flag 3}
       (systat.fileptratio) then begin      {Use FP Ratios?}
          prfmsg('FBDLIFP','');
          exit;
       end;


    if (tott>nsl) then begin
      prfmsg('FBBRITD','');
      exit;
    end;

    reset(xf);
    done1:=FALSE;
    repeat
      prfmsg('FBBPROTP','');
      mpkey(i);
      if (i='?') then begin
        prfmsg('FBBFSP','');
        showprots(FALSE,TRUE,TRUE,FALSE);
      end else begin
        p:=findprot(i,FALSE,TRUE,TRUE,FALSE);
        if (p=-99) then prfmsg('FBPINVE','') else done1:=TRUE;
			end;
    until (done1) or (hangup);
    if (p<>-10) then begin
			seek(xf,p); read(xf,protocol); close(xf);
      prfmsg('FBHUAXF','');
			onek(c,'ANYM'^M); if (c=^M) then c:='N';
			hua:=pos(c,'ANYM');
			dok:=TRUE;
			if (hua<>1) then begin
				tblks:=0; tpts:=0; tnfils:=0;
				tblks1:=0; tpts1:=0; tnfils1:=0;

{        nl; nl; }

				nfn:=bproline1(Systat.ProtocolPath+protocol.dlcmd);
				toxfer:=0; tott:=0.0;
				if (pos('%F',Systat.ProtocolPath+protocol.dlcmd)<>0) then begin
					done1:=FALSE;
					while ((not done1) and (toxfer<numbatchfiles)) do begin
						inc(toxfer); snfn:=nfn;
						bproline(nfn,batch[toxfer].fn);
						if (length(nfn)>protocol.maxchrs) then done1:=TRUE
							else tott:=tott+batch[toxfer].tt;
					end;
				end;

				if (protocol.dlflist<>'') then begin
					tott:=0.0;
					assign(batfile,bproline1(protocol.dlflist));
					rewrite(batfile);
					for n:=1 to numbatchfiles do begin
						writeln(batfile,batch[n].fn);
						inc(toxfer); tott:=tott+batch[n].tt;
					end;
          close(batfile);
        end;

        (* output x-fer batch file *)
        assign(batfile,'TEMP$$$$.BAT'); rewrite(batfile);
        if (protocol.envcmd<>'') then
          writeln(batfile,bproline1(protocol.envcmd));
        writeln(batfile,nfn);
        writeln(batfile,'exit');
        close(batfile);

        (* delete old log file *)
        if (exist(bproline1(protocol.templog))) then begin
          assign(batfile,bproline1(protocol.templog));
          {$I-} erase(batfile); {$I+}
        end;

        r2dt(batchtime,batchtime1);
        if (useron) then
          prfmsg('FBTBMSG',longtim(batchtime1));

        if (useron) then shel(caps(thisuser.name)+' Is Batch Downloading!')
                    else shel('Sending File(s)...');

        getdatetime(xferstart);
        swap:=systat.swapshell;
        systat.swapshell:=FALSE;
        NodeUpDate(getmsg('NDBDLFIL',''));
        shelldos('TEMP$$$$.BAT',rcode);
        NodeUpDate(getmsg('NDAVL4PG',''));
        systat.swapshell:=swap;
        shel2;
        getdatetime(xferend);
        timediff(tooktime,xferstart,xferend);

        (* delete TEMP$$$$.BAT batch file *)
				assign(batfile,'TEMP$$$$.BAT');
				{$I-} erase(batfile); {$I+}

				{ Checks Transfers If They exist, and Users Ration STuff }
				figuresucc(dok,readlog,tnfils,tblks,tpts,tnfils1,tblks1,tpts1,toxfer);

				tooktime1:=dt2r(tooktime);
				if (tooktime1>=1.0) then begin
					cps:=tblks; cps:=cps*128;
					cps:=trunc(cps/tooktime1);
				end else
					cps:=0;

				showuserfileinfo;
				commandline('');
{        nl; nl;}

				DisplayDLStats(tnfils,tnfils1,lng,tpts,tblks,tblks1,tpts1);


        varstr:=longtim(tooktime)+'~'+cstr(cps);
        prfmsg('FBBDLINF',varstr);

		{    thisuser.dk:=thisuser.dk+(tblks1 div 8);
				inc(thisuser.downloads,tnfils1);
				dec(thisuser.filepoints,tpts1);    }

				systat.todayzlog.downloads:=systat.todayzlog.downloads+tnfils;
				systat.todayzlog.dk:=systat.todayzlog.dk + (tblks div 8);
				{These Two Might Not Work}


				CheckForUnSentDLs(tblks,tpts,lng);

				case hua of
					3:hangup:=TRUE;
					4:begin
              prfmsg('FBHULCM','');
							st:=timer;
							while (tcheck(st,30)) and (empty) do;
							if (empty) then hangup:=TRUE;
							if (not empty) then
								if upcase(inkey)='H' then
									hangup:=TRUE;
						end;
				end;
			end;
		end;
	end;
end;

{ Display the download queue. }
procedure listbatchfiles;
var tot:record
          pts:integer;  { File credits }
          blks:longint;  { Block count }
          tt:real;  { Transfer time }
        end;
    s:astr;
    i:integer;
    abort,next:boolean;  { Cancellation requested, Skip to the next entry }
begin
  if (numbatchfiles=0) then
    prfmsg('FBBQEMP','')
  else begin
    abort:=FALSE; next:=FALSE;
    with tot do begin
      pts:=0; blks:=0; tt:=0.0;
    end;

  prfmsg('FBBQHDR','');

    i:=1;
    while (not abort) and (not hangup) and (i<=numbatchfiles) do begin
      with batch[i] do begin
        if section=-1 then s:='Unlist' else s:=mrn(cstr(section),4)+'  ';
        varstr:=mn(i,3)+'~'+align(stripname(fn))+'~'+s+'~'+mrn(cstr(pts),4)+'  ';
        varstr:=varstr+'~'+mrn(cstrl(blks div 8),4)+'k '+'~'+ctim(tt);
        if (section<>-1) then begin
          loaduboard(section);
          if (fbnoratio in memuboard.fbstat) then varstr:=varstr+' <No-Ratio>';
        end;

        prfmsg('FBBQLST',varstr);

        tot.pts:=tot.pts+pts;
        tot.blks:=tot.blks+blks;
        tot.tt:=tot.tt+tt;
      end;
      inc(i);
    end;
    with tot do varstr:=mrn(cstr(pts),4)+'~'+mrn(cstrl(blks div 8),5)+'~'+ctim(tt);
    prfmsg('FBBQTOT',varstr);
  end;
end;

{ Remove selected downloads. }
procedure removebatchfiles;
var s:astr;
    i:integer;
begin
  if numbatchfiles=0 then
    prfmsg('FBBQEMP','')
  else
    repeat
      prfmsg('FBRBQP',cstr(numbatchfiles));
      input(s,2); i:=value(s);
      if (s='?') then listbatchfiles;
      if (i>0) and (i<=numbatchfiles) then begin
        prfmsg('FBFOOBQ',stripname(batch[i].fn));
        delbatch(i);
      end;
      if (numbatchfiles=0) then prfmsg('FBBQNE','');
    until (s<>'?');
end;

{ Empty the transfer queue. }
procedure clearbatch;
begin
  prfmsg('FBCBQP','');
  if pynq(getmsg('FBCLRQQ','')) then begin
    numbatchfiles:=0;
    batchtime:=0.0;
    prfmsg('FBBQNE','');
  end;
end;

end.
