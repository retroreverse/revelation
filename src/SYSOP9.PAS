{ÖÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ·
 º ú                        Revelation BBS Systems                          ú º
 º                          ÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍ                            º
 º                                                                            º
 º FileName   : SYSOP9.PAS                                                    º
 º Description: File Base Editor                                              º
 º Version    : v0.1500                                                       º
 º                                                                            º
 º ú                                                                        ú º
 ÓÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ½}
{$A+,B+,E+,F+,I+,L+,N-,O+,R-,S+,V-}
unit sysop9;

interface

procedure dlboardedit;

implementation

uses
  crt, dos, overlay,
  common,
  file0, file2,
  sysop1;

const sepr9=#3#5+#3#9+':'+#3#5;
var zc:integer;  { File area index during reordering }

{ Edit file areas. }
procedure dlboardedit;
const ltype:integer=1;
var i1,ii,iii,iv,culb,i2,xx:integer;  { Current file area }
    c:char;
    s0:astr;
    f:file;  { Working binary file }
    abort,next,done,dude:boolean;  { Cancellation requested, Skip to the next entry, Loop exit flag }
    filetempname:string;  { Temporary filename }

  { Find an unused index number. }
  function newindexno:longint;
  var ubrd:ulrec;  { File area settings }
      i,j:integer;
  begin
    reset(ulf);
    j:=-1;
    for i:=0 to filesize(ulf)-1 do begin
      read(ulf,ubrd);
      if (ubrd.permindx>j) then j:=ubrd.permindx;
    end;
    inc(j);
    newindexno:=j;
  end;

  { Delete an area definition. }
  procedure dlbed(x:integer);
  var i,j:integer;
  begin
    if ((x>=0) and (x<=maxulb)) then begin
      i:=x; {-1;}
      if (i>=0) and (i<=filesize(ulf)-2) then
        for j:=i to filesize(ulf)-2 do begin
          seek(ulf,j+1); read(ulf,memuboard);
          seek(ulf,j); write(ulf,memuboard);
        end;
      seek(ulf,filesize(ulf)-1); truncate(ulf);
      dec(maxulb);
      dec(maxfboard);
    end;
  end;

  { Insert an area definition. }
  procedure dlbei(x:integer);
  var s:string;
      i,j,k:integer;
  begin
    i:=x; {-1;}
    if ((i>=0) and (i<=filesize(ulf)) and (maxulb<maxuboards)) then begin
      for j:=filesize(ulf)-1 downto i do begin
        seek(ulf,j); read(ulf,memuboard);
        write(ulf,memuboard); { ...to next record }
      end;
      with memuboard do begin
        getdir(0,s);
        name:='<< Not Used >>';
        filename:='NEWDIR';
        dlpath:=s[1]+':ARCHIVES\';
        ulpath:=dlpath;
        maxfiles:=2000;
        basetype:=0;
        password:='';
        arctype:=1; cmttype:=1;
        fbdepth:=0;
        fbstat:=[];
        acs:='';
        ulacs:='';
        nameacs:='';
        permindx:=newindexno;
        confnum:=1;
        for k:=1 to 6 do res[k]:=0;
      end;
      seek(ulf,i); write(ulf,memuboard);
      inc(maxulb);
      inc(maxfboard);
    end;
  end;

  { Move an area in the list. }
  procedure dlbep(x,y:integer);
  var tempuboard:ulrec;  { File area settings }
      i,j,k:integer;
  begin
    k:=y; if (y>x) then dec(y);
{    dec(x); dec(y);}
    seek(ulf,x); read(ulf,tempuboard);
    i:=x; if (x>y) then j:=-1 else j:=1;
    while (i<>y) do begin
      if (i+j<filesize(ulf)) then begin
        seek(ulf,i+j); read(ulf,memuboard);
        seek(ulf,i); write(ulf,memuboard);
      end;
      inc(i,j);
    end;
    seek(ulf,y); write(ulf,tempuboard);
{    inc(x); inc(y);} {y:=k;}
  end;

  { Check for a shared upload path. }
  function samulpath(dl,ul:astr):astr;
  begin
    if (dl<>ul) then samulpath:=ul else samulpath:='Same';
  end;

  { Format the selected flag state. }
  function flagstate(fb:ulrec):astr;
  var s:astr;
  begin
    s:='';
    with fb do begin
      if (fbisdir in fbstat) then s:=s+'D' else s:=s+'-';
      if (fbusegifspecs in fbstat) then s:=s+'G' else s:=s+'-';
      if (fbdirdlpath in fbstat) then s:=s+'I' else s:=s+'-';
      if (fbnoratio in fbstat) then s:=s+'N' else s:=s+'-';
      if (fbunhidden in fbstat) then s:=s+'U' else s:=s+'-';
    end;
    flagstate:=s;
  end;

  { Read file area details. }
  procedure getdirspec(var s:string);
  begin
    with memuboard do
      if (fbdirdlpath in fbstat) then
        s:=fexpand(dlpath+filename+'.DIR')
      else
        s:=fexpand(systat.SystemPath+filename+'.DIR');
  end;

  { Modify the selected area. }
  procedure dlbem;
  var f:file;  { Working binary file }
      dirinfo:searchrec;  { DOS directory search result }
      xloaded,i,ii:integer;  { Loaded entry number }
      c:char;
      s,s1,s2:astr;
      b:byte;
      xx:integer;
      changed,nospace,ok:boolean;  { Unsaved edits, Insufficient space, Operation succeeded }
  begin
    xloaded:=-1;
    prt('^5^1Begin Editing At Which ^9[^20^9-^2'+cstr(maxulb)+'^9]: ^1'); inu(ii);
    c:=' ';
    if (ii>=0) and (ii<=maxulb) and (not badini) then begin
      while (c<>'Q') and (not hangup) do begin
        if (xloaded<>ii) then begin
          seek(ulf,ii); read(ulf,memuboard);
          xloaded:=ii; changed:=FALSE;
        end;
        with memuboard do
          repeat
            if (c<>'?') then begin
              cls;
              writetop('File Base #'+cstr(ii)+' Of '+cstr(maxulb));
              writebox('');
              writebox('^9[^21^9]^1 Name        : ^5'+#3#5+name);
              writebox('^9[^22^9]^1 FileName    : ^5'+filename);
              writebox('^9[^23^9]^1 DL/UL Path  : ^5'+dlpath+' / '+samulpath(dlpath,ulpath));
              writebox('^9[^24^9]^1 ACS Req.    : ^5"'+acs+'"');
              writebox('^9[^25^9]^1 UL/Name ACS : ^5"'+ulacs+'" ^9/^5 "'+nameacs+'"');
              writebox('^9[^26^9]^1 Max Files   : ^5'+cstr(maxfiles));
              writebox('^9[^27^9]^1 Password    : ^5"'+password+'"');
              if arctype=0 then s:='None' else s:=systat.filearcinfo[arctype].ext;
              s:=s+'/'; if cmttype=0 then s:=s+'None' else s:=s+cstr(cmttype);
              writebox('^9[^28^9]^1 Arc/Cmt Type: ^5'+s);
              writebox('^9[^29^9]^1 Dir Depth   : ^5'+cstr(fbdepth));
{              writebox('^9[^20^9]^1 Conference #: ^5'+cstr(confnum)); }
              case basetype of
                0:writebox('[^2A^9]^1 Base Type   :^5 Both Upload And Download');
                1:writebox('[^2A^9]^1 Base Type   :^5 Upload Only');
                2:writebox('[^2A^9]^1 Base Type   :^5 Download Only');
                3:writebox('[^2A^9]^1 Base Type   :^5 Private Only');
              end;
              if avfiles then writebox('[^2B^9]^1 Val. Type   :^5 Forced Auto-Validate')
                else writebox('[^2B^9]^1 Val. Type   :^5 Normal');
              if not avfiles then
                writebox('[^2C^9]^1 Val. Points :^5 InActive')
              else if avpoints=0 then
                writebox('[^2C^9]^1 Val. Points :^5 Free')
              else
                writebox('[^2C^9]^1 Val. Points :^5 '+cstr(avpoints));
              If res[3]=1 then s:='Yes' else s:='No ';
              writebox('^9[^2T^9]^1 Allow Typing: ^5'+s);
              If res[2]=1 then s:='Yes' else s:='No ';
              writebox('^9[^2!^9]^1 Net Drive   : ^5'+s);
              writebox('    ^1Flags       : ^5'+flagstate(memuboard));
              writebox('    ^1P-Index     : ^5'+cstrl(permindx));
              writebox('^9[^2Q^9]^1 Quit');
            end;
            writebottom;
            nl;
            prt('^5^1Edit Menu ^9[^2?^9/^2Help^9]: ^1'); onek(c,'Q123456789ABCDGINU[]FJL?T!'^M);
            nl;
            case c of
              '?':begin
                    nl;
                    sprint('        ^5^9ÕÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍ¸');
                    sprint('        ^5^9³ ^2BaseEdit Commands ^9³Û');
                    sprint('        ^5^9ÔÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍ¾Û');
                    sprint('        ^5^9  ßßßßßßßßßßßßßßßßßßßß^5'); nl;
                    sprint('^9[^20-C^9]^1 Modify Item       ^9[^2CR^9]^1 ReDisplay Screen');
                    sprint('^9[^2[^9]^1 Back One Entry      ^9[^2]^9]^1 Forward One Entry');
                    sprint('^9[^2F^9]^1 First Entry In List ^9[^2L^9]^1 Last Entry In List');
                    sprint('^9[^2J^9]^1 Jump To Entry       ^9[^2Q^9]^1 Quit And Save');
                    nl;
                    sprint('        ^5^9ÕÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍ¸');
                    sprint('        ^5^9³ ^2Toggling Options ^9³Û');
                    sprint('        ^5^9ÔÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍ¾Û');
                    sprint('        ^5^9  ßßßßßßßßßßßßßßßßßßß^5'); nl;
                    sprint('^9[^2N^9]^1 No Ratio            ^9[^2U^9]^1 Unhidden');
                    sprint('^9[^2D^9]^1 Dir. Header         ^9[^2I^9]^1 *.DIR File In DLPath');
                    sprint('^9[^2G^9]^1 GIFSpecs');
                  end;
              '1':begin
                    prt('^5^1New Name: '); cl(5);
										inputwn1(name,40,'CE',changed);
                  end;
              '2':begin
                    getdirspec(s1);
                    prt('^5^1New FileName: '); mpl(8); input(s,8); s:=sqoutsp(s);
                    if (pos('.',s)>0) then
                      filename:=copy(s,1,pos('.',s)-1);
                    if (s<>'') then begin
                      if (s<>filename) then changed:=TRUE;
                      filename:=s;
                      getdirspec(s2);
                      if ((exist(s1)) and (not exist(s2))) then begin
                        nl;
                        sprint('^7Old DIR filename: ^2"'+s1+'"');
                        sprint('^7New DIR filename: ^2"'+s2+'"');
                        nl;
                        if pynq('Rename Old Filename To New Filename') then begin
                          assign(f,s1);
                          {$I-} rename(f,s2); {$I+}
                          if (ioresult<>0) then begin
                            sprint('^7Errors Renaming Directory FileName.');
                            pausescr;
                          end;
                          assign(f,copy(s1,1,pos('.',s1)-1)+'.SCN');
                          {$I-} rename(f,copy(s2,1,pos('.',s2)-1)+'.SCN'); {$I+}
                          if (IOResult<>0) then begin
                            sprint('^7Errors Renaming ZScan Filename.');
                            pausescr;
                          end;
                        end;
                      end;
                    end;
                  end;
              '3':begin
                    prt('^5^1Enter New Download Path: ');
										{prt(':');} mpl(40); inputmain(s,40,'UE'); s:=sqoutsp(s);
                    if (s<>'') then begin
                      while (copy(s,length(s)-1,2)='\\') do s:=copy(s,1,length(s)-1);
                      if (copy(s,length(s),1)<>'\') then s:=s+'\';
                      if (s<>dlpath) then changed:=TRUE;
                      dlpath:=s;
                      if (not existdir(s)) then begin
                        nl;
                        sprint('^2"'+s+'" ^7Does Not Exist.');
                        if (pynq('Create File Directory Now')) then begin
                          {$I-} mkdir(bslash(FALSE,s)); {$I+}
                          if (ioresult<>0) then begin
                            sprint('^7Errors Creating Directory.');
                            pausescr;
                          end;
                        end;
                      end;
                    end;
                    nl;
                    sprint('^5^1Enter New Upload Path ^9[^2D^9/^2Same As DL Path^9]');
										prt('^1: '); mpl(40); inputmain(s,40,'UE'); s:=sqoutsp(s);
                    if ((s='D') or (s='d')) then s:=dlpath;
                    if (s<>'') then begin
                      while (copy(s,length(s)-1,2)='\\') do s:=copy(s,1,length(s)-1);
                      if (copy(s,length(s),1)<>'\') then s:=s+'\';
                      if (s<>ulpath) then changed:=TRUE;
                      ulpath:=s;
                      if (not existdir(s)) then begin
                        nl;
                        sprint('^2"'+s+'" ^7Does Not Exist.');
                        if (pynq('Create File Directory Now')) then begin
                          {$I-} mkdir(bslash(FALSE,s)); {$I+}
                          if (ioresult<>0) then begin
                            sprint('^7Errors Creating Directory.');
                            pausescr;
                          end;
                        end;
                      end;
                    end;
                  end;
              '4':begin
                    prt('^5^1New ACS: '); mpl(20);
                    inputwn(acs,20,changed);
                  end;
              '5':begin
                    prt('^5^1New UL ACS: '); mpl(20);
                    inputwn(ulacs,20,changed);
                    prt('^5^1New See-Names ACS: '); mpl(20);
                    inputwn(nameacs,20,changed);
                  end;
              '6':begin
                    prt('^5^1New Max Files: '); mpl(4); inu(i);
                    if (not badini) then begin
                      if (maxfiles<>i) then changed:=TRUE;
                      if (i>2000) then i:=2000;
                      maxfiles:=i;
                    end;
                  end;
              '7':begin
                    prt('^5^1New PW: ');
                    mpl(10); inputwn1(password,10,'u',changed);
                  end;
              '8':begin
                    if (arctype=0) then s:='None'
                      else s:=systat.filearcinfo[arctype].ext;
                    prt('^5^1New Archive Type ^9[^20^9/^2None^9] [^2'+s+'^9]: ^1');
                    input(s,3);
                    if (s<>'') then begin
                      b:=arctype;
                      if (value(s) in [1..maxarcs]) then b:=value(s)
                      else
                        for i:=1 to maxarcs do
                          if s=systat.filearcinfo[i].ext then b:=i;
                      if (value(s)=0) and (copy(s,1,1)='0') then b:=0;
                      if (arctype<>b) then changed:=TRUE;
                      arctype:=b;
                    end;
                    prt('^5^1New Comment Type ^9[^2'+cstr(cmttype)+'^9]: ^1'); ini(b);
                    if (not badini) and (b in [0..3]) then begin
                      if (cmttype<>b) then changed:=TRUE;
                      cmttype:=b;
                    end;
                  end;
              '9':begin
                    prt('^5^1New File Base Depth: '); mpl(3); ini(b);
                    if (not badini) then begin
                      if (fbdepth<>b) then changed:=TRUE;
                      fbdepth:=b;
                    end;
                  end;
{              '0':begin
                    if systat.confactive then begin
                      prt('^5^1New Conference #: ');
                      inu(XX);
                      confnum:=XX;
                      changed:=TRUE;
                    end else prt('^5^7Conferencing Not Active');
                  end; }
              'A':begin
                    changed:=true; nl;
                    writetop('Base Types');
                    writebox('[^20^9]^1 Upload And Download');
                    writebox('[^21^9]^1 Upload Only');
                    writebox('[^22^9]^1 Download Only');
                    writebox('[^23^9]^1 Private Only');
                    writebottom; nl;
                    prt('^5^1Your Choice ^9[^20^9-^23^9]: ^1');
                    inu(xx);
                    if not (XX in [0,1,2,3]) then xx:=0;
                    basetype:=xx;
                  end;
              'B':avfiles:=not avfiles;
              'C':if avfiles then begin
                    prt('^5^1How Many File Points To Validate File For ^9[^20^9/^2Free^9]: ^1');
                    inu(xx);
                    if not (xx in [0..255]) then xx:=0;
                    avpoints:=xx;
                  end else sprint('^5^7This Function Is Inactive.');
              'D','G','I','N','U':
                  begin
                    changed:=TRUE;
                    case c of
                      'D':if (fbisdir in fbstat) then
                            fbstat:=fbstat-[fbisdir]
                          else fbstat:=fbstat+[fbisdir];
                      'G':if (fbusegifspecs in fbstat) then
                            fbstat:=fbstat-[fbusegifspecs]
                          else fbstat:=fbstat+[fbusegifspecs];
                      'I':begin
                            getdirspec(s1);
                            if (fbdirdlpath in fbstat) then
                              fbstat:=fbstat-[fbdirdlpath]
                            else fbstat:=fbstat+[fbdirdlpath];
                            getdirspec(s2);
                            if ((exist(s1)) and (not exist(s2))) then begin
                              sprint('^7Old DIR FileName: ^2'+s1);
                              sprint('^7New DIR FileName: ^2'+s2);
                              nl;
                              if pynq('Move Old DIR File To New Directory') then begin
                                nl;
                                sprompt(#3#5+'Progress: ');
                                movefile(ok,nospace,TRUE,s1,s2);
                                if (nospace) then
                                if (ok) then nl;
                                if (not ok) then begin
                                  sprompt(#3#7+'Move Failed');
                                  if (not nospace) then nl else
                                    sprompt(' - Insuffient space on drive '+
                                            chr(exdrv(s2)+64)+':');
                                  sprint('!');
                                end;
                              end;
                            end;
                          end;
                      'N':if (fbnoratio in fbstat) then
                            fbstat:=fbstat-[fbnoratio]
                          else fbstat:=fbstat+[fbnoratio];
                      'U':if (fbunhidden in fbstat) then
                            fbstat:=fbstat-[fbunhidden]
                          else fbstat:=fbstat+[fbunhidden];
                    end;
                  end;
              '[':if (ii>0) then dec(ii) else c:=' ';
              ']':if (ii<maxulb) then inc(ii) else c:=' ';
              'F':if (ii<>0) then ii:=0 else c:=' ';
              'J':begin
                    prt('^5^1Jump To Entry: ');
                    input(s,3);
                    if (value(s)>=0) and (value(s)<=maxulb) then ii:=value(s) else c:=' ';
                  end;
              'T':begin
                   changed:=TRUE;
                   If res[3]<>1 then res[3]:=1
                   Else res[3]:=0;
                  end;
              '!':begin
                   changed:=TRUE;
                   If res[2]<>1 then res[2]:=1
                   Else res[2]:=0;
                  end;
              'L':if (ii<>maxulb) then ii:=maxulb else c:=' ';
            end;
          until (pos(c,'Q[]FJL')<>0) or (hangup);
        if (changed) then begin
          seek(ulf,xloaded); write(ulf,memuboard);
          changed:=FALSE;
        end;
      end;
    end;
  end;

  { Edit an individual area setting. }
  procedure dlbepi;
  var i,j:integer;
  begin
    prt('^5^1Move Which File Base ^9[^20^9-^2'+cstr(maxulb)+'^9]: ^1'); inu(i);
    if ((not badini) and (i>=0) and (i<=maxulb)) then begin
      prt('^5^1Move Before Which File Base ^9[^20^9-^2'+cstr(maxulb+1)+']: ^1');
      inu(j);
      if ((not badini) and (j>=0) and (j<=maxulb+1) and
          (j<>i) and (j<>i+1)) then begin
        nl;
        dlbep(i,j);
      end;
    end;
  end;

  { Label active entries. }
  function rnr(b:boolean):astr;
  begin
    if b then rnr:='Active' else rnr:='';
  end;

  { Select the archive type. }
  function atyp(i:integer):astr;
  begin
    if i in [1..6] then atyp:=mln(cstr(i)+'-'+systat.filearcinfo[i].ext,5)
      else atyp:='None ';
  end;

begin
  c:=#0;
  reset(ulf);
  repeat
    if (c<>'?') then begin
      cls; done:=FALSE; abort:=FALSE;
      case ltype of

(*

###:File Base Name           :Flags:ACS       :UL ACS    :Name ACS  :MaxF:Dep
ÄÄÄ:ÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ:ÄÄÄÄÄ:ÄÄÄÄÄÄÄÄÄÄ:ÄÄÄÄÄÄÄÄÄÄ:ÄÄÄÄÄÄÄÄÄÄ:ÄÄÄÄ:ÄÄÄ

###:File Base Name  :FileName:Download Path          :Upload Path
ÄÄÄ:ÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ:ÄÄÄÄÄÄÄÄ:ÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ:ÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ

###:File Base Name                     :Arc/Cmt-Type:P-Index:Password
ÄÄÄ:ÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ:ÄÄÄ:ÄÄÄÄÄÄÄÄ:ÄÄÄÄÄÄÄ:ÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ
*)
        1:begin
            printacr(#3#5+'###'+sepr9+'File Base Name           '+sepr9+
                     'Flags'+sepr9+'ACS       '+sepr9+'UL ACS    '+sepr9+
                     'Name ACS  '+sepr9+'MaxF'+sepr9+'Dep',abort,next);
            printacr(#3#9+'ÄÄÄ:ÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ:ÄÄÄÄÄ:ÄÄÄÄÄÄÄÄÄÄ:ÄÄÄÄÄÄÄÄÄÄ:ÄÄÄÄÄÄÄÄÄÄ:ÄÄÄÄ:ÄÄÄ',abort,next);
          end;
        2:begin
            printacr(#3#5+'###'+sepr9+'File Base Name  '+sepr9+'FileName'+
                     sepr9+'Download Path           '+sepr9+'Upload Path',abort,next);
            printacr(#3#9+'ÄÄÄ:ÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ:ÄÄÄÄÄÄÄÄ:ÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ:ÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ',abort,next);
          end;
        3:begin
            printacr(#3#5+'###'+sepr9+'File Base Name                      '+
                     sepr9+'Arc/Cmt-Type'+sepr9+'P-Index'+sepr9+'Password',abort,next);
            printacr(#3#9+'ÄÄÄ:ÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ:ÄÄÄ:ÄÄÄÄÄÄÄÄ:ÄÄÄÄÄÄÄ:ÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ',abort,next);
          end;
      end;

      ii:=0;
      if maxfboard=0 then dude:=eof(ulf) else dude:=false;
      while (not dude) and (not abort) and (not hangup) do begin
        seek(ulf,ii); read(ulf,memuboard);
        with memuboard do
          case ltype of
            1:printacr(#3#5+mn(ii,3)+' '+#3#1+mln(stripcolor(name),25)+' '+
                       #3#2+flagstate(memuboard)+#3#7+' '+mln(acs,10)+' '+
                       mln(ulacs,10)+' '+mln(nameacs,10)+' '+
                       #3#0+mn(maxfiles,4)+' '+mn(fbdepth,3),abort,next);
            2:printacr(#3#5+mn(ii,3)+' '+#3#1+mln(stripcolor(name),16)+' '+
                       #3#2+mln(filename,8)+' '+#3#7+mln(dlpath,24)+' '+
                       #3#0+mln(ulpath,23),abort,next);
            3:printacr(#3#5+mn(ii,3)+' '+#3#1+mln(stripcolor(name),36)+' '+
                       #3#2+mn(arctype,3)+' '+mn(cmttype,3)+'      '+
                       #3#7+mn(permindx,7)+' '+password,abort,next);
          end;
        inc(ii);
        dude:=eof(ulf);
      end;
      maxfboard:=ii-1; maxulb:=ii-1;
      readuboard:=-1; loaduboard(0);
    end;
    nl;
    prt('^5^1File Base Editor ^9[^2?^9/^2Help^9]: ^1');
    onek(c,'QDIEPT?'^M);
    case c of
      '?':begin
            nl;
            sprint('        ^5^9ÕÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍ¸');
            sprint('        ^5^9³ ^2BaseEdit Commands ^9³Û');
            sprint('        ^5^9ÔÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍ¾Û');
            sprint('        ^5^9  ßßßßßßßßßßßßßßßßßßßß^5'); nl;
            sprint('^9[^2T^9]^1 Toggle Display Mode ^9[^2CR^9]^1 ReDisplay Screen');
            sprint('^9[^2D^9]^1 Delete A Base       ^9[^2I^9]^1 Insert A Base');
            sprint('^9[^2E^9]^1 Edit A Base         ^9[^2P^9]^1 Position A Base');
            sprint('^9[^2Q^9]^1 Quit');
            nl;
          end;
      'Q':done:=TRUE;
      'D':begin
            prt('^5^1File Base To Delete ^9[^20^9-^2'+cstr(maxulb)+'^9]: ^1'); inu(ii);
            prt('^5^1Delete How Many Boards ^9[^21^9-^2'+cstr(maxulb-ii+1)+'^9]: ^1'); inu(iii);
            if not ((iii>0) and (iii <= (maxulb-ii+1))) then iii:=1;
            for iv:=1 to iii do
              if ((ii>=0) and (ii<=maxulb) and (not badini)) then begin
                readuboard:=-1; loaduboard(ii);
                if (fbdirdlpath in memuboard.fbstat) then s0:=memuboard.dlpath
                  else s0:=systat.SystemPath;
                s0:=s0+memuboard.filename+'.DIR';
                nl; sprint('^0File Base: ^5'+memuboard.name);
                if pynq('Delete This') then begin
                  sysoplog('* Deleted file base: '+memuboard.name);
                  dlbed(ii);
                  if pynq('Delete Directory File') then begin
                    nl; sprint('Deleting: '+s0);
                    {$I-} assign(f,s0); reset(f); close(f); {$I+}
                    if (ioresult=0) then erase(f);
                    nl; sprint('Deleting: '+copy(s0,1,pos('.',s0)-1)+'.SCN');
                    {$I-} assign(f,copy(s0,1,pos('.',s0)-1)+'.SCN'); reset(f); close(f); {$I+}
                    if (IOResult=0) then erase(f);
                    pausescr;
                  end;
                end;
              end;
          end;
      'I':begin
            prt('^5^1File Base To Insert Before ^9[^20^9-^2'+cstr(maxulb+1)+'^9]: ^1'); inu(ii);
            prt('^5^1Insert How Many Boards ^9[^21^9-^2'+cstr(maxuboards-maxulb)+'^9]: ^1'); inu(iii);
            if not ((iii>0) and (iii<(maxuboards-maxulb))) then iii:=1;
            for iv:=1 to iii do
              if ((ii>=0) and (ii<=maxulb+1)) then begin
                sysoplog('* Inserted new file base');
                dlbei(ii);
              end
          end;
      'E':dlbem;
      'P':dlbepi;
      'T':ltype:=ltype mod 3+1;   { toggle between 1, 2 & 3 }
    end;
  until (done) or (hangup);
  close(ulf);

  if ((fileboard<0) or (fileboard>maxulb)) then fileboard:=1;
  readuboard:=-1; loaduboard(fileboard);
end;

end.
