{ÖÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ·
 º ú                        Revelation BBS Systems                          ú º
 º                          ÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍ                            º
 º                                                                            º
 º FileName   : SYSOP2E.PAS                                                   º
 º Description: Full-Screen Sysop Flags Editor                                º
 º Version    : v0.1000                                                       º
 º                                                                            º
 º ú                                                                        ú º
 ÓÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ½}
{$A+,B+,E+,F+,I+,L+,N-,O+,R-,S+,V-}
unit sysop2e;

interface

uses crt, dos, overlay, common;

procedure poflagfunc;

implementation

var
 changed:boolean;  { Unsaved edits }
 sys:systatrec;  { System totals }
 sf:file of systatrec;  { File of systat records }


{ Display the current command prompt. }
procedure drawprompt;
begin
  movexy(3,19);
  sprompt(#3#1+'Select An Option: ');
end;

{ Move to the active field. }
procedure movecursor(clr:boolean);
begin
  movexy(21,19);
  sprompt('   ');
  movexy(21,19);
end;

{ Paint the screen background. }
procedure showbackground;
begin
  cls;
  nl;
  sprompt(#3#9'ÉÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍËÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍ»^M');
  sprompt(#3#9'º                                     º                                     º^M');
  sprompt(#3#9'º                                     º                                     º^M');
  sprompt(#3#9'º                                     º                                     º^M');
  sprompt(#3#9'º                                     º                                     º^M');
  sprompt(#3#9'º                                     º                                     º^M');
  sprompt(#3#9'º                                     º                                     º^M');
  sprompt(#3#9'º                                     º                                     º^M');
  sprompt(#3#9'º                                     º                                     º^M');
  sprompt(#3#9'º                                     º                                     º^M');
  sprompt(#3#9'º                                     º                                     º^M');
  sprompt(#3#9'º                                     º                                     º^M');
  sprompt(#3#9'º                                     º                                     º^M');
  sprompt(#3#9'º                                     º                                     º^M');
  sprompt(#3#9'º                                     º                                     º^M');
  sprompt(#3#9'º                                     º                                     º^M');
  sprompt(#3#9'ÈÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍ¹                                     º^M');
  sprompt(#3#9'                                      ÈÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍ¼^M');
end;


{ Draw the initial editor screen. }
procedure drawinitial(which:byte);
var s:string;
begin
  with sys do begin
    case which of
       1:begin
           movexy(3,3);
           sprompt(#3#9+'['+#3#2+'A'+#3#9+']'+#3#1+' Yes/No Display/Res. Type : ');
           case yntype of
             1:s:='Rev ';
             2:s:='TG27';
             3:s:='Cel ';
           end;
           sprompt(#3#5+s);
         end;
       2:begin
           movexy(41,3);
           sprompt(#3#9+'['+#3#2+'P'+#3#9+']'+#3#1+' Run Lotto Event Nightly  : ');
           sprompt(#3#5+onoff(lottonight));
         end;
       3:begin
           movexy(3,4);
           sprompt(#3#9+'['+#3#2+'B'+#3#9+']'+#3#1+' NewUser Disclaimer Rebuff: ');
           if noagree=1 then s:='Hang' else s:='Msg ';
           sprompt(#3#5+s);
         end;
       4:begin
           movexy(41,4);
           sprompt(#3#9+'['+#3#2+'R'+#3#9+']'+#3#1+' New User Voting System   : ');
           sprompt(#3#5+onoff(newuservoting));
         end;
       5:begin
           movexy(3,5);
           sprompt(#3#9+'['+#3#2+'C'+#3#9+']'+#3#1+' Local Password Protection: ');
           sprompt(#3#5+onoff(localpass));
         end;
       6:begin
           movexy(41,5);
           if scrollbacksize=0 then
             sprompt(#3#9+'['+#3#2+'S'+#3#9+']'+#3#1+' ScrollBack Buffer        : '+#3#5+'Off ')
           else
             sprompt(#3#9+'['+#3#2+'S'+#3#9+']'+#3#1+' Scrollback Buffer        : '+#3#5+'On  ');
         end;
       7:begin
           movexy(3,6);
           sprompt(#3#9+'['+#3#2+'D'+#3#9+']'+#3#1+' Local Screen Security    : ');
           sprompt(#3#5+onoff(localscreensec));
         end;
       8:begin
           movexy(41,6);
           sprompt(#3#9+'['+#3#2+'T'+#3#9+']'+#3#1+' Give FPoints On Holidays : ');
           sprompt(#3#5+onoff(givegift));
         end;
       9:begin
           movexy(3,7);
           sprompt(#3#9+'['+#3#2+'E'+#3#9+']'+#3#1+' Global Activity Trapping : ');
           sprompt(#3#5+onoff(globaltrap));
         end;
      10:begin
           movexy(41,7);
           sprompt(#3#9+'['+#3#2+'U'+#3#9+']'+#3#1+' Number Of Points To Give : ');
           sprompt(#3#5+cstr(giftpts));
         end;
      11:begin
           movexy(3,8);
           sprompt(#3#9+'['+#3#2+'F'+#3#9+']'+#3#1+' Auto Chat Buffer Open    : ');
           sprompt(#3#5+onoff(autochatopen));
         end;
      12:begin
           movexy(41,8);
           sprompt(#3#9+'['+#3#2+'V'+#3#9+']'+#3#1+' Shuttle Logon System Type: ');
           case shuttlesys of
             0:s:='Rand';
             1:s:='User';
             2:s:='Norm';
             3:s:='Num ';
             4:s:='DOS ';
             5:s:='Pull';
           end;
           sprompt(#3#5+s);
         end;
      13:begin
           movexy(3,9);
           sprompt(#3#9+'['+#3#2+'G'+#3#9+']'+#3#1+' Off Hook In Local Logon  : ');
           sprompt(#3#5+onoff(offhooklocallogon));
         end;
      14:begin
           movexy(41,9);
           sprompt(#3#9+'['+#3#2+'W'+#3#9+']'+#3#1+' Number Of NUV Yes Votes  : ');
           sprompt(#3#5+cstr(yesvotes));
         end;
      15:begin
           movexy(3,10);
           sprompt(#3#9+'['+#3#2+'H'+#3#9+']'+#3#1+' Manditory Voting         : ');
           sprompt(#3#5+onoff(forcevoting));
         end;
      16:begin
           movexy(41,10);
           sprompt(#3#9+'['+#3#2+'X'+#3#9+']'+#3#1+' Number Of NUV No Votes   : ');
           sprompt(#3#5+cstr(novotes));
         end;
      17:begin
           movexy(3,11);
           sprompt(#3#9+'['+#3#2+'I'+#3#9+']'+#3#1+' Conferencing Active      : ');
           sprompt(#3#5+onoff(confactive));
         end;
      18:begin
           movexy(41,11);
           sprompt(#3#9+'['+#3#2+'Y'+#3#9+']'+#3#1+' MultiNode Revelation Sys : ');
           if regnodes > 1 then sprompt(#3#5+onoff(MultiLine))
             else sprompt(#3#5+'N/A');
         end;
      19:begin
           movexy(3,12);
           sprompt(#3#9+'['+#3#2+'J'+#3#9+']'+#3#1+' UL Duplicate File Search : ');
           sprompt(#3#5+onoff(searchdup));
         end;
      20:begin
           movexy(41,12);
           sprompt(#3#9+'['+#3#2+'1'+#3#9+']'+#3#1+' E-Mail Board Number      : ');
           sprompt(#3#5+cstr(emailboard));
         end;
      21:begin
           movexy(3,13);
           sprompt(#3#9+'['+#3#2+'K'+#3#9+']'+#3#1+' Strip Color Off SysOp Log: ');
           sprompt(#3#5+onoff(stripclog));
         end;
      22:begin
           movexy(41,13);
           sprompt(#3#9+'['+#3#2+'2'+#3#9+']'+#3#1+' Mins Before TimeOut Bell : ');
           if timeoutbell=-1 then s:='Off' else s:=cstr(timeoutbell);
           sprompt(#3#5+s);
         end;
      23:begin
           movexy(3,14);
           sprompt(#3#9+'['+#3#2+'L'+#3#9+']'+#3#1+' Logon Phone Number Check : ');
           sprompt(#3#5+onoff(phonepw));
         end;
      24:begin
           movexy(41,14);
           sprompt(#3#9+'['+#3#2+'3'+#3#9+']'+#3#1+' Mins Before TimeOut      : ');
           if timeout=-1 then s:='Off' else s:=cstr(timeout);
           sprompt(#3#5+s);
         end;
      25:begin
           movexy(3,15);
           sprompt(#3#9+'['+#3#2+'M'+#3#9+']'+#3#1+' Use BIOS For Video Output: ');
           sprompt(#3#5+onoff(usebios));
         end;
      26:begin
           movexy(41,15);
           sprompt(#3#9+'['+#3#2+'4'+#3#9+']'+#3#1+' Upload For Validation    : ');
           if usevalups=1 then sprompt(#3#5+'Yes') else sprompt(#3#5+'No ');
         end;
      27:begin
           movexy(3,16);
           sprompt(#3#9+'['+#3#2+'N'+#3#9+']'+#3#1+' Supress Snow On CGA      : ');
           sprompt(#3#5+onoff(cgasnow));
         end;
      28:begin
           movexy(41,16);
           sprompt(#3#9+'['+#3#2+'5'+#3#9+']'+#3#1+' FILE_ID.DIZ Importing    : ');
           sprompt(#3#5+onoff(UseFILE_ID_DIZ));
         end;
      29:begin
           movexy(3,17);
           sprompt(#3#9+'['+#3#2+'O'+#3#9+']'+#3#1+' Use EMS For Overlay File : ');
           sprompt(#3#5+onoff(ems_overlay));
         end;
      30:begin  {UsersDecideDIZ:bool}
           movexy(41,17);
           sprompt(#3#9+'['+#3#2+'6'+#3#9+']'+#3#1+' Users Decide to use DIZ  : ');
           If ((UseFILE_ID_DIZ)=FALSE) then sprint(#3#5+'N/A') else begin
             if (UsersDecideDIZ=TRUE) then sprint(#3#5+'Yes') else sprint(#3#5+'No ');
           end;
         end;
      31:begin
           movexy(41,18);
           sprompt(#3#9+'['+#3#2+'7'+#3#9+']'+#3#1+' Auto-SysOp Fast Logon    : ');
           sprompt(#3#5+onoff(autosysopfastlogon));
         end;
     { Skips 3,18 for FUTURE USE }
    end;
  end;
end;


{ Change the highlighted setting. }
procedure modifyconfig(which:byte);
var s:string;
    jerk:boolean;  { Argument to onoff }
begin
  with sys do begin
    case which of
      1:begin
          movexy(34,3);
          if not (yntype in [1..3]) then yntype:=1;
          if yntype=3 then yntype:=1 else inc(yntype);
          case yntype of
            1:s:='Rev ';
            2:s:='TG27';
            3:s:='Cel ';
          end;
          sprompt(#3#5+s);
        end;
      2:begin
          movexy(72,3);
          lottonight:=not lottonight;
          sprompt(#3#5+onoff(lottonight));
        end;
      3:begin
          movexy(34,4);
          if noagree=1 then noagree:=2 else noagree:=1;
          if noagree=1 then s:='Hang' else s:='Msg ';
          sprompt(#3#5+s);
        end;
      4:begin
          movexy(72,4);
          newuservoting:=not newuservoting;
          sprompt(#3#5+onoff(newuservoting));
        end;
      5:begin
          movexy(34,5);
          localpass:=not localpass;
          sprompt(#3#5+onoff(localpass));
        end;
      6:begin
          movexy(72,5);
          if scrollbacksize>0 then begin
            jerk:=false;
            scrollbacksize:=0;
          end else begin
            jerk:=true;
            scrollbacksize:=1;
          end;
          sprompt(#3#5+onoff(jerk));
        end;
      7:begin
          movexy(34,6);
          localscreensec:=not localscreensec;
          sprompt(#3#5+onoff(localscreensec));
        end;
      8:begin
          movexy(72,6);
          givegift:=not givegift;
          sprompt(#3#5+onoff(givegift));
        end;
      9:begin
          movexy(34,7);
          globaltrap:=not globaltrap;
          sprompt(#3#5+onoff(globaltrap));
        end;
     10:begin
          movexy(72,7);
          cl(2);
          str(giftpts,s);
          buf:=s;
          input(s,3);
          if s='' then s:='0';
          if (value(s)<256) then giftpts:=value(s)
          else str(giftpts,s);
          movexy(72,7);
          sprompt(#3#5+s);
         end;
     11:begin
          movexy(34,8);
          autochatopen:=not autochatopen;
          sprompt(#3#5+onoff(autochatopen));
        end;
     12:begin
          movexy(72,8);
          if yntype=5 then yntype:=0 else inc(yntype);
          case yntype of
            0:s:='Rand';
            1:s:='User';
            2:s:='Norm';
            3:s:='Num ';
            4:s:='DOS ';
            5:s:='Pull';
          end;
          sprompt(#3#5+s);
        end;
     13:begin
          movexy(34,9);
          offhooklocallogon:=not offhooklocallogon;
          sprompt(#3#5+onoff(offhooklocallogon));
        end;
     14:begin
          movexy(72,9);
          cl(2);
          str(yesvotes,s);
          buf:=s;
          input(s,3);
          if s='' then s:='0';
          if (value(s)<256) then yesvotes:=value(s)
          else str(yesvotes,s);
          movexy(72,9);
          sprompt(#3#5+s);
        end;
     15:begin
          movexy(34,10);
          forcevoting:=not forcevoting;
          sprompt(#3#5+onoff(forcevoting));
        end;
     16:begin
          movexy(72,10);
          cl(2);
          str(novotes,s);
          buf:=s;
          input(s,3);
          if s='' then s:='0';
          if (value(s)<256) then novotes:=value(s)
          else str(novotes,s);
          movexy(72,10);
          sprompt(#3#5+s);
        end;
     17:begin
          movexy(34,11);
          confactive:=not confactive;
          sprompt(#3#5+onoff(confactive));
        end;
     18:begin
          if regnodes>1 then begin
            movexy(72,11);
            multiline:=not multiline;
            sprompt(#3#5+onoff(multiline));
          end else sprompt(^G);
        end;
     19:begin
          movexy(34,12);
          searchdup:=not searchdup;
          sprompt(#3#5+onoff(searchdup));
        end;
     20:begin
          movexy(72,12);
          cl(2);
          str(emailboard,s);
          buf:=s;
          input(s,3);
          if s='' then s:='0';
          if (value(s)<=numboards) then emailboard:=value(s)
          else str(emailboard,s);
          movexy(72,12);
          sprompt(#3#5+s);
        end;
     21:begin
          movexy(34,13);
          stripclog:=not stripclog;
          sprompt(#3#5+onoff(stripclog));
        end;
     22:begin
          movexy(72,13);
          cl(2);
          str(timeoutbell,s);
          buf:=s;
          input(s,3);
          if s='' then s:='-1';
          if (value(s)<256) and (value(s)>-2) then timeoutbell:=value(s)
          else str(timeoutbell,s);
          movexy(72,13);
          sprompt(#3#5+s);
        end;
     23:begin
          movexy(34,14);
          phonepw:=not phonepw;
          sprompt(#3#5+onoff(phonepw));
        end;
     24:begin
          movexy(72,14);
          cl(2);
          str(timeout,s);
          buf:=s;
          input(s,3);
          if s='' then s:='-1';
          if (value(s)<256) and (value(s)>-2) then timeout:=value(s)
          else str(timeout,s);
          movexy(72,14);
          sprompt(#3#5+s);
        end;
     25:begin
          movexy(34,15);
          usebios:=not usebios;
          sprompt(#3#5+onoff(usebios));
        end;
     26:begin
          movexy(72,15);
          if usevalups=1 then usevalups:=0 else usevalups:=1;
          if usevalups=1 then sprompt(#3#5+'Yes') else sprompt(#3#5+'No ');
        end;
     27:begin
          movexy(34,16);
          cgasnow:=not cgasnow;
          sprompt(#3#5+onoff(cgasnow));
        end;
     28:begin
          movexy(72,16);
          UseFILE_ID_DIZ:=not UseFILE_ID_DIZ;
          sprompt(#3#5+onoff(UseFILE_ID_DIZ));
          drawinitial(30);
        end;
     29:begin
          movexy(34,17);
          ems_overlay:=not ems_overlay;
          sprompt(#3#5+onoff(ems_overlay));
        end;
     30:begin
          if UseFILE_ID_DIZ=FALSE then exit;
          movexy(72,17);
          UsersDecideDIZ:=not UsersDecideDIZ;
          if UsersDecideDIZ=TRUE then sprompt(#3#5+'Yes') else sprompt(#3#5+'No ');
        end;
     31:begin
          movexy(72,18);
          autosysopfastlogon:=not autosysopfastlogon;
          sprompt(#3#5+onoff(autosysopfastlogon));
        end;
    end;
  end;
end;

{ Run the configuration dialogue. }
procedure doconfig;
var c:char;

  { Repaint the current display. }
  procedure redraw;
  var count:integer;  { Number of entries }
  begin
    changed:=FALSE;
    showbackground;
    for count:=1 to 31 do drawinitial(count);
    drawprompt;
  end;

begin
  redraw;
  repeat
    movecursor(TRUE);
    changed:=TRUE;
    onekcr:=FALSE;
    forceonek:=TRUE;
    onek(c,'ABCDEFGHIJKLMNOPQRSTUVWXY1234567'^M);
    case c of
     'A':ModifyConfig(1);
     'P':ModifyConfig(2);
     'B':ModifyConfig(3);
     'R':ModifyConfig(4);
     'C':ModifyConfig(5);
     'S':ModifyConfig(6);
     'D':ModifyConfig(7);
     'T':ModifyConfig(8);
     'E':ModifyConfig(9);
     'U':ModifyConfig(10);
     'F':ModifyConfig(11);
     'V':ModifyConfig(12);
     'G':ModifyConfig(13);
     'W':ModifyConfig(14);
     'H':ModifyConfig(15);
     'X':ModifyConfig(16);
     'I':ModifyConfig(17);
     'Y':ModifyConfig(18);
     'J':ModifyConfig(19);
     '1':ModifyConfig(20);
     'K':ModifyConfig(21);
     '2':ModifyConfig(22);
     'L':ModifyConfig(23);
     '3':ModifyConfig(24);
     'M':ModifyConfig(25);
     '4':ModifyConfig(26);
     'N':ModifyConfig(27);
     '5':ModifyConfig(28);
     'O':ModifyConfig(29);
     '6':ModifyConfig(30);
     '7':ModifyConfig(31);
      ^M:Redraw;
      else changed:=TRUE;
    End;
  until (hangup) or (c='Q');
end;


{ Configure access flag functions. }
procedure poflagfunc;
begin

{  assign(sf,softwarefilename+'.DAT');
  reset(sf);  }
  If Exist(Start_Dir+'\'+SoftwareFileName+'.DAT') then Assign(sf,Start_Dir+'\'+SoftwareFileName+'.DAT')
  Else Assign(sf,GetEnv('REV')+'\'+SoftwareFileName+'.DAT');
  Reset(sf);
  read(sf,sys);
  close(sf);
  doconfig;
  rewrite(sf);
  write(sf,sys);
  close(sf);
  reset(sf);
  read(sf,systat);
  close(sf);
  movexy(1,21);
end;

end.
