{ DOS commands and bulk uploads. }
{$A+,B+,E+,F+,I+,L+,N-,O+,R-,S+,V-}
unit file5;

interface

uses
  crt, dos, overlay,
  common,
  sysop4,
  file0, file1, file2, file8, file9, file11, NewFile1,
  execbat;

procedure minidos;
procedure uploadall;

implementation

uses archive;

var
  xword:array[1..9] of astr;  { Parsed command arguments }

{ Split the command into arguments. }
procedure parse(s:astr);
var i,j,k:integer;
begin
  for i:=1 to 9 do xword[i]:='';
  i:=1; j:=1; k:=1;
  if (length(s)=1) then xword[1]:=s;
  while (i<length(s)) do begin
    inc(i);
    if ((s[i]=' ') or (length(s)=i)) then begin
      if (length(s)=i) then inc(i);
      xword[k]:=copy(s,j,(i-j));
      j:=i+1;
      inc(k);
    end;
  end;
end;

{ Process a DOS command. }
procedure minidos;
var curdir,s,s1:astr;  { Current directory }
    abort,next,done,restr,nocmd,nospace:boolean;  { Loop control, cancellation and selection state }

  { Show the version information. }
  procedure versioninfo;
  Var
   i:integer;
   inf:string[20];
  begin
    For i:=1 to 17 do
     Case i of
       1:inf[i]:='S';
       2:inf[i]:='i';
       3:inf[i]:='l';
       4:inf[i]:='l';
       5:inf[i]:='y';
       6:inf[i]:='-';
       7:inf[i]:='D';
       8:inf[i]:='O';
       9:inf[i]:='S';
      10:inf[i]:=' ';
      11:inf[i]:='V';
      12:inf[i]:='e';
      13:inf[i]:='r';
      14:inf[i]:='s';
      15:inf[i]:='i';
      16:inf[i]:='o';
      17:inf[i]:='n';
     End;
    inf[0]:=Chr(i);
    nl;
    print(SoftwareName+' '+inf+' '+ver+verstatus+'   '+DateInfo);
    nl;
  end;

  { Process a DOS command. }
  procedure docmd(cmd:astr);
  var fi:file of byte;  { File of byte records }
      f:file;  { Working binary file }
      ps,ns,es,op,np:astr;  { Original path }
      s1,s2,s3:astr;
      numfiles,tsiz:longint;  { File count, Transfer size }
      retlevel,i,j:integer;  { DOS exit code }
      b,ok,wasrestr:boolean;  { Operation succeeded, Original access restrictions }

    { Check command restrictions. }
    function restr1:boolean;
    begin
      restr1:=restr;
      if (restr) then wasrestr:=TRUE;
    end;

  begin
    wasrestr:=FALSE;
    abort:=FALSE; next:=FALSE; nocmd:=FALSE;
    for i:=1 to 9 do xword[i]:=allcaps(xword[i]);
    s:=xword[1];
    if ((pos('\',xword[2])<>0) or (pos('..',xword[2])<>0)) and
       (restr) then exit;

    if (s='DIR/W') then s:='DIR *.* /W';
    if (s='?') or (s='HELP') then printf('SILLYDOS')
    else
    if (s='EDIT') or (s='EDLIN') then begin
      if ((exist(xword[2])) and (xword[2]<>'')) then tedit(xword[2])
      else
        if (xword[2]='') then tedit1 else tedit(xword[2]);
    end
    else
{iM Test -- Begins Here} {Note, this commenting is cool. Good job}
    if (s='IFL') or (s='VIEW') then begin
      if ((exist(xword[2])) and (xword[2]<>'')) then ZipView(0, xword[2])
      else ZipView(0,'');
    end
    else
{iM Test -- Ends Here}
    if (s='EXIT') or (s='QUIT') then done:=TRUE
    else
    if ((s='DEL') or (s='DELETE')) and (not restr1) then begin
      if ((not exist(xword[2])) and (not iswildcard(xword[2]))) or
         (xword[2]='') then
        prfmsg('FBNOFILE','')
      else begin
        xword[2]:=fexpand(xword[2]);
        ffile(xword[2]);
        repeat
          if not ((dirinfo.attr and VolumeID=VolumeID) or
                  (dirinfo.attr and Directory=Directory)) then begin
            assign(f,dirinfo.name);
            {$I-} erase(f); {$I+}
            if (ioresult<>0) then
              prfmsg('FBDIRND',dirinfo.name);
          end;
          nfile;
        until (not found) or (hangup);
      end;
    end
    else
    if (s='TYPE') then begin
      printf(fexpand(xword[2]));
      if (nofile) then prfmsg('FBNOFILE','');
    end
    else
    if ((s='REN') or (s='RENAME')) then begin
      if ((not exist(xword[2])) and (xword[2]<>'')) then
        prfmsg('FBNOFILE','')
      else begin
        xword[2]:=fexpand(xword[2]);
        assign(f,xword[2]);
        {$I-} rename(f,xword[3]); {$I+}
        if (ioresult<>0) then prfmsg('FBNOFILE','');
      end
    end
    else
    if (s='DIR') then begin
      b:=TRUE;
      for i:=2 to 9 do if (xword[i]='/W') then begin
        b:=FALSE;
        xword[i]:='';
      end;
      if (xword[2]='') then xword[2]:='*.*';
      s1:=curdir;
      xword[2]:=fexpand(xword[2]);
      fsplit(xword[2],ps,ns,es);
      s1:=ps; s2:=ns+es;
      if (s2='') then s2:='*.*';
      if (not iswildcard(xword[2])) then begin
        ffile(xword[2]);
        if ((found) and (dirinfo.attr=directory)) or
           ((length(s1)=3) and (s1[3]='\')) then begin   {* root directory *}
          s1:=bslash(TRUE,xword[2]);
          s2:='*.*';
        end;
      end;
      nl; dir(s1,s2,b); nl;
    end
    else
    if ((s='CD') or (s='CHDIR')) and (xword[2]<>'') and (not restr1) then begin
      xword[2]:=fexpand(xword[2]);
      {$I-} chdir(xword[2]); {$I+}
      if (ioresult<>0) then prfmsg('FBNOPATH','');
    end
    else
    if ((s='MD') or (s='MKDIR')) and (xword[2]<>'') and (not restr1) then begin
      {$I-} mkdir(xword[2]); {$I+}
      if (ioresult<>0) then prfmsg('FBUTCD','');
    end
    else
    if ((s='RD') or (s='RMDIR')) and (xword[2]<>'') and (not restr1) then begin
      {$I-} rmdir(xword[2]); {$I+}
      if (ioresult<>0) then prfmsg('FBUTRD','');
    end
    else
    if (s='COPY') and (not restr1) then begin
      if (xword[2]<>'') then begin
        if (iswildcard(xword[3])) then
          prfmsg('FBNOWILD','')
        else begin
          if (xword[3]='') then xword[3]:=curdir;
          xword[2]:=bslash(FALSE,fexpand(xword[2]));
          xword[3]:=fexpand(xword[3]);
          ffile(xword[3]);
          b:=((found) and (dirinfo.attr and directory=directory));
          if ((not b) and (copy(xword[3],2,2)=':\') and
              (length(xword[3])=3)) then b:=TRUE;

          fsplit(xword[2],op,ns,es);
          op:=bslash(TRUE,op);

          if (b) then
            np:=bslash(TRUE,xword[3])
          else begin
            fsplit(xword[3],np,ns,es);
            np:=bslash(TRUE,np);
          end;

          j:=0;
          abort:=FALSE; next:=FALSE;
          ffile(xword[2]);
          while (found) and (not abort) and (not hangup) do begin
            if (not ((dirinfo.attr=directory) or (dirinfo.attr=volumeid))) then
            begin
              s1:=op+dirinfo.name;
              if (b) then s2:=np+dirinfo.name else s2:=np+ns+es;
              prfmsg('FBCOPYF',s1+'~'+s2);
              copyfile(ok,nospace,TRUE,s1,s2);
              if (ok) then begin
                inc(j);
                prfmsg('FBCOPYOK','');
              end else
                if (nospace) then prfmsg('FBCOPYIS','')
                else prfmsg('FBCOPYFA','');
            end;
            if (not empty) then wkey(abort,next);
            nfile;
          end;
          if (j<>0) then prfmsg('FBCOPIED',cstr(j));
        end;
      end;
    end
    else
    if (s='MOVE') and (not restr1) then begin
      if (xword[2]<>'') then begin
        if (iswildcard(xword[3])) then
          prfmsg('FBNOWILD','')
        else begin
          if (xword[3]='') then xword[3]:=curdir;
          xword[2]:=bslash(FALSE,fexpand(xword[2]));
          xword[3]:=fexpand(xword[3]);
          ffile(xword[3]);
          b:=((found) and (dirinfo.attr and directory=directory));
          if ((not b) and (copy(xword[3],2,2)=':\') and
              (length(xword[3])=3)) then b:=TRUE;

          fsplit(xword[2],op,ns,es);
          op:=bslash(TRUE,op);

          if (b) then
            np:=bslash(TRUE,xword[3])
          else begin
            fsplit(xword[3],np,ns,es);
            np:=bslash(TRUE,np);
          end;

          j:=0;
          abort:=FALSE; next:=FALSE;
          ffile(xword[2]);
          while (found) and (not abort) and (not hangup) do begin
            if (not ((dirinfo.attr=directory) or (dirinfo.attr=volumeid))) then
            begin
              s1:=op+dirinfo.name;
              if (b) then s2:=np+dirinfo.name else s2:=np+ns+es;
              prfmsg('FBMOVEF',s1+'~'+s2);
              movefile(ok,nospace,TRUE,s1,s2);
              if (ok) then begin
                inc(j);
                prfmsg('FBMOVEOK','');
              end else
                if (nospace) then prfmsg('FBMOVEIS','')
                else prfmsg('FBMOVEFA','');
            end;
            if (not empty) then wkey(abort,next);
            nfile;
          end;
          if (j<>0) then prfmsg('FBMOVED',cstr(j));
        end;
      end;
    end
    else
    if (s='CLS') then cls
    else
    if (length(s)=2) and (s[1]>='A') and (s[1]<='Z') and
       (s[2]=':') and (not restr1) then begin
      {$I-} getdir(ord(s[1])-64,s1); {$I+}
      if (ioresult<>0) then prfmsg('FBINVDRV','')
      else begin
        {$I-} chdir(s1); {$I+}
        if (ioresult<>0) then begin
          prfmsg('FBINVDRV','');
          chdir(curdir);
        end;
      end;
    end
    else
    if (s='SEND') and (xword[2]<>'') then begin
      if exist(xword[2]) then unlisted_download(fexpand(xword[2]))
        else prfmsg('FBNOFILE','');
    end
    else
    if (s='VER') then versioninfo
    else
    if (s='FORMAT') then prfmsg('FBFORMAT','')
    else
    if (s='DIRSIZE') then begin
      prfmsg('FBDIRSIZ','');
      if (xword[2]='') then prfmsg('FBDSNPM','')
      else begin
        numfiles:=0; tsiz:=0;
        ffile(xword[2]);
        while (found) do begin
          inc(tsiz,dirinfo.size);
          inc(numfiles);
          nfile;
        end;
        if (numfiles=0) then prfmsg('FBNOFILF','')
          else begin
            varstr:=allcaps(xword[2])+'~'+cstrl(numfiles)+'~'+cstrl(tsiz);
            prfmsg('FBDSIZO',varstr);
          end;
      end;
      prfmsg('FBDIRSIT','');
    end
    else
    if (s='DISKFREE') then begin
      if (xword[2]='') then j:=exdrv(curdir) else j:=exdrv(xword[2]);
      varstr:=cstrl(freek(j)*1024)+'~'+chr(j+64);
      prfmsg('FBDSKFRE',varstr);
    end
    else
    if (s='EXT') and (not restr1) then begin
      s1:=cmd;
      j:=pos('EXT',allcaps(s1))+3; s1:=copy(s1,j,length(s1)-(j-1));
      while (copy(s1,1,1)=' ') do s1:=copy(s1,2,length(s1)-1);
      if ((incom) or (outcom)) then
        s1:=s1+' >'+modemr.RemoteRedir+' <'+modemr.RemoteRedir;
      if (length(s1)>127) then prfmsg('FBEXTCTL','')
      else
        shelldos(s1,retlevel);
    end
    else
    if ((s='CONVERT') or (s='CVT')) and (not restr1) then begin
      if (xword[2]='') then
        prfmsg('FBCVTHLP',s+'~'+s)
      else begin
        if (not exist(xword[2])) or (xword[2]='') then prfmsg('FBNOFILE','')
        else begin
          i:=arctype(xword[2]);
          if (i=0) then invarc
          else begin
            s3:=xword[3]; s3:=copy(s3,length(s3)-2,3);
            j:=arctype('FILENAME.'+s3);
            fsplit(xword[2],ps,ns,es);
            if (length(xword[3])<=3) and (j<>0) then
              s3:=ps+ns+'.'+systat.filearcinfo[j].ext
            else
              s3:=xword[3];
            if (j=0) then invarc
            else begin
              ok:=TRUE;
              conva(ok,i,j,WorkPath+'1\',sqoutsp(fexpand(xword[2])),
                    sqoutsp(fexpand(s3)));
              if (ok) then begin
                assign(fi,sqoutsp(fexpand(xword[2])));
                {$I-} erase(fi); {$I+}
                if (ioresult<>0) then
                  prfmsg('FBCVTUDO',sqoutsp(fexpand(xword[2])));
              end else
                prfmsg('FBCVTNOK','');
            end;
          end;
        end;
      end;
    end else
    if ((s='UNARC') or (s='UNZIP') or (s='REVUNZIP') or
       (s='PKXARC') or (s='PKUNPAK') or (s='PKUNZIP')) and (not restr1) then begin
      if (xword[2]='') then prfmsg('FBUNZHLP',s+'~'+s)
      else begin
        i:=arctype(xword[2]);
        if (not exist(xword[2])) then prfmsg('FBNOFILE','') else
          if (i=0) then invarc
          else begin
            s3:='';
            if (xword[3]='') then s3:=' *.*'
            else
              for j:=3 to 9 do
                if (xword[j]<>'') then s3:=s3+' '+fexpand(xword[j]);
            s3:=copy(s3,2,length(s3)-1);
            shel1;
            pexecbatch(TRUE,'tgtemp1.bat','',bslash(TRUE,curdir),
                       arcmci(Systat.ArchivePath+systat.filearcinfo[i].unarcline,fexpand(xword[2]),s3),
                       retlevel);
            shel2;
          end;
      end;
    end
    else
    if ((s='ARC') or (s='ZIP') or (s='REVZIP') or
       (s='PKARC') or (s='PKPAK') or (s='PKZIP')) and (not restr1) then begin
      if (xword[2]='') then
        prfmsg('FBZIPHLP',s+'~'+s)
      else begin
        i:=arctype(xword[2]);
        if (i=0) then invarc
        else begin
          s3:='';
          if (xword[3]='') then s3:=' *.*'
          else
            for j:=3 to 9 do
              if (xword[j]<>'') then s3:=s3+' '+fexpand(xword[j]);
          s3:=copy(s3,2,length(s3)-1);
          shel1;
          pexecbatch(TRUE,'tgtemp1.bat','',bslash(TRUE,curdir),
                     arcmci(Systat.ArchivePath+systat.filearcinfo[i].arcline,fexpand(xword[2]),s3),
                     retlevel);
          shel2;
        end;
      end;
    end else begin
      nocmd:=TRUE;
      if (s<>'') then
        if (not wasrestr) then prfmsg('FBBADCMD','')
        else prfmsg('FBRESCMD','');
    end;
  end;

begin
  chdir(bslash(FALSE,systat.TextPath));
  restr:=(not cso);
  done:=FALSE;
  prfmsg('FBDOSEXT','');
  versioninfo;
  if (restr) then
    prfmsg('FBDOSRST',systat.TextPath);
  repeat
    getdir(0,curdir);
    prfmsg('FBDOSPMT',curdir); inputl(s1,128); parse(s1);
    docmd(s1);
    if (not nocmd) then sysoplog('> '+s1);
  until (done) or (hangup);
  chdir(start_dir);
end;

{ Import all eligible files. }
procedure uploadall;
var bn,savflistopt:integer;  { Board number, Saved flistopt }
    abort,next,sall:boolean;  { Cancellation requested, Skip to the next entry, Include every file }

  { Select files for upload. }
  procedure uploadfiles(b:integer; var abort,next:boolean);
  var fi:file of byte;  { File of byte records }
      f:ulfrec;  { File directory entry }
      v:verbrec;  { Extended file description }
      fn:astr;  { File name }
      convtime:real;  { Time spent converting archives }
      oldboard,tmp,pl,rn,gotpts,dump,i:integer;  { Previous selection to restore, File record position or block count, Record number, Points awarded }
      c:char;
      wenttosys,ok,convt,firstone:boolean;  { Argument to dodescrs, Operation succeeded, Conversion requested, First entry in the group }
  begin
    oldboard:=fileboard;
    firstone:=TRUE;
    if (fileboard<>b) then changefileboard(b);
    if (fileboard=b) then begin
      loaduboard(fileboard);
      varstr:=memuboard.name+'~'+memuboard.dlpath;
      prfmsg('FBULALLA',varstr);

      ffile(memuboard.dlpath+'*.*');
      while (found) do begin
        if not ((dirinfo.attr and VolumeID=VolumeID) or
                (dirinfo.attr and Directory=Directory)) then begin
          fn:=align(dirinfo.name);
          recno(fn,pl,rn); { loads memuboard again .. }
          if (rn=0) then begin
            assign(fi,memuboard.dlpath+fn);
            {$I-} reset(fi); {$I+}
            if (ioresult=0) then begin
              f.blocks:=trunc((filesize(fi)+127.0)/128.0);
              close(fi);
              command_checkstr:='';

              f.filename:=align(fn);
              ok:=true;
              dodescrs(f,v,tmp,wenttosys,TRUE,ok);
              FILE_ID_DIZ(FN,False,V,F);

              if ok then begin
                if (copy(command_checkstr,1,1)='.') then begin
                  if (length(command_checkstr)=1) then begin
                    abort:=TRUE;
                    exit;
                  end;
                  c:=upcase(command_checkstr[2]);
                  case c of
                    'D':begin
                          {$I-} erase(fi); {$I+} i:=ioresult;
                          ok:=FALSE;
                        end;
                    'N':begin
                          next:=TRUE;
                          exit;
                        end;
                    'S':ok:=FALSE;
                  end;
                end;

                if (ok) then begin
                  doffstuff(f,fn,gotpts);
                  if (ok) then begin
                    newff(f,v);
                    sysoplog(#3#3+'Upload "'+sqoutsp(fn)+'" on '+memuboard.name);
                  end;
                end;
              end;
            end;
          end;
        end;
        nfile;
      end;
    end;
    fileboard:=oldboard;
  end;

begin
  prfmsg('FBUALLM','');
  abort:=FALSE; next:=FALSE;
  sall:=pynq(getmsg('FBSADQ',''));
  prfmsg('FBUALLZ','');
  if (sall) then begin
    bn:=0;
    while (not abort) and (bn<=maxfboard) and (not hangup) do begin
      if (fbaseac(fconfpk^[bn])) then uploadfiles(fconfpk^[bn],abort,next);
      inc(bn);
      wkey(abort,next);
      if (next) then abort:=FALSE;
    end;
  end else
    uploadfiles(fileboard,abort,next);
end;

end.
