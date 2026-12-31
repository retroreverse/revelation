{ÖÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ·
 º ú                        Revelation BBS Systems                          ú º
 º                          ÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍ                            º
 º                                                                            º
 º FileName   : SYSOP2B.PAS                                                   º
 º Description: File Paths/General Setup - System Configuration               º
 º Version    : v0.1500                                                       º
 º                                                                            º
 º ú                                                                        ú º
 ÓÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ½}
{$A+,B+,E+,F+,I+,L+,N-,O+,R-,S+,V-}
unit sysop2b;

interface

uses
  crt, dos, overlay,
  sysop3,
  common;

procedure pofile;

implementation

const
  aresure='Are You Sure This Is What You Want';

{ Check the selected configuration option. }
function wantit:boolean;
begin
  nl; wantit:=pynq(aresure);
end;

{ Handle an unchanged setting. }
procedure noch;
begin
  print('No Change.');
end;

{ Format the configured hours. }
function phours(s:astr; lotime,hitime:integer):astr;
begin
  if (lotime<>hitime) then
    phours:=tch(cstr(lotime div 60))+':'+tch(cstr(lotime mod 60))+'...'+
            tch(cstr(hitime div 60))+':'+tch(cstr(hitime mod 60))
  else
    phours:=s;
end;

{ Read the start and end times. }
procedure gettimerange(s:astr; var st1,st2:integer);
var t1,t2,t1h,t1m,t2h,t2m:integer;
begin
  if pynq(s) then begin
    nl; nl;
    print('All entries in 24 hour time.  Hour: (0-23), Minute: (0-59)');
    nl;
    prompt('Starting time:');
    prt('  Hour   : '); mpl(5); inu(t1h);
    if (t1h<0) or (t1h>23) then t1h:=0;
    prt('                Minute : '); mpl(5); inu(t1m);
    if (t1m<0) or (t1m>59) then t1m:=0;
    nl;
    prompt('Ending time:  ');
    prt('  Hour   : '); mpl(5); inu(t2h);
    if (t2h<0) or (t2h>23) then t2h:=0;
    prt('                Minute : '); mpl(5); inu(t2m);
    if (t2m<0) or (t2m>59) then t2m:=0;
    t1:=t1h*60+t1m; t2:=t2h*60+t2m;
  end
  else begin t1:=0; t2:=0; end;
  nl;
  prompt('Hours: '+phours('Undeclared',t1,t2));
  if (wantit) then begin
    st1:=t1;
    st2:=t2;
  end;
end;

{ Edit system paths and operating hours. }
procedure pofile;
var s:string[80];
    i:integer;
    c:char;
    Changed,
    abort,next,done:boolean;  { Cancellation requested, Skip to the next entry, Loop exit flag }
begin
  done:=FALSE;
  repeat
    with systat do begin
      cls;
      sprint(#3#5+'BBS configuration and file paths');
      nl;
      abort:=FALSE;
      printacr('A. Registered BBS Name:"'+bbsname+#3#3+'" ('+bbsphone+')',abort,next);
      printacr('B. Registered SysOp   :"'+sysopname+'"',abort,next);
      printacr('R. Registration Code  :'+RegCode,abort,next);
      printacr('C. SysOp chat hours   :'+mln(phours('*None*',lowtime,hitime),16)+
               'G. Under 9600b hours  :'+phours('Always allowed',blowtime,bhitime),abort,next);
      printacr('D. Regular DL hours   :'+mln(phours('Always allowed',dllowtime,dlhitime),16)+
               'H. Under 9600b DL hrs :'+phours('Always allowed',bdllowtime,bdlhitime),abort,next);
      printacr('E. Shuttle Logon is   :'+mln(aonoff(shuttlelog,'Active','In-active'),16)+
               'I. New users are      :'+aonoff(AllowNewUsers,'Accepted','Rejected'),abort,next);
      printacr('!. Lockout Under 9600b:'+syn(lock9600)+'             '+
               'J. Swap shell function:'+aonoff(swapshell,'Active','In-active'),abort,next);
      printacr('F. System Security                     '+
               'K. Pre-event warning  :'+cstr(eventwarningtime)+' seconds',abort,next);
{      printacr('L. Door Login User #  :'+cstr(doorlogonusernum),abort,next);}
      nl;
      printacr(' 1. System            :"'+SystemPath+'"',abort,next);
      printacr(' 2. Text File         :"'+TextPath+'"',abort,next);
      printacr(' 3. Message           :"'+MsgPath+'"',abort,next);
      printacr(' 4. Menu File         :"'+MenuPath+'"',abort,next);
      printacr(' 5. External Editor   :"'+ExternalEditor+'"',abort,next);
      printacr('',Abort,Next);
      printacr(' 6. System Start Menu :"'+AllStartMenu+'"',abort,next);
      printacr(' 7. Bulletin Prefix   :"'+BulletPrefix+'"',abort,next);

(*      printacr(' 9. High message pointer: (A):'+hmsg.ltr+' (B):'+cstr(hmsg.number)+' (C):'+cstr(hmsg.ext),abort,next);*)
      nl;
      prt('Enter selection (A-K,!,1-7) [Q]uit : ');
      onek(c,'QABRCDEFGHIJK!1234567'); nl;
      case c of
        'Q':done:=TRUE;
        'A':begin
              print('New BBS name:');
              prt(':'); inputwc(s,80);
              if (s<>'') then bbsname:=s else noch;
              nl;
              print('New BBS phone number, entered in the following format:');
              print(' ###-###-####');
              prt(':'); mpl(12); input(s,12);
              if (s<>'') then bbsphone:=s else noch;
            end;
        'B':begin
              prt('New SysOp name: '); mpl(30); inputl(s,30);
              if (s<>'') then sysopname:=s else noch;
            end;
        'C':if (incom) then
              sprint(#3#7+'This can only be changed locally.')
            else
              gettimerange('Do you want to declare sysop hours? ',
                            lowtime,hitime);
        'R':EnterRegCode;  {* Stored in COMMON *}
        'D':gettimerange('Do you want to declare download hours? ',
                          dllowtime,dlhitime);
        'E':shuttlelog:=pynq('Should Shuttle Logon Be Activated');
        '!':begin
              nl;
              lock9600:=pynq('Should Under 9600 Baud Callers Be LOCKED OUT');
            end;
        'F':begin
             Repeat
              Cls;
              print('System Passwords:');
              print('  1. System 1 Logon password :"'+System1pw+'"');
              print('  !. System 1 Security       :"'+System1Security+'"');

              print('  2. System 2 Logon password :"'+System2pw+'"');
              print('  @. System 2 Security       :"'+System2Security+'"');

              print('  3. System 3 Logon password :"'+System3pw+'"');
              print('  #. System 3 Security       :"'+System3Security+'"');

              print('  A. System (SysOp) password :"'+systempw+'"');
              print('  B. New user password       :"'+newuserpw+'"');
              print('  C. Lockout Baud password   :"'+LockoutPW+'"');
              nl;
              prt('^3Change ^2[^3A-C,1-3,Q^2]: ');
              onek(c,'QABC123!@#'^M);
              if (c in ['1'..'3','A'..'C','!','@','#']) then begin
                case c of
                  '1':prt('System 1 Logon password: ');
                  '2':prt('System 2 Logon password: ');
                  '3':prt('System 3 Logon password: ');
                  '!':prt('System 1 Security Requirement: ');
                  '@':prt('System 2 Security Requirement: ');
                  '#':prt('System 3 Security Requirement: ');
                  'A':prt('New SysOp password: ');
                  'B':prt('New new-user password: ');
                  'C':prt('New Lockout Baud password: ');
                end;
                mpl(20);
                Input(s,20);
                nl; print('New password: "'+s+'"');
                if (wantit) then
                  case c of
                    '1':System1pw:=s;
                    '2':System2pw:=s;
                    '3':System3pw:=s;
                    '!':System1Security:=s;
                    '@':System2Security:=s;
                    '#':System3Security:=s;
                    'A':systempw:=s;
                    'B':newuserpw:=s;
                    'C':LockoutPW:=s;
                  end;
              end;
             Until (c='Q') or (hangup);
            end;
        'G':gettimerange('Do You Want To Declare Low Baud Hours',
                          blowtime,bhitime);
        'H':gettimerange('Do You Want To Declare Under 9600 Baud Download Hours',
                          bdllowtime,bdlhitime);
        'I':AllowNewUsers:=pynq('Should New Users Be ACCEPTED');
        'J':swapshell:=pynq('Should The Swap Shell Function Be Used');
{       'L':begin
              prt('New DOOR LOGON USER NUMBER ['+cstr(doorlogonusernum)+']: ');
              inu(i);
              if ((not(badini)) and (i in [0..numusers])) then
                doorlogonusernum:=i;
            end; }
        'K':begin
              prt('New pre-event warning time ['+cstr(eventwarningtime)+'] : ');
              inu(i);
              if (not badini) then eventwarningtime:=i;
            end;
        '6'..'7':Begin
                  Prt('Enter new ');
                  Case c of
                   '6':Prt('System Start Menu');
                   '7':Prt('Bulletin Prefix');
                  End;
                  Prt(': '); {Mpl(8);}
                  Case c of
                   '6':inputwn(allstartmenu,8,changed);
                   '7':inputwn(bulletprefix,8,changed);
                  End;
                 End;
        '1'..'5':begin
              prt('Enter new ');
              case c of
                '1':prt('SYSTEM');
                '2':prt('TEXT');
                '3':prt('MSGS');
                '4':prt('MENUS');
                '5':prt('External Editor');
              end;
              prt(' path:');
							nl; mpl(60); inputmain(s,60,'UE');
              if (s<>'') then begin
                if (c In ['1'..'4']) And (copy(s,length(s),1)<>'\') then s:=s+'\';
                if (wantit) then
                  case c of
                    '1':SystemPath:=s;
                    '2':TextPath:=s;
                    '3':msgpath:=s;
                    '4':menupath:=s;
                    '5':ExternalEditor:=s;
                  end;
              end
              else noch;
            end;
(*        '9':begin
              sprint(#3#7+'!!!WARNING!!!'+#3#1);
              sprint(#3#5+'Do NOT use this command unless you know EXACTLY '+
                     'what you''re doing!!!');
              nl;
              prt('Change (A-C) [Q]uit :');
              onek(c,'QABC'^M);
              case c of
                'A':begin
                      prt('New letter (A-Z) :');
                      getkey(c); c:=upcase(c);
                      if (c in ['A'..'Z']) then hmsg.ltr:=c
                        else noch;
                    end;
                'B':begin
                      prt('New number (-32767-32768) :');
                      input(s,6); i:=value(s);
                      if ((i>=-32767) and (i<=32768)) then hmsg.number:=i
                        else noch;
                    end;
                'C':begin
                      prt('New extension (1-128) :');
                      inu(i);
                      if ((i>=1) and (i<=128)) then hmsg.ext:=i
                        else noch;
                    end;
                end;
            end;*)
      end;
    end;
  until (done) or (hangup);
  SaveSystat;
end;

end.
