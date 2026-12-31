{ÖÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ·
 º ú                        Revelation BBS Systems                          ú º
 º                          ÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍ                            º
 º                                                                            º
 º FileName   : NEWUSERS.PAS                                                  º
 º Description: New User Signup Shit                                          º
 º Version    : v0.1100                                                       º
 º                                                                            º
 º ú                                                                        ú º
 ÓÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ½}
{$A+,B+,E+,F+,I+,L+,N-,O+,R-,S+,V-}
unit newusers;

interface

uses
  crt, dos, overlay,
  cuser, common;

procedure newuser;
procedure newuserinit(nam:astr);

implementation

uses msg1,misc2,misc1,misc3,misc4,
     miscx,newvote,doors,archive,
     menus,uconfig,emulate,file1;

var
  newusername:astr;  { Name for the new account }


{ Collect initial registration details. }
procedure p1;
var c:char;
    i,ii:integer;
    s,s1,s2:astr;

  { Display registration information. }
  procedure showstuff;
  begin
   printf('system');
   printf('newuser'); (* FORCE TEN *)
   if exist(systat.textpath+'disclaim.msg') then begin (* Disclaimer *)
     prfmsg('NUB4DISC','');
     printf('disclaim');
     dyny:=true;
     if not pynq(getmsg('NUDOUAGR','')) then
       case systat.noagree of
         0:hangup:=TRUE;
         1:begin
             printf('noaccept');
             sysoplog('şşşş DID NOT ACCEPT NEW USER TERMS! şşşş');
           end;
       end;
    end; (* END FORCE TEN *)
  end;

  { Process registration questions. }
  procedure doitall;
  type neworderrec=array[1..10] of integer;
  const neworder:neworderrec=(7,9,10,8,12,2,5,13,24,-1);
  var i:integer;
      c:char;
  begin
    showstuff;
    if (newusername<>'') then begin
      thisuser.name:=newusername;
      newusername:='';
      i:=2;
    end else i:=1;

    if not (ansi in thisuser.ac) then
      repeat
        cstuff(neworder[i],1,thisuser);
        inc(i);
      until ((neworder[i]=-1) or (hangup))
    else setupnewuser(thisuser);
  end;

begin
 doitall;
end;

{ Complete the registration sequence. }
procedure p2;
var pw:string;  { Access password }
    tries,i:integer;  { Attempt count }
begin
  if (not hangup) then begin
    prfmsg('NUSAVING','');

    Reset(UserF);
    seek(UserF,usernum);
    write(UserF,thisuser);
    close(UserF);

    isr(thisuser.name,usernum);
    prfmsg('NUSAVDON','');


    printf('NFORMINF'); pausescr;
    if (systat.newuservoting) then
      for I:=1 to 9 do
        newuserquest(1,thisuser.name,'infofrm'+cstr(i));
    {Fill out the infoforms}
    for I:=1 to 9 do
      readq(systat.textpath+'newrfrm'+cstr(i),0);

    cls;
    prfmsg('NUYOUARE',allcaps(thisuser.name)+'~'+cstr(usernum));
    pausescr;
    prfmsg('NUAFTUR','');
    useron:=TRUE;
    window(1,1,80,25);
    cls;
    schangewindow(not cwindowon,systat.curwindow);
    cls;

    topscr;

    printf('NEWAPP');
    pausescr;
{    nl;}
  end;
end;

{ Set up a new caller account. }
procedure newuser;
var
  descript,fname:astr;  { Argument to newuserupload, File name }
begin
  sl1(#3#8+' ***'+#3#3+' NewUser on at: '+#3#5+connectspd+#3#3+' baud'+#3#8+' ***');
  if (systat.numusers>=9999) then begin
    sl1(#3#7+' [*] Maximum user count has been reached.');
    printf('maximum');
    hangup:=TRUE;
  end else begin
    p1; p2;
    wasnewuser:=TRUE;
    SendEMail(cstr(systat.newusermsgto), 'System '+cstr(CurrentSystem)+' New User Letter');
    if Systat.NewUserMsgBoard <> Systat.EmailBoard then MoveMsg(-2,Systat.NewUserMsgBoard);

    descript:=''; fname:='';
    if systat.usevalups=1 then newuserupload(descript,fname);
    {NewUser Upload for Validation}

    printf('NEWDONE');
    prfmsg('NUPLSWAI','');
    if systat.newuservoting and not hangup then addvote(descript,fname);
    {Modify NUV.DAT}

    inc(systat.todayzlog.newusers);
  end;
  useron:=TRUE;
end;

{ Set up a new caller account. }
procedure newuserinit(nam:astr);
var s,pw:astr;  { Access password }
    tries,i,j:integer;  { Attempt count }
    user:userrec;  { Caller account }
begin
{  nl;}
  if (systat.newuserpw<>'') then begin
    tries:=0; pw:='';
    while ((pw<>systat.newuserpw) and (tries<systat.maxlogontries) and (not hangup)) do begin
      WriteOSE(30);
      echo:=FALSE; input(pw,20); echo:=TRUE;
      if ((systat.newuserpw<>pw) {and (pw<>'')} ) then begin
        sl1(#3#8+'>>'+#3#1+' Illegal newuser password: "'+pw+'"');
        inc(tries);
      end;
    end;
    if (tries>=systat.maxlogontries) then begin
      printf('nonewusr');
      hangup:=TRUE;
    end;
  end;
  if hangup then exit;

  newusername:=nam;
  cls;
	ClearNodeFiles('New User','Applying For Access');
	Reset(UserF);
  j:=0;
  for i:=1 to filesize(UserF)-1 do begin
    seek(UserF,i); read(UserF,user);
    if ((user.deleted) and (j=0)) then j:=i;
  end;
  if (j<>0) then usernum:=j else usernum:=filesize(UserF);
  Close(UserF);
  {Get the User Number}

  prfmsg('NUINITNA',''); {95á9}
	with thisuser do begin
		deleted:=FALSE;
		IncomingMail:=0;
		OutGoingMail:=0;
		firston:=date; laston:=date;
		loggedon:=0; msgpost:=0; emailsent:=0; ontoday:=0;
		illegal:=0;
		downloads:=0; uploads:=0; dk:=0; uk:=0;
		linelen:=80; pagelen:=24; ttimeon:=0; note:='';
    lastmsg:=1; lastfil:=1; timebank:=0;
    for i:=1 to 3 do res[i]:=0;
    for i:=1 to 20 do vote[i]:=0;
    for i:=1 to 20 do nuv[i]:=0;

    for I:=1 to maxboard do begin
      loadboard(i);
      zscanm.zscan:=true;
      for j := 1 to 6 do zscanm.hiread[i]:=0;
      savezscanm;
    end;
    for I:=1 to maxulb do begin
      loaduboard(i);
      zscanf.zscan:=true;
      savezscanf;
    end;
    {Set all ZScan Pointers In All Bases}

    trapactivity:=FALSE; trapseperate:=FALSE;
    timebankadd:=0;
    mpointer:=-1;
    chatauto:=FALSE; chatseperate:=FALSE;
    slogseperate:=FALSE;
    AvatarColorAdjust:=FALSE;
    reset(UserF);
    seek(UserF,0);
    read(UserF,user);
    close(UserF);

    cols:=user.cols;
    sl:=systat.newsl; dsl:=systat.newdsl; realsl:=sl; realdsl:=dsl;
    filepoints:=systat.newfp; accountnote:=systat.autonote;
    ar:=systat.newar;
    tltoday:=timeallow[sl];
  end;
  {Initialize User Data}

  if (Not systat.AllowNewUsers) then begin
    printf('system');
    printf('nonewusr');
    hangup:=TRUE;
  end else begin
    with thisuser do begin
      name:='NEW USER';
      trapactivity:=FALSE;
      trapseperate:=FALSE;
    end;
    inittrapfile;
  end;
end;

end.
