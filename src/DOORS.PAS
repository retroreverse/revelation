{ÖÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ·
 º ú                        Revelation BBS Systems                          ú º
 º                          ÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍ                            º
 º                                                                            º
 º FileName   : DOORS.PAS                                                     º
 º Description: Door File Routines                                            º
 º Version    : v0.1100                                                       º
 º                                                                            º
 º ú                                                                        ú º
 ÓÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ½}
{$A+,B+,E+,F+,I+,L+,N-,O+,R-,S+,V-}
unit doors;

interface

uses
  crt, dos, overlay,
  execbat,
  common;

function process_door(s:astr):astr;
procedure write_dorinfo1_def(rname:boolean);     { RBBS-PC DORINFO1.DEF }
procedure write_door_sys(rname:boolean);         { GAP DOOR.SYS }
procedure write_chain_txt;                       { WWIV CHAIN.TXT }
procedure write_callinfo_bbs(rname:boolean);     { Wildcat! CALLINFO.BBS }
procedure write_sfdoors_dat(rname:boolean);      { Spitfire SFDOORS.DAT }
procedure dodoorfunc(kind:char; cline:astr);

implementation

{ Format a time interval. }
function timestr:astr;
var i:astr;
begin
  {str(nsl/60,i);}
  {i:=copy(i,2,length(i));}
  {i:=copy(i,1,pos('.',i)-1);}
  i:=cstrr(nsl/60,10);
  timestr:=i;
end;

{ Prepare the caller's session and run a door. }
function process_door(s:astr):astr;
var i,tb:integer;  { Result of random }
    sda,namm:astr;  { Result of caps }
    sdoor:string[255];  { Door command }
begin
  namm:=caps(thisuser.realname);
  sdoor:='';
  for i:=1 to length(s) do begin
    if copy(s,i,1)='@' then begin
      sda:='';
      case upcase(s[i+1]) of
        'B':if spd<>'KB' then sda:=spd else sda:='0';
        'D':begin
              loaduboard(fileboard);
              sda:=memuboard.dlpath;
            end;
        'F':sda:=copy(namm,1,pos(' ',namm)-1);
        'G':if okansi then sda:='1' else sda:='0';
        'I':begin
              loaduboard(fileboard);
              sda:=systat.SystemPath;
              if (copy(sda,length(sda),1)<>'\') then sda:=sda+'\';
              sda:=sda+memuboard.filename+'.DIR';
            end;
        'L':begin
              if (pos(' ',namm)=0) then sda:=namm else
                sda:=copy(namm,pos(' ',namm)+1,length(namm));
            end;
        'M':begin
              tb:=random(99);
              if tb > 9 then sda:=cstr(tb) else
                sda:='0'+cstr(tb);
            end;
        'N':sda:=caps(thisuser.name);
        'T':sda:=timestr;
        'R':sda:=(copy(nam,pos('#',nam)+1,length(nam)));
      end;
      sdoor:=sdoor+sda;
      inc(i);
    end
    else sdoor:=sdoor+copy(s,i,1);
  end;
  process_door:=sdoor;
end;

{ Write the DORINFO1.DEF drop file. }
procedure write_dorinfo1_def(rname:boolean);  (* RBBS-PC's DORINFOx.DEF *)
var fp:text;  { Output text stream }
    first,last:astr;  { Range boundary }
    s:astr;
begin
(*  assign(fp,'DORINFOx.DEF'); *)
  if (regnodes>=1) and (systat.multiline) then
    assign(fp,'DORINFO'+cstr(nodenumber)+'.DEF')
  else assign(fp,'DORINFO1.DEF');
	rewrite(fp);
	writeln(fp,stripcolor(systat.bbsname));
(*
	first:=copy(systat.sysopname,1,pos(' ',systat.sysopname)-1);
	last:=copy(systat.sysopname,length(first)+2,length(systat.sysopname));
*)
  If Pos(' ',Systat.SysOpName)>0 then begin
   First:=Copy(Systat.SysOpName,1,Pos(' ',Systat.SysOpName)-1);
   Last:=Copy(Systat.SysOpName,Pos(' ',Systat.SysOpName)+1,255);
  End
  Else begin
   First:=Systat.SysOpName;
   Last:='';
  End;
  writeln(fp,first);
  writeln(fp,last);
  if ConnectSpd='KB' then writeln(fp,'COM0') else writeln(fp,'COM'+cstr(modemr.comport));
  if ConnectSpd='KB' then s:='0' else s:=ConnectSpd;
  writeln(fp,s+' BAUD,N,8,1');
  WriteLn(fp,'0');
  if (rname) then begin
    if pos(' ',thisuser.realname)=0 then begin
      first:=thisuser.realname;
      last:='';
    end else begin
      first:=copy(thisuser.realname,1,pos(' ',thisuser.realname)-1);
      last:=copy(thisuser.realname,length(first)+2,length(thisuser.realname));
    end;
    first:=allcaps(first);
    last:=allcaps(last);
  end else begin
    if pos(' ',thisuser.name)=0 then begin
      first:=thisuser.name;
      last:='';
    end else begin
      first:=copy(thisuser.name,1,pos(' ',thisuser.name)-1);
      last:=copy(thisuser.name,length(first)+2,length(thisuser.name));
    end;
  end;
  writeln(fp,caps(first));
  writeln(fp,caps(last));
  writeln(fp{,thisuser.modemtype});
  if (ansi in thisuser.ac) then writeln(fp,'1') else writeln(fp,'0');
  writeln(fp,thisuser.sl);
  s:=timestr;
  if length(s)>3 then s:='999';
  writeln(fp,s);
  writeln(fp,'0');
  close(fp);
end;

{ Write the DOOR.SYS drop file. }
procedure write_door_sys(rname:boolean);    (* GAP's DOOR.SYS *)
var fp:text;  { Output text stream }
    i:integer;
    s:astr;
begin
  assign(fp,'door.sys');
  rewrite(fp);
  if ConnectSpd<>'KB' then writeln(fp,'COM'+cstr(modemr.comport)+':') else writeln(fp,'COM0:');
  if ConnectSpd<>'KB' then writeln(fp,ConnectSpd) else writeln(fp,cstr(modemr.maxbaud));
	writeln(fp,' 8');
	writeln(fp,' 1');
	writeln(fp,' N');
	if wantout then writeln(fp,' Y') else writeln(fp,' N');
	writeln(fp,' Y');
	if sysop then writeln(fp,' Y') else writeln(fp,' N');
	if alert in thisuser.ac then writeln(fp,' Y') else writeln(fp,' N');
  if (rname) then writeln(fp,thisuser.realname) else writeln(fp,thisuser.name);
  writeln(fp{,thisuser.modemtype});
  writeln(fp,copy(thisuser.ph,1,3)+' '+copy(thisuser.ph,5,8));
  writeln(fp,copy(thisuser.ph,1,3)+' '+copy(thisuser.ph,5,8));
  writeln(fp,thisuser.pw);
  writeln(fp,cstr(thisuser.sl));
  writeln(fp,cstr(thisuser.loggedon));
  writeln(fp,thisuser.laston);
  writeln(fp,cstrl(trunc(nsl)));
  writeln(fp,cstr(trunc(nsl) div 60));
  if okansi then writeln(fp,'GR') else writeln(fp,'NG');
  writeln(fp,cstr(thisuser.pagelen));
	if novice in thisuser.ac then writeln(fp,' N') else writeln(fp,' Y');
  s:='';
  for i:=1 to 7 do
    if chr(i+64) in thisuser.ar then s:=s+cstr(i);
  writeln(fp,s);
  writeln(fp,'7');
	writeln(fp,'12/31/99');
	writeln(fp,' '+cstr(usernum));
	writeln(fp,' X');
	writeln(fp,' '+cstr(thisuser.uploads));
	writeln(fp,' '+cstr(thisuser.downloads));
	writeln(fp,' '+cstr(trunc(thisuser.dk)));
	writeln(fp,' 999999');
  close(fp);
end;

{ Write the CHAIN.TXT drop file. }
procedure write_chain_txt;
var fp:text;  { Working text stream }
    ton,tused:real;  { Elapsed session time }
    s:string[20];

  { Encode a Boolean for the drop file. }
  function bo(b:boolean):astr;
  begin
    if b then bo:='1' else bo:='0';
  end;

begin
  assign(fp,'chain.txt');
  rewrite(fp);
  with thisuser do begin
    writeln(fp,usernum);                      { user number        }
    writeln(fp,name);                         { user name          }
    writeln(fp,realname);                     { real name          }
    writeln(fp,'');                           { "call sign" ?      }
    writeln(fp,ageuser(bday));                { age                }
    writeln(fp,sex);                          { sex                }
(*
    str(credit:7,s); writeln(fp,s+'.00');     { credit             }
*)
    WriteLn(fp);

    writeln(fp,laston);                       { laston date        }
    writeln(fp,linelen);                      { # screen columns   }
    writeln(fp,pagelen);                      { # screen rows      }
    writeln(fp,sl);                           { SL                 }
    writeln(fp,bo(so));                       { is he a SysOp?     }
    writeln(fp,bo(cso));                      { is he a CoSysOp?   }
    writeln(fp,bo(okansi));                   { is graphics on?    }
    writeln(fp,bo(incom));                    { is remote?         }
    str(nsl:10:2,s); writeln(fp,s);           { time left (sec)    }
    writeln(fp,systat.SystemPath);             { gfiles path        }
    writeln(fp,systat.SystemPath);             { data path          }
    writeln(fp,'SYSOP.LOG');                  { SysOp log filespec }
    s:=ConnectSpd; if (s='KB') then s:='0';          { baud rate          }
    writeln(fp,s);
    writeln(fp,modemr.comport);               { COM port           }
    writeln(fp,stripcolor(systat.bbsname));   { system name        }
    writeln(fp,systat.sysopname);             { SysOp's name       }
    with timeon do begin
      ton:=hour*3600.0+min*60.0+sec;
      tused:=timer-ton;
      if (tused<0) then tused:=tused+3600.0*24.0;
    end;
    writeln(fp,trunc(ton));                   { secs on f/midnight }
    writeln(fp,trunc(tused));                 { time used (sec)    }
    writeln(fp,uk);                           { upload K           }
    writeln(fp,uploads);                      { uploads            }
    writeln(fp,dk);                           { download K         }
    writeln(fp,downloads);                    { downloads          }
    writeln(fp,'8N1');                        { COM parameters     }
  end;
  close(fp);
end;

{ Write the CALLINFO.BBS drop file. }
procedure write_callinfo_bbs(rname:boolean);
var fp:text;  { Working text stream }
		s:astr;

  { Encode a Boolean for the drop file. }
  function bo(b:boolean):astr;
  begin
    if b then bo:='1' else bo:='0';
  end;

begin
  assign(fp,'callinfo.bbs');
  rewrite(fp);
  with thisuser do begin
    if (rname) then writeln(fp,allcaps(thisuser.realname)) else writeln(fp,allcaps(thisuser.name));
    if ConnectSpd='300' then s:='1' else
      if ConnectSpd='1200' then s:='2' else
      if ConnectSpd='2400' then s:='0' else
      if ConnectSpd='9600' then s:='3' else
      if ConnectSpd='KB' then s:='5' else
      s:='4';
    writeln(fp,s);
    writeln(fp{,allcaps(thisuser.modemtype)});
    writeln(fp,cstr(thisuser.sl));
    writeln(fp,timestr);
    if okansi then writeln(fp,'COLOR') else writeln(fp,'MONO');
    writeln(fp,thisuser.pw);
    writeln(fp,cstr(usernum));
    writeln(fp,'0');
    writeln(fp,copy(time,1,5));
    writeln(fp,copy(time,1,5)+' '+date);
    writeln(fp,'A');
    writeln(fp,'0');
    writeln(fp,'999999');
    writeln(fp,'0');
    writeln(fp,'999999');
    writeln(fp,thisuser.ph);
    writeln(fp,thisuser.laston+' 00:00');
    if (novice in thisuser.ac) then writeln(fp,'NOVICE') else writeln(fp,'EXPERT');
    writeln(fp,'All');
    writeln(fp,'01/01/80');
    writeln(fp,cstr(thisuser.loggedon));
    writeln(fp,cstr(thisuser.pagelen));
    writeln(fp,'0');
    writeln(fp,cstr(thisuser.uploads));
    writeln(fp,cstr(thisuser.downloads));
    writeln(fp,'8  { Databits }');
    if ((incom) or (outcom)) then writeln(fp,'REMOTE') else writeln(fp,'LOCAL');
    if ((incom) or (outcom)) then writeln(fp,'COM'+cstr(modemr.comport)) else writeln(fp,'COM0');
    writeln(fp,thisuser.bday);
    if ConnectSpd='KB' then writeln(fp,cstr(modemr.maxbaud)) else writeln(fp,ConnectSpd);
    if ((incom) or (outcom)) then writeln(fp,'TRUE') else writeln(fp,'FALSE');
    if (spdarq) then write(fp,'MNP/ARQ') else write(fp,'Normal');
    writeln(fp,' Connection');
    writeln(fp,'12/31/99 23:59');
    writeln(fp,'1');
    writeln(fp,'1');
  end;
  close(fp);
end;

{ Write the SFDOORS.DAT drop file. }
procedure write_sfdoors_dat(rname:boolean);   { Spitfire SFDOORS.DAT }
var fp:text;  { Output text stream }
    s:astr;
begin
  assign(fp,'SFDOORS.DAT');
  rewrite(fp);
  writeln(fp,cstr(usernum));
  if (rname) then writeln(fp,allcaps(thisuser.realname)) else writeln(fp,allcaps(thisuser.name));
  writeln(fp,thisuser.pw);
  if (rname) then begin
    if (pos(' ',thisuser.realname)=0) then s:=thisuser.realname
    else s:=copy(thisuser.realname,1,pos(' ',thisuser.realname)-1);
  end else begin
    if (pos(' ',thisuser.name)=0) then s:=thisuser.name
    else s:=copy(thisuser.name,1,pos(' ',thisuser.name)-1);
  end;
  writeln(fp,s);
  if (ConnectSpd='KB') then writeln(fp,'0') else writeln(fp,cstr(modemr.comport));
  writeln(fp,timestr);
  writeln(fp,'0');   { seconds since midnight }
  writeln(fp,start_dir);
  if okansi then writeln(fp,'TRUE') else writeln(fp,'FALSE');
  writeln(fp,cstr(thisuser.sl));
  writeln(fp,cstr(thisuser.uploads));
  writeln(fp,cstr(thisuser.downloads));
  writeln(fp,cstr(timeallow[thisuser.sl]));
  writeln(fp,'0');   { time on (seconds) }
  writeln(fp,'0');   { extra time (seconds) }
  writeln(fp,'FALSE');
  writeln(fp,'FALSE');
  writeln(fp,'FALSE');
  if (ConnectSpd='KB') then writeln(fp,'0') else writeln(fp,ConnectSpd);
  close(fp);
end;

{ Prepare the caller's session and run a door. }
procedure dodoorfunc(kind:char; cline:astr);
var doorstart,doorend,doortime:datetimerec;  { Calendar and clock fields }
    s,cline2:astr;  { Result of cline }
    retcode,savsl,savdsl:integer;  { Command exit status, Saved thisuser.sl, Saved thisuser.dsl }
    realname:boolean;  { Caller name on record }
    UFo:Boolean;  { User file was open }

begin
  realname:=FALSE;
  if ((sqoutsp(cline)='') and (incom)) then begin
    prfmsg('DORCMDNG','');
    if (cso) then prfmsg('DORCMDNE','');
    exit;
  end;

  if ((realsl<>-1) and (realdsl<>-1)) then begin
    savsl:=thisuser.sl; savdsl:=thisuser.dsl;
    thisuser.sl:=realsl; thisuser.dsl:=realdsl;
    saveuf;
  end;

  varstr:=date+tilde+time; prfmsg('DOROPEN',varstr);
  cline2:=cline;
  if copy(allcaps(cline2),1,2)='R;' then begin
    realname:=TRUE;
    cline2:=copy(cline2,3,length(cline2)-2);
  end;
  s:=process_door(cline2);
  case kind of
    'C':begin
          commandline('Outputting CHAIN.TXT (WWIV) ...');
          write_chain_txt;
        end;
    'D':begin
          commandline('Outputting DORINFO1.DEF (RBBS-PC) ...');
          write_dorinfo1_def(realname);
        end;
    'G':begin
          commandline('Outputting DOOR.SYS (GAP) ...');
          write_door_sys(realname);
        end;
    'S':begin
          commandline('Outputting SFDOORS.DAT (Spitfire) ...');
          write_sfdoors_dat(realname);
        end;
    'W':begin
          commandline('Outputting CALLINFO.BBS (Wildcat!) ...');
          write_callinfo_bbs(realname);
        end;
  end;
  commandline('Now running "'+s+'"');
  sysoplog('>> '+date+' '+time+'- Door "'+s+'"');
  close(sysopf);
  getdatetime(doorstart);
  shel1; shelldos(s,retcode); shel2;
  getdatetime(doorend);
  timediff(doortime,doorstart,doorend);

  chdir(start_dir);
  append(sysopf);

  if ((realsl<>-1) and (realdsl<>-1)) then begin
   UFo:=(FileRec(UserF).Mode<>FMClosed);
   If Not UFo Then Reset(UserF);

   Reset(UserF); seek(UserF,usernum); read(UserF,thisuser);
   thisuser.sl:=savsl; thisuser.dsl:=savdsl;

   If Not UFo Then Close(UserF);
  end;

  com_flush_rx;
  getdatetime(tim);

  sysoplog('>> '+date+' '+time+'- Returned (spent '+longtim(doortime)+')');
end;

end.
