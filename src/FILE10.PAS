{ Upload validation and credit. }
{$A+,B+,E+,F+,I+,L+,N-,O+,R-,S+,V-}
unit file10;

interface

uses
  crt,dos,overlay,
  myio,newfile1,
  file0, file1, file2, file9,
  common;

procedure valfiles(b:integer; var abort,next:boolean);
procedure validatefiles;

implementation

uses miscx;

Var
 isprompt,
    abort,next,isglobal,ispoints:boolean;  { Cancellation requested, Skip to the next entry, Process all areas, Adjust file credits }
    c:char;  { C character }


{ Credit the uploader for the file. }
procedure creditfile(var u:userrec; un:integer; var f:ulfrec; credit:boolean);
var rfpts:real;  { File credit before rounding }
    gotpts:longint;  { Points awarded }
begin
  if (not systat.fileptratio) then
    gotpts:=0
  else begin
    rfpts:=(f.blocks/8)/systat.fileptcompbasesize;
    gotpts:=round(rfpts*fpcomp[thisuser.sl]);
    if (gotpts<1) then gotpts:=1;
  end;
  if (credit) then
    prfmsg('FBGIVUC','')
  else
    prfmsg('FBTAKUC','');
  prfmsg('FBONEFL',cstrl(f.blocks div 8));
  if (credit) then begin
    inc(u.uploads);
    inc(u.uk,f.blocks div 8);
  end else begin
    dec(u.uploads);
    dec(u.uk,f.blocks div 8);
  end;
  if (systat.fileptratio) then begin
    prfmsg('FBFILPTZ',cstrl(gotpts));
    if (credit) then
      inc(u.filepoints,gotpts)
    else
      dec(u.filepoints,gotpts);
  end;
  prfmsg('FPFILEND','');
  saveurec(u,un);
  if (un=usernum) then showudstats;
end;

  { Review uploaded files for validation. }
  procedure valfiles(b:integer; var abort,next:boolean);
  var u:userrec;  { Caller account }
      f:ulfrec;  { File directory entry }
      s:astr;
      lng:longint;  { Data length }
      oldboard,pl,rn:integer;  { Previous selection to restore, File record position or block count, Record number }
      shownalready:boolean;  { Entry already displayed }
  begin
    oldboard:=fileboard;
    if (fileboard<>b) then changefileboard(b);
    if (fileboard=b) then begin
      recno('*.*',pl,rn);
      shownalready:=FALSE; abort:=FALSE; next:=FALSE;
      while (rn<>0) and (not abort) and (not hangup) do begin
        {$I-} reset(ulff); {$I+}
        seek(ulff,rn); read(ulff,f);
        if (filerec(ulff).mode<>fmclosed) then close(ulff);

        if (notval in f.filestat) and
           (not (resumelater in f.filestat)) then begin
          if (not shownalready) then begin
            varstr:=memuboard.name+'~'+cstr(fileboard);
            prfmsg('FBVALHDR',varstr);
            shownalready:=TRUE;
          end;

          lng:=f.blocks; lng:=lng*128;
          prfmsg('FBVALTOP','');
          prfmsg('FBVALA',f.filename);
          prfmsg('FBVALB',f.description);
          varstr:=cstrl(lng)+'~'+cstr(f.filepoints);
          prfmsg('FBVALC',varstr);
          varstr:=caps(f.stowner)+'~'+cstr(f.owner);
          prfmsg('FBVALD',varstr);
          prfmsg('FBVALBOT','');
          loadurec(u,f.owner);
          if (isprompt) then begin
            if (ispoints) then begin
              prfmsg('FBPTSFFL','');
              input(s,5);
              if (s='Q') then abort:=TRUE;
              if ((s<>'') and (s<>'Q')) then begin
                f.filepoints:=value(s);
                f.filestat:=f.filestat-[notval];
                {$I-} reset(ulff); {$I+}
                seek(ulff,rn); write(ulff,f);
                if (filerec(ulff).mode<>fmclosed) then close(ulff);
                if (not aacs1(u,f.owner,systat.ulvalreq)) then
                  creditfile(u,f.owner,f,TRUE);
                varstr:=caps(f.stowner)+'~'+cstr(f.owner);
                prfmsg('FBPTSFUS',varstr);
                input(s,5);
                if (s<>'') then
                  if (f.owner=usernum) then
                    inc(thisuser.filepoints,value(s))
                  else begin
                    inc(u.filepoints,value(s));
                    saveurec(u,f.owner);
                  end;
              end;
              prfmsg('FBPTSAFT','');
            end else begin
              repeat  (* UGHHH FIX THIS *)
                ynq('^5^1Validate ^9[^2Y^9/^2N^9, ^2V^9/^2View^9, ^2Q^9/^2Quit^9]: ^1');
                onek(c,'QNVY');
                case c of
                  'Q':abort:=TRUE;
                  'V':begin
                        ZipView(0,f.filename)
                      end;
                  'Y':begin
                        f.filestat:=f.filestat-[notval];
                        {$I-} reset(ulff); {$I+}
                        seek(ulff,rn); write(ulff,f);
                        if (filerec(ulff).mode<>fmclosed) then close(ulff);
                        if (not aacs1(u,f.owner,systat.ulvalreq)) then
                          creditfile(u,f.owner,f,TRUE);
                      end;
                end;
              until ((c<>'V') or (hangup));
              nl;
            end;
          end else begin
            f.filestat:=f.filestat-[notval];
            {$I-} reset(ulff); {$I+}
            seek(ulff,rn); write(ulff,f);
            if (filerec(ulff).mode<>fmclosed) then close(ulff);
            if (not aacs1(u,f.owner,systat.ulvalreq)) then
              creditfile(u,f.owner,f,TRUE);
          end;
        end;

        nrecno('*.*',pl,rn);
        wkey(abort,next);
      end;
      if (filerec(ulff).mode<>fmclosed) then close(ulff);
    end;
    fileboard:=oldboard;
  end;


{ Review uploaded files for validation. }
procedure validatefiles;
var i:integer;

begin
  prfmsg('FBVALPMT','');
  onek(c,'QNPY');
  if (c='Q') then exit;

  ispoints:=(c='P');
  isprompt:=(c<>'N');
  isglobal:=pynq(getmsg('FBSADQ',''));
  prfmsg('FBAFSRC','');

  abort:=FALSE; next:=FALSE;
  if (isglobal) then begin
    i:=0;
    while (i<=maxfboard) and (not abort) and (not hangup) do begin
      if (fbaseac(fconfpk^[i])) then valfiles(fconfpk^[i],abort,next);
      inc(i);
      wkey(abort,next);
      if (next) then abort:=FALSE;
    end;
  end else
    valfiles(fileboard,abort,next);
end;

end.
