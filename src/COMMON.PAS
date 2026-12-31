{ÖÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ·
 º ú                        Revelation BBS Systems                          ú º
 º                          ÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍ                            º
 º                                                                            º
 º FileName   : COMMON.PAS                                                    º
 º Description: Global Routines                                               º
 º Version    : n/a [Revelation v0.85]                                        º
 º                                                                            º
 º ú                                                                        ú º
 ÓÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ½}
{$A+,B+,E+,F+,I+,L-,N-,O-,R-,S+,V-}
Unit Common;

Interface

Uses Crt, Dos, Printer,
     myio, tmpcom, timejunk, scrlbk, tpansi, ExecFunc;

{$I FUNC}
{$I STRUCT.INC}

Const
    tilde='~'; (* Added 0.96 b1 as varstr delimiter *)
    {$I lcbbs.pas}
    InTopBar:Boolean=FALSE;
    TopBar:ShortInt=1;     {WFC Menu}
    strlen=160;
    dsaves:integer=0;
    BOXEDTITLE='`#[';
    forceonek:boolean=FALSE;
    sepr2=#3#2+'*'+#3#3;
    ChatActivated:boolean=FALSE;

    logresult:string[25]='';        { Result string used for logging }

    jumpedfbase:integer=0;
    jumpedmbase:integer=0;

    NetDriveCheck:boolean=FALSE;

    dateinfo:string[7]='';
    softwarename:string[16]='';
    softwarefilename:string[8]='';
    softwareinfo:string[12]='';
    softwarerights:string[70]='';
    softwareteam:string[62]='';  (* 96á0 *)

    arrowsvalid : boolean = false;
    BlockAbort:Boolean=FALSE;
    allowabort:boolean=TRUE;      { are aborts allowed?                   }
    echo:boolean=TRUE;            { is text being echoed? (FALSE=use echo chr)}
    KeepCarrier:boolean=FALSE;    { Leave connection intact on hangup?    }
    hangup:boolean=TRUE;          { is user offline now?                  }
    nofile:boolean=TRUE;          { did last pfl() file NOT exist?        }
    onekcr:boolean=TRUE;          { does ONEK prints<CR> upon exit?       }
    onekda:boolean=TRUE;          { does ONEK display the choice?         }
    slogging:boolean=TRUE;        { are we outputting to the SysOp log?   }
    wantout:boolean=TRUE;         { output text locally?                  }
    wcolor:boolean=TRUE;          { in chat: was last key pressed by SysOp? }

    badfpath:boolean=FALSE;       { is the current DL path BAD?           }
    badufpath:boolean=FALSE;      { is the current UL path BAD?           }
    badini:boolean=FALSE;         { was last call to ini/inu value()=0, s<>"0"? }
    bchanged:boolean=FALSE;       { was BRD file changed?                 }
    beepend:boolean=FALSE;        { whether to beep after caller logs off }
    bnp:boolean=FALSE;            { was file base name printed yet?       }
    cfo:boolean=FALSE;            { is chat file open?                    }
    RemoteInput:Boolean=FALSE;
    LocalInput:Boolean=FALSE;
    ch:boolean=FALSE;             { are we in chat mode?                  }
    chatcall:boolean=FALSE;       { is the chat call "noise" on?          }
    checkit:boolean=FALSE;        { }
    contlist:boolean=FALSE;       { continuous message listing mode on?   }
    croff:boolean=FALSE;          { are CRs turned off?                   }
    ctrljoff:boolean=FALSE;       { turn color to #1 after ^Js??          }
    cwindowon:boolean=FALSE;      { is SysOp window ON?                   }
    doneafternext:boolean=FALSE;  { offhook and exit after next logoff?   }
    doneday:boolean=FALSE;        { are we done now? ready to drop to DOS? }
    dosansion:boolean=FALSE;      { output chrs to DOS for ANSI codes?!!? }
    dyny:boolean=FALSE;           { does YN return Yes as default?        }
    enddayf:boolean=FALSE;        { perfrom "endday" after logoff?        }
    fastlogon:boolean=FALSE;      { if a FAST LOGON is requested          }
(**)doorlogon:boolean=FALSE;      { if a DOOR LOGON is requested 96á3     }
    hungup:boolean=FALSE;         { did user drop carrier?                }
    incom:boolean=FALSE;          { accepting input from com?             }
    deletemsgfile:boolean=FALSE;  { Should the ULed (Remote) MSG be deleted? }
    inmsgfileopen:boolean=FALSE;  { are we //U ULing a file into a message? }
    inwfcmenu:boolean=FALSE;      { are we in the WFC menu?               }
    lan:boolean=FALSE;            { was last post/email anonymous/other?  }
    lastcommandgood:boolean=FALSE;{ was last command a REAL command?      }
    lastcommandovr:boolean=FALSE; { override PAUSE? (NO pause?)           }
    lmsg:boolean=FALSE;           { }
    macok:boolean=FALSE;          { are macros OKay right now?            }
    mailread:boolean=FALSE;       { did user delete some e-mail?          }
    localioonly:boolean=FALSE;    { local I/O ONLY?                       }
    packbasesonly:boolean=FALSE;  { pack message bases ONLY?              }
    newmenutoload:boolean=FALSE;  { menu command returns TRUE if new menu to load }
    nightly:boolean=FALSE;        { execute hard-coded nightly event?     }
    nopfile:boolean=FALSE;        { }
    overlayinems:boolean=FALSE;   { is overlay file in EMS memory?        }
    loginlocal:boolean=FALSE;     { Is logging in locally? }
    outcom:boolean=FALSE;         { outputting to com?                    }
    printingfile:boolean=FALSE;   { are we printing a file?               }
    quitafterdone:boolean=FALSE;  { quit after next user logs off?        }
    reading_a_msg:boolean=FALSE;  { is user reading a message?            }
    readingmail:boolean=FALSE;    { reading private mail?                 }
    read_with_mci:boolean=FALSE;  { read message with MCI?                }
    returna:boolean=FALSE;        { return from MiniTerm and answer phone? }
    shutupchatcall:boolean=FALSE; { was chat call "SHUT UP" for this call? }
    smread:boolean=FALSE;         { were "small messages" read? (delete them) }
    trapping:boolean=FALSE;       { are we trapping users text?           }
    useron:boolean=FALSE;         { is there a user on right now?         }
    wantfilename:boolean=FALSE;   { display message filename in scan?     }
    wascriterr:boolean=FALSE;     { critical error during last call?      }
    wasguestuser:boolean=FALSE;   { did a GUEST USER log on?              }
    wasnewuser:boolean=FALSE;     { did a NEW USER log on?                }
    write_msg:boolean=FALSE;      { is user writing a message?            }

    telluserevent:byte=0;     { has user been told about the up-coming event? }
    exiterrors:byte=254;          { ERRORLEVEL for Critical Error exit    }
    exitnormal:byte=255;          { ERRORLEVEL for Normal exit            }

    unlisted_filepoints=5;        { file points for unlisted downloads    }
    global_menufile:string[12]='GLOBAL';

type
    f_initexecswap = function(p:pointer; s:string):boolean;
    f_execwithswap = function(p,c:string):word;
    p_shutdownexecswap = procedure;

    mpttr=^mbasearray;                   {Packed MBases Array Pointer Type}
    mbasearray=array [1..maxboards] of integer; {Packed MBases Array Definition}
    fpttr=^fbasearray;                   {Packed FBases Array Pointer Type}
    fbasearray=array [0..maxuboards] of integer; {Packed FBases Array Definition}
    menupttr=^menuarray;     {95á8}
    menuarray=array[1..200] of commandrec;
Var
    varstr:string; (* 95 beta 19 - globally-usable 'varstr' junk variable *)
    prfabt,prfnext:boolean; (* v96 prfmsg abort,next vars for list aborts *)
    initexecswap2:f_initexecswap;  { Swap initialization callback }
    execwithswap2:f_execwithswap;  { Program launch callback }
    shutdownexecswap2:p_shutdownexecswap;  { Swap cleanup callback }
    menubar, totalmenubars : byte;  { Menu bar entries, Number of menu bars }
    ChangedLights, SavCaps, SavNum, SavScroll:Boolean;  { Keyboard indicators modified, Saved caps, Saved num, Saved scroll }
    ShellWindow:WindowRec;  { Saved text window }
    Key_Status_Bits : word absolute $0040:$0017;  { BIOS keyboard status }

    GraphPos, LastGraphPos, GraphInc:Real; {* Bar Graph Values *}

    UserF:file of userrec;        { USER.LST                              }
    bf:file of boardrec;          { BOARDS.DAT                            }
    xf:file of protrec;           { PROTOCOL.DAT                          }
    ulf:file of ulrec;            { UPLOADS.DAT                           }
    ulff:file of ulfrec;          { *.DIR                                 }
    smf:file of smr;              { SHORTMSG.DAT                          }
    verbf:file of verbrec;        { VERBOSE.DAT                           }
    MsgIdxF,                      { *.IDX                                 }
    MsgTxtF:File;                 { *.MTX                                 }
    rumorf:file of rumorrec;      { RUMORS.LST                            }
    rumor:rumorrec;               { GLOBAL Record for Rumors              }

    LastCall:LastCallRec;  { Record for last call }
    LastCallF:File of LastCallRec;  { File of last call records }
    OnLine:OnLineRec;  { Caller online status }
    OnLineF:File of OnLineRec;  { File of on line records }

    ChatF:Text;  { Working text stream }

    OkScrollBack,                 { Should I add to the scrollback Buffer }
    beforeview: boolean;  { Scrollback display state }
    myscrolly,oldlil:byte;  { Scrollback row, Saved lil }

    sysopf,                       { SYSOP.LOG                             }
    sysopf1,                      { SLOGxxxx.LOG                          }
    trapfile,                     { TRAP*.MSG                             }
    cf:text;                      { CHAT*.MSG                             }

    systat:systatrec;             { configuration information             }
    (*fstring:fstringrec;*)           { string configuration                  }
    modemr:modemrec;              { modem configuration                   }
    ModemF:File of ModemRec;  { File of modem records }
    Network:NetworkRec;           { Default Network Info }

    { Conference Configuration }
    fileconf:integer;             { Current File Conference 0-MAXBOARDS }
    msgconf :integer;             { Current Message Conference 0-MAXUBOARDS }
    fconfpk :fpttr;               { File Base Packing Pointer - Array }
    mconfpk :mpttr;               { Message Base Packing Pointer - Array }

    thisuser:userrec;             { user's account records                }
    macros:macrorec;              { user's macros, if any                 }
    zscanm:mbasescan;             { User's Message Base Zscan For The Current Base }
    zscanf:fbasescan;             { User's File Base Zscan For The Current Base }

    { BRD files }
    Msg_Total,
    Msg_On: LongInt;               { current message being read            }

    { EVENTS }
    events:array[0..10] of ^eventrec;  { Scheduled event entries }
    numevents:integer;            { # of events                           }

    { PROTOCOLS }
    protocol:protrec;             { protocol in memory                    }
    numprotocols:integer;         { # of protocols                        }

    AacsSystatPCR:boolean;        {Used to avoid Stack Overflow w/aacs function}

    { FILE BASES }
    memuboard,tempuboard:ulrec;   { uboard in memory, temporary uboard    }
    readuboard,
    maxulb,                       { REAL BASE NUMBER for the LAST board in
                                     The Conference                       }
    maxfboard,                    { Amount of bases in the CONFERENCE     }
    fileboard:integer;            { file base user is in                  }
    command_checkstr:string[30];  { Command under inspection }

    { MESSAGE BASES }
    memboard:boardrec;            { board in memory                       }
    readboard,
    maxboard,                     { REAL NUMBER for last board in the
                                     Conference                           }
    numboards,                    { Amount of bases in the CONFERENCE     }
    board:integer;                { message base user is in               }

    CurrentSystem:Integer;        { System 1/System 2/Etc }

    connectspd,                   { connect baud returned by MODEM res-code}
    spd:string[6];                { current modem speed, "KB" for local    }
    spdarq:boolean;               { whether modem connected with ARQ       }

(*****************************************************************************)

    HiMsg:LongInt;  { Highest message number }

    LastPrompt,
    buf:string[255];              { macro buffer                          }

   Ver:string[5];                 { Version }
   RegSystemName,
   RegSysOpName:String[30];  { Registered operator name }
   NodeNumber,                    { Node Number }
   RegNodes:Integer;  { Registered node count }
   VerStatus:string[3];           { RRelease/áBeta/àAlpha/âGamma/äSigma }

    chatr,                        { last chat reason                      }
    cmdlist,                      { list of cmds on current menu          }
    ll,                           { "last-line" string for word-wrapping  }
    Start_Dir:String;             { directory BBS was executed from       }


    tim,                          { time last keystroke entered           }
    timeon:datetimerec;           { time user logged on                   }

    choptime,                     { time to chop off for system events    }
    extratime,                    { extra time - given by F7/F8, etc      }
    freetime,                     { free time                             }
    oltime:real;  { Time online }

    answerbaud,                   { baud rate to answer the phone at      }
    exteventtime,                 { # minutes before external event       }
    maxheapspace:longint;         { max heap space available              }

    chatt,                        { number chat attempts made by user     }
    etoday,                       { E-mail sent by user this call         }
    lastprot,                     { last protocol #                       }
    ldate,                        { last daynum()                         }
    lil,                          { lines on screen since last pausescr() }
    mread,                        { # public messages has read this call  }
    pap,                          { characters on this line so far        }
    ptoday,                       { posts made by user this call          }
    realdsl,                      { real DSL level of user                }
    realsl,                       { real SL level of user (for F9)        }
    usernum:integer;              { user's user number                    }
 
    bread,                        { board loaded, or -1 for e-mail        }
    bwant:integer;  { Requested message board }

    chelplevel,                   { current help level                    }
    curco,                        { current ANSI color                    }
    elevel,                       { ERRORLEVEL to exit with               }
    tshuttlelogon:byte;           { type of special Shuttle Logon command }
    validlogin:boolean;  { Logon accepted }

    timeallow,                    { time allowance }
    callallow,                    { call allowance }
    dlratio,                      { # ULs/# DLs ratios }
    dlkratio,                     { DLk/ULk ratios }
    postratio,                    { post/call ratios }
    fpcomp:secrange;              { file point compensation }

    LogPath,
    WorkPath:String;  { Working directory }
    first_time:boolean;           { first time loading a menu?            }
    menustack:array[1..8] of string[12]; { menu stack                     }
    menus,
    menustackptr:integer;         { menu stack pointer                    }
    last_menu,                    { last menu loaded                      }
    curmenu:string;               { current menu loaded                   }
    menur:menurec;                { menu information                      }
    cmdr:menupttr;               { command information    95á8           }
    noc:integer;                  { # of commands on menu                 }

    fqarea,mqarea,rumorview,emailview,msgview:boolean;  { Area selection, Display preferences }
                                  { file/message quick area changes       }
    rumorviewstring:string[50];  { Rumor display template }

    doitt:boolean;  { Operation requested }
    newdate:string[8];            { NewScan pointer date                  }
    lrn:integer;                  { last record # for recno/nrecno        }
    lfn:string;                     { last filename for recno/nrecno        }

    batchtime:real;               { }
    numbatchfiles:integer;        { # files in DL batch queue             }
    batch:array[1..20] of record  { Batch transfer support }
      fn:string[65];  { File name }
      section:integer;  { File area number }
      pts:integer;  { File credits }
      blks:longint;  { Block count }
      tt:real;  { Transfer time }
    end;

    numubatchfiles:integer;       { # files in UL batch queue }
    ubatch:array[1..maxubatchfiles] of record  { Pending uploads }
      fn:string[12];  { File name }
      section:integer;  { File area number }
      description:string[65];  { Descriptive text }
      DiskNumbers:Array[1..2] of byte;  { File volume labels }
      FileInfo:string[6];  { File description data }
      CrackGroup:string[8];  { Group attribution }
      fileto:integer;  { Intended recipient }
      vr:byte;  { Extended description reference }
    end;
    ubatchv:array[1..maxubatchfiles] of ^verbrec;  { Extended upload descriptions }
    hiubatchv:integer;  { Upper upload queue index }

function confacs(confnum:integer; s:string):boolean;
function checkzscanf(I:integer):boolean;
function checkzscanm(i:integer):boolean;
Function  CapsOn: Boolean;
Function  NumOn: Boolean;
Function  ScrollOn: Boolean;
Procedure Set_Caps(On : boolean);
Procedure Set_Num(On : boolean);
Procedure Set_Scroll(On : boolean);
Procedure SetKeys(Num,Caps,Scroll:Boolean);
Procedure SetAttr(Var ModifyAttr:Word; Position:Word; On:Boolean);
Function AttrOn(TestAttr:Word; Position:Word) : Boolean;
Function Registered(ShowStats : Boolean) : Boolean;
Procedure EnterRegCode;
Procedure ClrE;
procedure RemoteXY(x,y:byte);
procedure movexy(x,y:byte);
function lenn(s:string):integer;
procedure loaduboard(i:integer);
procedure loadboard(i:integer);
Procedure PrintStr(WorkStr:String; AbortCheck,Filter:Boolean; Var Abort,Next:Boolean);
Procedure SPrompt(InStr:String);
Procedure SPrint(InStr:String);
procedure tc(n:integer);
function mso:boolean;
function fso:boolean;
function cso:boolean;
function so:boolean;
function timer:real;
function fbaseac(bnb:integer):boolean;
function mbaseac(var nb:integer):boolean;
procedure changefileboard(b:integer);
procedure changeboard(b:integer);
function realmbase(bb:integer):integer; {Convert Real Base # to Pack Base #}
function realfbase(fb:integer):integer;  {Convert Real Base # to Pack Base # }
function freek(d:integer):longint;    (* See disk space *)
function nma:integer;
Procedure MoveLeft(Spaces:Byte);
function okansi:boolean;
function okavatar:boolean;
procedure cline(var s:string; dd:string);
function nsl:real;
function ageuser(bday:string):integer;     (* returns age of user by birthdate *)
function allcaps(s:string):string;    (* returns a COMPLETELY capitalized string *)
function caps(s:string):string;                (* returns a capitalized string.. *)
procedure remove_port;
procedure iport;
function getwindysize(wind:integer):integer;
procedure commandline(s:string);
procedure sclearwindow;
procedure schangewindow(needcreate:boolean; newwind:integer);
function ccinkey1:char;
function cinkey1:char;
procedure gameport;
procedure sendcom1(c:char);
function recom1(var c:char):boolean;
procedure term_ready(ready_status:boolean);
procedure checkhangup;
function cinkey:char;
function intime(tim:real; tim1,tim2:integer):boolean;
                                              (* check whether in time range *)

Function MsgNameMatch(TestName, Name1, Name2: String): Boolean;
Procedure Search4User(nn:string;var usrnum:integer);
Function ValidUser(CheckUserName: UserNameStr): UserNameStr;
Procedure SetGraph(Range:Integer); {* Bar Graph Init *}
Procedure IncrementGraph;
Procedure FillGraph;

Procedure LoadLimits;   {* Loadup Values from LIMITS.CTL  *}
Function GetTextFileName(Fn:String):String;
Procedure ClearNodeFiles(Handle,Status:String);
Procedure NodeUpDate(StatusStr:String);
Procedure ReplaceCode(InCode,InStr:String; InLen:Byte; Var Work:String);
Function Rumor_Randomize:string;
Function Justify_L(InStr:String;InLen:Real):String;
Function Justify_LR(InStr:String):String;
Function NoDoubleSpaces(InStr:String):String;
Function StripSpaces(Stripped: String): String;
Function StripExtraSpaces(Stripped: String): String;
function sysop1:boolean;
function checkpw:boolean;
function sysop:boolean;
Function StripColor(InStr:String):String;
procedure sl1(s:string);
procedure sysoplog(s:string);
function tch(s:string):string;
function time:string;
Function HourMinTime:string;
function date:string;
function bytevalue(s:string):byte;
function value(s:string):longint;
function cstr(i:longint):string;
function nam:string;
Procedure ShellDos(Prog:String; Var ShellResult:Integer);
procedure sysopshell(takeuser:boolean);
procedure readinzscanm;    {Reads In data <BOARDFNAME>.SCN For This User}
procedure savezscanm;      {Writes to <BOARDFNAME>.SCN For This User}
procedure readinzscanf;    {Reads In Data <FBOARDFNAME>.SCN for this User}
procedure savezscanf;      {Writes To <FBOARDFNAME>.SCN For This User}
procedure redrawforansi;
function leapyear(yr:integer):boolean;
function days(mo,yr:integer):integer;
function daycount(mo,yr:integer):integer;
function daynum(dt:string):integer;
function dat:string;
procedure doeventstuff;
procedure getkey(var c:char);
procedure pr1(s:string);
procedure pr(s:string);
procedure sde; {* restore curco colors (DOS and tc) loc. after local *}
procedure sdc;
procedure stsc;
procedure setc(c:byte);
procedure cl(c:integer);
procedure prompt(s:string);
function sqoutsp(s:string):string;
function exdrv(s:string):byte;
function mln(s:string; l:integer):string;
function mlnnomci(s:string; l:integer):string;
function mrn(s:string; l:integer):string;
function mn(i,l:longint):string;
procedure pausescr;
procedure print(s:string);
function ins(max:integer;line:string):string;
Function ExtraSpace(Line:String; Max:Integer) : String;
procedure nl;
procedure prt(s:string);
procedure ynq(s:string);
procedure mpl(c:integer);
Function PipeCode(InCode:String):Boolean;
Procedure DoPipeCode(InVal:Integer);
procedure tleft;
procedure prestrict(u:userrec);
procedure topscr;
procedure readinmacros;
procedure saveuf;
procedure loadurec(var u:userrec; i:integer);
procedure saveurec(u:userrec; i:integer);
function empty:boolean;
function inkey:char;
procedure removequestion(user:userrec);
procedure outkey(c:char);
function checkeventday(i:integer; t:real):boolean;
function checkpreeventtime(i:integer; t:real):boolean;
function checkeventtime(i:integer; t:real):boolean;
function checkeventnode(i:integer; nodes:word):boolean;    {95á10}
function checkevents(t:real):integer;
procedure dm(i:string; var c:char);
procedure cls;
procedure wait(b:boolean);
function togac(c:char;var u:userrec):boolean;
procedure swac(var u:userrec; r:uflags);
function tacch(c:char):uflags;
procedure acch(c:char; var u:userrec);
procedure lcmds(len,c:byte; c1,c2:string);
procedure autovalidate(var u:userrec; un:integer);
procedure rsm;
procedure inittrapfile;
procedure chatfile(b:boolean);
function aonoff(b:boolean; s1,s2:string):string;
function onoff(b:boolean):string;
function syn(b:boolean):string;
procedure pyn(b:boolean);
function yn:boolean;
function pynq(s:string):boolean;
procedure inu(var i:integer);
procedure ini(var i:byte);
procedure inputwn1(var v:string; l:integer; flags:string; var changed:boolean);
procedure inputwn(var v:string; l:integer; var changed:boolean);
procedure inputwnwc(var v:string; l:integer; var changed:boolean);
procedure inputmain(var s:string; ml:integer; flags:string);
procedure inputwc(var s:string; ml:integer);
procedure input(var s:string; ml:integer);
procedure inputl(var s:string; ml:integer);
procedure inputcaps(var s:string; ml:integer);
procedure onek(var c:char; ch:string);
procedure local_input1(var i:string; ml:integer; tf:boolean);
procedure local_input(var i:string; ml:integer);
procedure local_inputl(var i:string; ml:integer);
procedure local_onek(var c:char; ch:string);
function centre(s:string):string;
procedure wkey(var abort,next:boolean);
function ctim(rl:real):string;
function tlef:string;
Procedure PrintAcr(s:string; Var Abort,Next:Boolean);
function longtim(dt:datetimerec):string;
function dt2r(dt:datetimerec):real;
procedure r2dt(r:real; var dt:datetimerec);
procedure timediff(var dt:datetimerec; dt1,dt2:datetimerec);
procedure getdatetime(var dt:datetimerec);
function cstrl(li:longint):string;
function cstrr(rl:real; base:integer):string;
procedure savesystat;  (* save systat *)
procedure pfl(fn:string; var abort,next:boolean; cr:boolean);
procedure printfile(fn:string);
function exist(fn:string):boolean;
procedure printf(fn:string);
procedure mmkey(var s:string);

Procedure TxModem(OutStr:String);
procedure com_flush_rx;
function com_carrier:boolean;
function com_rx_empty:boolean;
procedure com_set_speed(speed:word);

procedure chat;
procedure skey(c:char);
procedure showudstats;
procedure skey1(c:char);
function aacs1(u:userrec; un:integer; s:string):boolean;
function aacs(s:string):boolean;

procedure DisableInterrupts;
procedure EnableInterrupts;


{Fastwrite, bypass all color stuff}
procedure fastwrite(s:string);

{Two GET KEY functions}
function gimmekey(var where:boolean) : char;
function gimmekey2(var where:boolean) : char;

{Rick's Cosmetic stuff}
procedure bars(stg:string);
procedure lsdbars(stg:string);
procedure writetop(i:string);
procedure writebox(i:string);
procedure writebottom;

{MSG File Handling Procedures}
procedure getvar(var varstr,thevar:string);
procedure procstr(rawstr:string; var varstr,newstr:string);
function  prfmsg1(msgfilnam,which:string; varstr:string):boolean;
function  getmsg1(msgfilnam,which:string; varstr:string):string;
procedure prfmsg(which:string; varstr:string);
function  prfmsga(which:string; varstr:string):boolean;
function  getmsg(which:string; varstr:string):string;

implementation

uses common1, common2, common3;

(*****************************************************************************\
 **
 **  These routines have been placed in the overlay to decrease the
 **  in-memory size of the BBS.  Routines that are used frequently, and are
 **  HIGHLY related to the overall speed of the BBS, have been kept out
 **  of the overlay file, and remain in memory at all times.
 **
\*****************************************************************************)
{ Check the supplied password. }
function checkpw:boolean; begin checkpw:=common1.checkpw; end;
{ Process a chat line. }
procedure cline(var s:string; dd:string); begin common1.cline(s,dd); end;
{ Pause output until the caller responds. }
procedure pausescr; begin common1.pausescr; end;
{ Show or erase the wait prompt. }
procedure wait(b:boolean); begin common1.wait(b); end;
{ Prepare the session capture file. }
procedure inittrapfile; begin common1.inittrapfile; end;
{ Control logging of chat text. }
procedure chatfile(b:boolean); begin common1.chatfile(b); end;
{ Read a line from the local console. }
procedure local_input1(var i:string; ml:integer; tf:boolean);
          begin common1.local_input1(i,ml,tf); end;
{ Read a line from the local console. }
procedure local_input(var i:string; ml:integer);
          begin common1.local_input(i,ml); end;
{ Read a line from the local console. }
procedure local_inputl(var i:string; ml:integer);
          begin common1.local_inputl(i,ml); end;
{ Read one of the permitted local keys. }
procedure local_onek(var c:char; ch:string);
          begin common1.local_onek(c,ch); end;
{ Poll for a pending input character. }
function chinkey:char; begin chinkey:=common1.chinkey; end;
{ Read a chat line. }
procedure inli1(var s:string); begin common1.inli1(s); end;
{ Run the interactive chat loop. }
procedure chat; begin common1.chat; end;
{ Open a DOS shell for the sysop. }
procedure sysopshell(takeuser:boolean);
          begin common1.SysOpShell(takeuser); end;
{ Run a batch command. }
procedure globat(i:integer); begin common1.globat(i); end;
{ Exit with a DOS error level. }
procedure exiterrorlevel; begin common1.exiterrorlevel; end;
{ Display operator functions. }
procedure showsysfunc; begin common1.showsysfunc; end;
{ Load message scan choices. }
procedure readinzscanm; begin common1.readinzscanm; end;
{ Save message scan choices. }
procedure savezscanm; begin common1.savezscanm; end;
{ Load file scan choices. }
procedure readinzscanf; begin common1.readinzscanf; end;
{ Save file scan choices. }
procedure savezscanf; begin common1.savezscanf; end;
{ Repaint the console for ANSI mode. }
procedure redrawforansi; begin common1.redrawforansi; end;

{ Show upload and download totals. }
procedure showudstats; begin common2.showudstats; end;
{ Process local sysop hotkeys. }
procedure skey1(c:char); begin common2.skey1(c); end;
{ Save system statistics. }
procedure savesystat; begin common2.savesystat; end;
{ Shut down the serial port handler. }
procedure remove_port; begin common2.remove_port; end;
{ Initialize the communications port. }
procedure iport; begin common2.iport; end;
{procedure initthething; begin common2.initthething; end;}
{ Prepare port handling for a game. }
procedure gameport; begin common2.gameport; end;
{ Send one character to the port. }
procedure sendcom1(c:char); begin common2.sendcom1(c); end;
{ Read one character from the port. }
function recom1(var c:char):boolean; begin recom1:=common2.recom1(c); end;
{ Test terminal readiness. }
procedure term_ready(ready_status:boolean); begin common2.term_ready(ready_status); end;
{ Determine the window height. }
function getwindysize(wind:integer):integer; begin getwindysize:=common2.getwindysize(wind); end;
{ Display the command line. }
procedure commandline(s:string); begin common2.commandline(s); end;
{ Clear the status window. }
procedure sclearwindow; begin common2.sclearwindow; end;
{ Switch the active status window. }
procedure schangewindow(needcreate:boolean; newwind:integer);
  begin common2.schangewindow(needcreate,newwind); end;
{ Refresh the top status panel. }
procedure topscr; begin common2.topscr; end;
{ Check the remaining session time. }
procedure tleft; begin common2.tleft; end;
{ Load caller macros. }
procedure readinmacros; begin common2.readinmacros; end;
{ Save the user file. }
procedure saveuf; begin common2.saveuf; end;

{ Read an integer and flag invalid input. }
procedure inu(var i:integer); begin common3.inu(i); end;
{ Read a byte value and flag invalid input. }
procedure ini(var i:byte); begin common3.ini(i); end;
{ Edit a field and report whether it changed. }
procedure inputwn1(var v:string; l:integer; flags:string; var changed:boolean);
  begin common3.inputwn1(v,l,flags,changed); end;
{ Edit a field and report whether it changed. }
procedure inputwn(var v:string; l:integer; var changed:boolean);
  begin common3.inputwn(v,l,changed); end;
{ Edit a field and report whether it changed. }
procedure inputwnwc(var v:string; l:integer; var changed:boolean);
  begin common3.inputwnwc(v,l,changed); end;
{ Handle keystrokes and echo for a line of input. }
procedure inputmain(var s:string; ml:integer; flags:string);
  begin common3.inputmain(s,ml,flags); end;
{ Read a length-limited input field. }
procedure inputwc(var s:string; ml:integer); begin common3.inputwc(s,ml); end;
{ Read a length-limited input field. }
procedure input(var s:string; ml:integer); begin common3.input(s,ml); end;
{ Read a length-limited input field. }
procedure inputl(var s:string; ml:integer); begin common3.inputl(s,ml); end;
{ Read a field with capitalization handling. }
procedure inputcaps(var s:string; ml:integer);
  begin common3.inputcaps(s,ml); end;
{ Read a menu key. }
procedure mmkey(var s:string); begin common3.mmkey(s); end;

{ Send data to the modem. }
procedure txmodem(outstr:string);
var i:integer;
begin
  for i:=1 to length(outstr) do begin
    tmpcom.com_tx(outstr[i]);
    delay(20);
  end;
end;

{ Discard queued serial input. }
procedure com_flush_rx; begin tmpcom.com_flush_rx; end;
{ Test the modem carrier signal. }
function com_carrier:boolean; begin com_carrier:=tmpcom.com_carrier; end;
{ Test whether the receive queue is empty. }
function com_rx_empty:boolean; begin com_rx_empty:=tmpcom.com_rx_empty; end;
{ Set the serial line speed. }
procedure com_set_speed(speed:word); begin tmpcom.com_set_speed(speed); end;
(*****************************************************************************)

{ Compare message and caller names. }
function msgnamematch(testname, name1, name2: string):boolean;
begin
  testname := allcaps(testname); name1 := allcaps(name1); name2 := allcaps(name2);
  if (testname = name1) or (testname = name2) Then msgnamematch := TRUE
  else msgnamematch := FALSE;
end;

{ Look up a caller in the user file. }
Procedure Search4User(nn:string;var usrnum:integer);
Var usertmp:userrec;  { Caller account }
    cnt,gg:integer;  { Number of entries, File position }
    c:char;
    ufo,done:boolean;  { User file was open, Loop exit flag }
begin
  usrnum:=value(nn);
  {$I-} RESET(USERF); {$I+}
  if (nn='SYSOP') then nn:='0';
  if (usrnum>0) then begin
    if (usrnum>filesize(UserF)-1) then begin
     usrnum:=0;
    end else begin
      seek(UserF,usrnum);
      read(UserF,usertmp);
    end;
  end else
    if (nn<>'') then begin
      done:=FALSE;
      gg:=0;
      while ((gg<filesize(UserF)-1) and (not done)) do begin
        inc(gg);
        seek(UserF,gg); read(UserF,usertmp);
        if (pos(allcaps(nn),allcaps(usertmp.name))<>0) then
          if (allcaps(usertmp.name)=allcaps(nn)) then
            usrnum:=gg
          else begin
            varstr:=copy(usertmp.name,1,31);
            prfmsg('COMSRCM',varstr);
            forceonek:=TRUE;
            onekcr:=TRUE;
            onek(c,'QYN'^M);
            done:=TRUE;
            case c of
              'Q':usrnum:=0;
              'Y':usrnum:=gg;
            else
                  done:=FALSE;
            end;
          end;
      end;
    end;
  close(UserF);
end;


{ Check whether an account is valid. }
function validuser(checkusername:usernamestr):usernamestr;
var usercount : integer;  { Number of accounts }
    user      : userrec;  { Caller account }
    bad,
    done      : boolean;  { Loop exit flag }

begin
  usercount := 0; done := FALSE; validuser := ''; bad:=TRUE;
  if checkusername = '' then exit;
  if allcaps(checkusername) = 'SYSOP' then checkusername := systat.sysopname;

  reset(userf);
  if ((value(checkusername) > 0) and (value(checkusername) < systat.numusers)) then begin
      seek(userf,value(checkusername));
      read(userf,user);
      validuser:=user.name;
      bad:=FALSE;
  end else begin
    repeat
      Inc(usercount);
      seek(userf, usercount);
      read(userf, user);

      if msgnamematch(checkusername, user.name, user.realname) then begin
        if user.lockedout then done := TRUE
        else if not user.deleted then begin
          done := TRUE;

      {* Resets to EXACT capitilization as in User Entry *}

          if allcaps(checkusername) = allcaps(user.name) then validuser := user.name
          else if allcaps(checkusername) = allcaps(user.realname) then validuser := user.realname;
        end;
      end;
      if done then bad:=FALSE;
    until done or (usercount = filesize(userf)-1);
  end;
  close(userf);
  if (bad) then begin
    Search4User(checkusername,usercount);
    if usercount<>0 then begin
      reset(userf); seek(userf,usercount); read(userf,user);
      validuser:=user.name;
    end else validuser:='';
  end;
end;

{ Remove a question entry. }
procedure removequestion(user:userrec);
var vdata,vdata2:file of nvote;  { File of nvote records }
    vd:nvote;  { Vote data }
    I,J : integer;
    fil:file;  { Stream for systat.SYSTEMpath }
begin
  I :=1;
  assign(vdata,systat.systempath+'NUV.DAT');
  assign(vdata2,systat.systempath+'nuvtmp.dat');
  {$I-} reset(vdata); {$I+}
  if ioresult=0 then begin
    rewrite(vdata2);
    while not EOF(vdata) do begin
      read(vdata,vd);
      if vd.who=user.name then begin
        fillchar(vd,sizeof(vd),#00);
        vd.who:='<< No User >>';  vd.whonum:=0;
        vd.numa:=0;
        if EXIST(SYSTAT.SYSTEMPATH+'COMENT'+CSTR(i)+'.DAT') then begin
          assign(fil,systat.SYSTEMpath+'coment'+cstr(i)+'.DAT');
          erase(fil);
        end;
      end;
      write(vdata2,vd);
      inc(I);
    end;
    close(vdata);
    close(vdata2);
    erase(vdata);
    rename(vdata2,systat.systempath+'NUV.DAT');
  end;
end;

 { Set up the graph display. }
 procedure setgraph(range:integer);
 var i:integer; comgrpa:string;  { Result of getmsg }
 begin
   graphpos:=0; lastgraphpos:=0;
   if range>0 then graphinc:=29 / range else graphinc:=29;
   setc(25); comgrpa:=getmsg('COMGRPA','');
   for i:=1 to 29 do sprompt(comgrpa);
   for i:=1 to 29 do sprompt(^H);
 End;

 { Advance the graph indicator. }
 procedure incrementgraph;
 var i:integer; comgrpf:string;  { Result of getmsg }
 begin
   cl(3);
   graphpos:=graphpos+graphinc;
   if trunc(graphpos)>trunc(lastgraphpos) then begin
     if trunc(graphpos)>29 then graphpos:=29;
     comgrpf:=getmsg('COMGRPF','');
     for i:=trunc(lastgraphpos)+1 to trunc(graphpos) do sprompt(comgrpf);
     lastgraphpos:=graphpos;
   end;
 end;

 { Fill the graph display. }
 procedure fillgraph;
 var i:integer; comgrpf:string;  { Result of getmsg }
 begin
   cl(3); comgrpf:=getmsg('COMGRPF','');
   for i:=trunc(lastgraphpos)+1 to 29 do sprompt(comgrpf);
 end;


 { Read account limits. }
 procedure loadlimits;   {* Loadup Values from LIMITS.CTL  *}
 var
  limitsfile:text;  { Stream for systat.systempath }
  whichlimit,i:integer;  { Loop index }
  limit:string;  { Configured limit }
  lastseclevel:byte;  { Previous access level }

 begin
   for i:=0 to 255 do timeallow[i]:=10;
   for i:=0 to 255 do callallow[i]:=1;
   for i:=0 to 255 do dlratio[i]:=0;
   for i:=0 to 255 do dlkratio[i]:=0;
   for i:=0 to 255 do postratio[i]:=0;
   for i:=0 to 255 do fpcomp[i]:=0;

   assign(limitsfile,systat.systempath+'LIMITS.CTL');
   {$I-} reset(limitsfile); {$I+}
   if (IOResult=0) then begin
     while not eof(limitsfile) do begin
       readln(limitsfile,limit);
       if pos(';',limit)>0 then limit:=copy(limit,1,pos(';',limit)-1);
       limit:=nodoublespaces(limit);
       limit:=justify_lr(limit);
       if limit<>'' then begin
         lastseclevel:=value(limit);
         for whichlimit:=1 to 6 do begin
           delete(limit,1,length(cstr(value(limit)))+1);
           for i:=lastseclevel to 255 do
             case whichlimit of
               1:timeallow[i]:=value(limit);
               2:callallow[i]:=value(limit);
               3:dlratio[i]:=value(limit);
               4:dlkratio[i]:=value(limit);
               5:postratio[i]:=value(limit);
               6:fpcomp[i]:=value(limit);
             end;
         end;
       end;
     end;
     close(limitsfile);
   end;
 end;

{ Resolve a text file name. }
function gettextfilename(fn:string):string;
var
 ffn,ps,ns,es,s:string;  { Argument to fexpand, Argument to exist }
 i,j:integer;
 year,month,day,dayofweek:word;  { Calendar fields }

begin
  gettextfilename:='';
  fn:=allcaps(fn);
  fn:=sqoutsp(fn);
  if (fn='') then exit;
  if (pos('\',fn)<>0) then j:=1
  else begin
    j:=2;
    fsplit(fexpand(fn),ps,ns,es);
    if (not exist(systat.TextPath+ns+'.*')) then
      if (not exist(systat.SystemPath+ns+'.*')) then Exit;
  end;
  for i:=1 to j do begin
    ffn:=fn;
    if ((pos('\',fn)=0) and (pos(':',fn)=0)) then
      case i of
        1:ffn:=systat.TextPath+ffn;
        2:ffn:=systat.SystemPath+ffn;
      end;
    ffn:=fexpand(ffn);
    if (pos('.',fn)<>0) then fn:=(ffn)
    else begin
      if ((okansi or okavatar)) and (exist(ffn+'.ANS')) then fn:=(ffn+'.ANS')
      else if (exist(ffn+'.msg')) then fn:=(ffn+'.msg')
      else fn:='';
    end;
  end;

  s:=fn;
  if (copy(fn,length(fn)-3,4)='.ANS') then begin
    if (exist(copy(fn,1,length(fn)-4)+'.AN1')) then
      repeat
        i:=random(10);
        if (i=0) then
          fn:=copy(fn,1,length(fn)-4)+'.ANS'
        else
          fn:=copy(fn,1,length(fn)-4)+'.AN'+cstr(i);
      until (exist(fn));

    getdate(year,month,day,dayofweek);
    s:=fn; s[length(s)-1]:=chr(dayofweek+48);
    if (exist(s)) then fn:=s;
  end;

  gettextfilename:=fn;
end;

{ Clear temporary node files. }
procedure clearnodefiles(handle,status:string);
begin
  if nodenumber<0 then exit;

  assign(chatf,getenv('REV')+'\CHAT.'+cstr(nodenumber));
  {$I-} Reset(ChatF); {$I+}
  if IOResult=0 then begin close(chatf); erase(chatf); end;

  assign(onlinef,getenv('REV')+'\USERON.'+cstr(nodenumber));
  if IOResult=0 then begin
    rewrite(onlinef);
    online.handle:=handle;
    online.status:=status;
    write(onlinef,online);
    close(onlinef);
  end;
end;


{ Refresh node information. }
procedure nodeupdate(statusstr:string);
begin
  if nodenumber<0 then exit;

  if not systat.multiline then exit;
  assign(onlinef,getenv('REV')+'\USERON.'+cstr(nodenumber));
  {$I-} rewrite(onlinef); {$I+}
  if IOResult=0 then begin
    online.handle:=thisuser.name;
    online.status:=statusstr;
    write(onlinef,online);
    close(onlinef);
  end;
end;

{ Substitute a display code. }
procedure replacecode(incode,instr:string; inlen:byte; var work:string);
begin
  incode:=allcaps(incode);
  while pos(incode,allcaps(work))<>0 do begin
    insert(instr+ins(inlen,instr),work,pos(incode,allcaps(work)));
    delete(work,pos(incode,allcaps(work)),3);
  end;
end;

{ Select a rumor at random. }
function rumor_randomize:string;  (* MAKE THIS CONFIGURABLE *)
var
 rumornum:integer;  { Rumor index }

 { Clean up on program exit. }
 procedure exitproc;     {Error reading file/None found}
 begin
   if (menur.emulation>=20) and (menur.emulation<=29) then
     rumor_randomize:='Press "R" to make a Rumor!'
   else
     rumor_randomize:='No Rumors Exist!  Go make one!';
   if filerec(rumorf).mode<>fmclosed then close(rumorf);
 end;

begin
  assign(rumorf, systat.systempath+'RUMORS.LST');
  {$I-} reset(rumorf); {$I-}
  if IOResult<>0 then exitproc
    else if filesize(rumorf)<1 then exitproc
      else begin
	repeat
	  randomize;
	  rumornum:=random(filesize(rumorf)+1);
	until rumornum>0;
	dec(rumornum);
	seek(rumorf,rumornum);
	read(rumorf,rumor);
	rumor_randomize:=rumor.rumor;
	close(rumorf);
      end;
end;

 { Read Caps Lock state. }
 function capson:boolean;
 {}
 var capsonw:word;  { Result of swap }
 begin
     capsonw := swap(key_status_bits);
     capson := (capsonw and $4000) <> 0;
 end;

 { Read Num Lock state. }
 function numon:boolean;
 {}
 var numonw:word;  { Result of swap }
 begin
     numonw := swap(key_status_bits);
     numon := (numonw and $2000) <> 0;
 end;

 { Read Scroll Lock state. }
 function scrollon:boolean;
 {}
 var scrollonw:word;  { Result of swap }
 begin
     scrollonw := swap(key_status_bits);
     scrollon := (scrollonw and $1000) <> 0;
 end;

 { Change Caps Lock state. }
 procedure set_caps(on:boolean);
 {}
 begin
   if on then
     key_status_bits := (key_status_bits or $40)
   else
     key_status_bits := (key_status_bits and $BF);
 end;

 { Change Num Lock state. }
 procedure set_num(on:boolean);
 {}
 begin
   if on then
     key_status_bits := (key_status_bits or $20)
   else
     key_status_bits := (key_status_bits and $DF);
 end;

 { Change Scroll Lock state. }
 procedure set_scroll(on:boolean);
 {}
 begin
   if on then
     key_status_bits := (key_status_bits or $10)
   else
     key_status_bits := (key_status_bits and $EF);
 end;

 { Set keyboard lock flags. }
 procedure setkeys(num,caps,scroll:boolean);
 begin
   set_caps(caps);
   set_num(num);
   set_scroll(scroll);
 end;

{ Update a message attribute. }
procedure setattr(var modifyattr:word; position:word; on:boolean);
var w : word;
Begin
  w := $01;
  w := w Shl Position;
  if on then modifyattr := modifyattr or w
  else begin
    w := w XOr $FF;
    modifyattr := modifyattr and w;
  end;
End;

{ Test the selected attribute. }
function attron(testattr:word; position:word):boolean;
var w : word;
Begin
  w := $01;
  w := w Shl Position;
  attron := (w and testattr) > 0;
End;


{$I REGCODE}

{ Check registration status. }
function registered(showstats:boolean):boolean; (* THIS SHOULD STAY HARDCODED *)
var nodetest : integer;  { Loop index }
    isreg    : boolean;  { Registration status }
    b        : byte;
    tempinfo,
    tempinfo1: string;
begin
  isreg := FALSE;
  regnodes:=0;

  for nodetest:=0 to 9 do begin
    if findregcode(systat.bbsname,systat.sysopname,nodetest) = systat.regcode then begin
      regnodes:=nodetest;
      isreg:=TRUE;
    end;
  end;
  registered:=isreg;

  if isreg then begin
    if not showstats then exit;
    nl;
    setc(9);
    sprompt(softwarename+softwareinfo+' v'+ver+VerStatus);
    if regnodes>0 then if systat.multiline then sprompt('  Node #'+cstr(nodenumber));
    nl;
    setc(9); sprompt(softwarerights);
    nl;
    setc(9); sprompt(softwareteam);
    nl;
    setc(9); sprompt(lastcompiled);
    nl; nl;
    setc(9);
    sprompt('Registered SysOp: ');
    setc(12);
    sprint(systat.sysopname);
    setc(9);
    sprompt('Registered BBS  : ');
    setc(12);
    sprint(systat.bbsname);
    setc(9);
  end else begin
    for b:=1 to 25 do begin
      case b of
         1:tempinfo[b]:='T';
         2:tempinfo[b]:='h';
         3:tempinfo[b]:='i';
         4:tempinfo[b]:='s';
         5:tempinfo[b]:=' ';
         6:tempinfo[b]:='B';
         7:tempinfo[b]:='B';
         8:tempinfo[b]:='S';
         9:tempinfo[b]:=' ';
        10:tempinfo[b]:='i';
        11:tempinfo[b]:='s';
        12:tempinfo[b]:=' ';
        13:tempinfo[b]:='U';
        14:tempinfo[b]:='N';
        15:tempinfo[b]:='R';
        16:tempinfo[b]:='E';
        17:tempinfo[b]:='G';
        18:tempinfo[b]:='I';
        19:tempinfo[b]:='S';
        20:tempinfo[b]:='T';
        21:tempinfo[b]:='E';
        22:tempinfo[b]:='R';
        23:tempinfo[b]:='E';
        24:tempinfo[b]:='D';
        25:tempinfo[b]:='!';
      end;
    end;
    tempinfo[0]:=chr(b);

    curco:=0;
    setc(7);
    nl; sprint(tempinfo);
    delay(2000);
    cursoron(TRUE);
  end;
end;

{ Prompt for registration information. }
procedure enterregcode;
var inp:string;  { Field being edited }
begin
  prfmsg('COMEREG','');
  input(inp,10);
  if inp<>'' then systat.regcode:=inp;
end;

{ Clear the line remainder. }
procedure clre;
begin
  clreol;
  if (outcom) then sendcom1(^[);
  if (outcom) then sendcom1('[');
  if (outcom) then sendcom1('K');
end;

{ Move the local cursor. }
procedure movexy(x,y:byte);
var
 s:string[10];
 i:integer;
begin
  if okansi then begin
    gotoxy(x,y);
    if okavatar then s:=^V^H+chr(y)+chr(x)
    else s:=^['['+cstr(y)+';'+cstr(x)+'H';
    for i:=1 to length(s) do sendcom1(s[i]);
  end;
end;

{ Move the remote cursor. }
procedure remotexy(x,y:byte);
var
 s:string[10];
 i:integer;
begin
  if okansi then begin
    if okavatar then s:=^V^H+chr(y)+chr(x)
    else s:=^['['+cstr(y)+';'+cstr(x)+'H';
    for i:=1 to length(s) do sendcom1(s[i]);
  end;
end;

{ Run a command through the DOS shell. }
procedure shelldos(prog:string; var shellresult:integer);
var
 speed:longint;  { Connection rate }

begin
  nosound;
  if prog<>'' then prog:='/C '+prog;
  remove_port;
  shellresult:=do_exec('', prog, USE_ALL+XMS_FIRST+HIDE_FILE, $FFFF, FALSE);
  if (modemr.lockedport) or (connectspd='KB') then speed:=modemr.maxbaud
  else speed:=value(spd);
  iport;
  openport(modemr.comport,speed,'N',8,1);
end;

{ Mask hardware interrupts. }
procedure disableinterrupts;
begin
  asm;
    cli;
  end;
end;

{ Restore interrupt processing. }
procedure enableinterrupts;
begin
  asm;
    sti;
  end;
end;

{ Apply the selected validation settings to the account. }
procedure autovalidate(var u:userrec; un:integer);
var settings:set of uflags;  { Caller options }
    b:boolean;
begin
  removequestion(u);
  settings:=[rlogon,rchat,rvalidate,rbackspace,ramsg,rpostan,rpost,remail,
             rvoting,rmsg,fnodlratio,fnopostratio,fnofilepts,fnodeletion];
  with u do begin
    if (un=usernum) then begin
      realsl:=sl; realdsl:=dsl;
    end;
    sl:=systat.autosl; dsl:=systat.autodsl;
    ac:=ac-settings;
    ac:=ac+(systat.autoac*settings);
      (* do NOT modify user's personal settings, such as ANSI, color, etc.. *)
    ar:=systat.autoar;
    accountnote:=systat.autonote;
    tltoday:=timeallow[sl];
  end;
end;

{ Read pending short messages. }
procedure rsm;
var x:smr;
    i:integer;
begin
  {$I-} reset(smf); {$I+}
  if ioresult=0 then begin
    i:=0; cl(1);
    repeat
      if (i<=filesize(smf)-1) then begin seek(smf,i); read(smf,x);
      end;
      while (i<filesize(smf)-1) and (x.destin<>usernum) do begin
        inc(i);
        seek(smf,i); read(smf,x);
      end;
      if (x.destin=usernum) and (i<=filesize(smf)-1) then begin
        varstr:=x.msg; prfmsg('COMSMMSG',varstr);
        seek(smf,i); x.destin:=-1; write(smf,x);
        smread:=TRUE;
      end;
      inc(i);
    until (i>filesize(smf)-1) or hangup;
    close(smf);
    cl(1);
  end;
end;

{ Measure visible text without formatting codes. }
function lenn(s:string):integer;
var i,len:integer;  { Data length }
begin
  len:=length(s); i:=1;
  while (i<=length(s)) do begin
    if (s[i] in [#3,'^']) then
      if (i<length(s)) then begin dec(len,2); inc(i); end;
    inc(i);
  end;
  lenn:=len;
end;

{ Load the selected file area's settings. }
procedure loaduboard(i:integer);
var ulfo:boolean;  { File area data was open }
begin
  if (readuboard<>i) then begin
    ulfo:=(filerec(ulf).mode<>fmclosed);
    if (not ulfo) then reset(ulf);
    if ((i>=0) and (i<=filesize(ulf)-1)) then begin
      seek(ulf,i);
      read(ulf,memuboard);
    end else
      memuboard:=tempuboard;
    readuboard:=i;
    readinzscanf;         {Reads In The Zscan For The File Base}
    if (not ulfo) then close(ulf);
  end;
  If (netdrivecheck) and (memuboard.res[2]=1) then prfmsg('COMBLND','');
  netdrivecheck:=FALSE;
end;

{ Load the selected message area's settings. }
procedure loadboard(i:integer);
var bfo:boolean;  { Board file was open }
begin
  if (readboard<>i) then begin
    bfo:=filerec(bf).mode<>fmclosed;
    if (not bfo) then reset(bf);
    if (i-1<0) or (i-1>filesize(bf)-1) then i:=1;
    seek(bf,i-1); read(bf,memboard);
    readinzscanm;          { Reads In The Zscan For The Message Base}
    readboard:=i;
    if (not bfo) then close(bf);
  end;
end;


{ Check file scan selection. }
function checkzscanf(I:integer):boolean;    {True If The Base Is In It}
                                            {False Otherwise}
var
  tempbase:integer;  { Saved fileboard }
  tempbool:boolean;  { Saved zscanf.zscan }
begin
  tempbase:=fileboard;
  loaduboard(i);
  tempbool:=zscanf.zscan;
  loaduboard(tempbase);
  checkzscanf:=tempbool;
end;

{ Check message scan selection. }
function checkzscanm(i:integer):boolean;    {True if the base is in it}
                                            {Otherwise it is false}
var
  tempbase:integer;  { Saved board }
  tempbool:boolean;  { Saved zscanm.zscan }
begin
  tempbase:=board;
  loadboard(i);
  tempbool:=zscanm.zscan;
  loadboard(tempbase);
  checkzscanm:=tempbool;
end;

{ Format command choices for display. }
procedure lcmds(len,c:byte; c1,c2:string); (* KILL ME *)
var s:string;                         (* JUST GET RID OF THIS DAMN THING *)
begin
  s:=copy(c1,2,lenn(c1)-1);
  if (c2<>'') then s:=mln(s,len-1);
  sprompt(#3#1+'('+#3+chr(c)+c1[1]+#3#1+')'+s);
  if (c2<>'') then sprompt(#3#1+'('+#3+chr(c)+c2[1]+#3#1+')'+copy(c2,2,lenn(c2)-1));
  nl;
end;

{ Select a text color. }
procedure tc(n:integer); (* KILL ME *)
begin
  textcolor(n);
end;

{ Check message sysop privileges. }
function mso:boolean;
var i:byte;
begin
  mso:=(cso) or (aacs(systat.msop));
end;

{ Check file sysop privileges. }
function fso:boolean;
begin
  fso:=((cso) or (aacs(systat.fsop)));
end;

{ Check co-sysop privileges. }
function cso:boolean;
begin
  cso:=((so) or (aacs(systat.csop)));
end;

{ Check the caller's sysop access. }
function so:boolean;
begin
  so:=(aacs(systat.sop));
end;

{ Read the session timer. }
function timer:real;
var r:registers;  { DOS or BIOS register block }
    h,m,s,t:real;
begin
  r.ax:=44*256;
  msdos(dos.registers(r));
  h:=(r.cx div 256); m:=(r.cx mod 256); s:=(r.dx div 256); t:=(r.dx mod 256);
  timer:=h*3600+m*60+s+t/100;
end;

{ Test access to the requested file area. }
function fbaseac(bnb:integer):boolean;
var test:boolean;
begin
  test:=FALSE;
  if ((bnb>=0) and (bnb<=maxulb)) then begin
    loaduboard(bnb);
    if aacs(memuboard.acs) then begin
      if fileconf<>0 then
        test:=confacs(fileconf,memuboard.acs)
      else test:=true;
    end;
  end;
  fbaseac:=test;
end;

{ Test access to the requested message area. }
function mbaseac(var nb:integer):boolean;
var
  test:boolean;
begin
  test:=FALSE;
  if ((nb>=1) and (nb<=maxboard)) then begin
    loadboard(nb);
    if aacs(memboard.acs) then begin
      if msgconf<>0 then
        test:=confacs(msgconf,memboard.acs)
      else test:=true;
    end;
  end;
  mbaseac:=test;
end;

{ Switch the active file area. }
procedure changefileboard(b:integer);
var s:string[20];
    go:boolean;  { Continue processing }
begin
  go:=FALSE;
  if (fbaseac(b)) then { fbaseac loads memuboard itself ... }
    if (memuboard.password='') then go:=TRUE else begin
      varstr:=cstr(fileboard)+tilde+memuboard.name;
      prfmsg('COMCFBPW',varstr); mpl(20); input(s,20);
      if (s=memuboard.password) then go:=TRUE else prfmsg('COMCFBIP','');
    end;
  if not go then loaduboard(fileboard);
  if (go) then begin fileboard:=b; thisuser.lastfil:=fileboard; end;
end;

{ Switch the active message area. }
procedure changeboard(b:integer);
var s:string[20];
    go:boolean;  { Continue processing }
begin
  go:=FALSE;
  if (mbaseac(b)) then { mbaseac loads memboard itself ... }
    if (memboard.password='') then go:=TRUE else begin
      varstr:=cstr(board)+tilde+memboard.name;
      prfmsg('COMCMBPW',varstr); mpl(20); input(s,20);
      if (s=memboard.password) then go:=TRUE else prfmsg('COMCMBIP','');
    end;
  if not go then loadboard(board);
  if (go) then begin board:=b; thisuser.lastmsg:=board; end;
end;

{ Determine free disk space in kilobytes. }
function freek(d:integer):longint;
var lng:longint;  { Data length }
begin
  lng:=diskfree(d);
  freek:=lng div 1024;
end;

{ Return the daily minute allowance. }
function nma:integer;
begin
  nma:=thisuser.tltoday;
end;

{ Back up the cursor. }
procedure moveleft(spaces:byte);
var
 s:string[6];
 i:integer;
begin
  s:=(^[+'['+cstr(spaces)+'D');
  if (outcom) then for i:=1 to length(s) do sendcom1(s[i]);
  if wherex-spaces>0 then gotoxy(wherex-spaces,wherey);
end;

{ Check the caller's terminal capabilities. }
function okansi:boolean;
begin
  okansi:=((ansi in thisuser.ac) or (avatar in thisuser.ac));
end;

{ Check the caller's terminal capabilities. }
function okavatar:boolean;
begin
  okavatar:=(avatar in thisuser.ac);
end;

{ Compute seconds left after session usage and time adjustments. }
function nsl:real;
var ddt,dt:datetimerec;  { Calendar and clock fields }
    beenon:real;  { Result of dt2r }
begin
  if ((useron) or (not inwfcmenu)) then begin
    getdatetime(dt);
    timediff(ddt,timeon,dt);
    beenon:=dt2r(ddt);
    nsl:=((nma*60.0+extratime+freetime)-(beenon+choptime));
  end else
    nsl:=3600.0
end;

{ Check for a disconnected caller. }
procedure checkhangup;
begin
  if (not com_carrier) then
    if ((outcom) and (not hangup)) then begin
      hangup:=TRUE; hungup:=TRUE;
    end;
end;

{ Poll for a pending input character. }
function ccinkey1:char; (* WHAT THE HELL IS WITH THESE THREE FCNS? *)
var tar:array[1..20] of char;  { Character buffer }
    rl:real;
    tarc:integer;  { Character count }
    c:char;
begin
  if (recom1(c)) then ccinkey1:=c
  else ccinkey1:=#0;
end;

{ Poll for a pending input character. }
function cinkey1:char;
var rl:real;
    c:char;
begin
  cinkey1:=ccinkey1;
end;

{ Poll for a pending input character. }
function cinkey:char;
begin
  cinkey:=cinkey1;
end;

{ Send a character when remote output is enabled. }
procedure o(c:char);
begin
  if ((outcom) and (c<>#1)) then sendcom1(c);
end;

{ Test whether a time falls within an interval. }
function intime(tim:real; tim1,tim2:integer):boolean;
(* "tim" is seconds (timer) time; tim1/tim2 are minutes time. *)
begin
  intime:=TRUE;
  while (tim>=24.0*60.0*60.0) do tim:=tim-24.0*60.0*60.0;
  if (tim1<>tim2) then
    if (tim2>tim1) then
      if (tim<=tim1*60.0) or (tim>=tim2*60.0) then
        intime:=FALSE
      else
    else
      if (tim<=tim1*60.0) and (tim>=tim2*60.0) then
        intime:=FALSE;
end;

{ Left-align the text. }
function justify_l(instr:string; inlen:real):string;
begin
  if inlen>255 then inlen:=255;
  while length(instr)<inlen do instr:=instr+' ';
  justify_l:=instr;
end;

{ Justify the line across its width. }
function justify_lr(instr:string):string;
begin
{  while(instr[1]=' ') do delete(instr,1,1); }
  while(instr[length(instr)]=' ') do delete(instr,length(instr),1);
  justify_lr:=instr;
end;

{ Remove excess spaces from the text. }
function nodoublespaces(instr:string):string;
begin
  while pos('  ',instr)>0 do delete(instr,pos('  ',instr),1);
  nodoublespaces:=instr;
end;

{This strips all spaces in a string}
{ Remove excess spaces from the text. }
function stripspaces(stripped: string):string;
var
 i:integer;
begin
  i:=0;
  repeat
    inc(i);
    if stripped[i]=#32 then begin
      delete(stripped,i,1);
      i:=0;
    end;
  until i=length(stripped);
  stripspaces:=stripped;
end;

{This strips all spaces before and after a string - and sets "empty" strings}
{ Remove excess spaces from the text. }
function stripextraspaces(stripped:string):string;
begin
  if stripped[1] = #32 then
    repeat
      if (stripped = #32) or (stripped = '') then begin
        stripextraspaces := '';
        exit;
      end;
      delete(stripped,1,1);
    until stripped[1] <> #32;

  if stripped[length(stripped)] = #32 then
    repeat
      delete(stripped,length(stripped),1);
    until stripped[length(stripped)] <> #32;

  stripextraspaces := stripped;
end;


{ Write a sysop log entry. }
function sysop1:boolean;
var a:byte absolute $0000:$0417;
begin
  if (a and 16)=0 then sysop1:=TRUE else sysop1:=FALSE;
end;

{ Process sysop output. }
function sysop:boolean;
var s:boolean;
begin
  s:=sysop1;
{  if (systat.lowtime=systat.hitime) then s:=FALSE;}
  if (not intime(timer,systat.lowtime,systat.hitime)) then s:=FALSE;
  if (rchat in thisuser.ac) then s:=FALSE;
  sysop:=s;
end;

{ Open the sysop log file. }
procedure opensysopf;
begin
  assign(sysopf,logpath+'SYSOP.LOG');
  {$I-} append(sysopf); {$I+}
  if (ioresult<>0) then begin
    rewrite(sysopf);
    append(sysopf);
  end;
end;

{ Strip terminal formatting from the text. }
function stripcolor(instr:string):string;
var b:byte;
begin
  for b:=1 to (length(instr)-1) do begin  {á17 - -1 added to prevent read past end of string.}
    if ((instr[b]=#3) and (instr[b+1] in [#0..#9]))
      or ((instr[b]='^') and (instr[b+1] in ['0'..'9']))
        then delete(instr,b,2);

       {á17 - below.............}
    if ( (b <= (length(instr)-2)) and (instr[b]='|') and (instr[b+1] in ['0'..'9']) and (instr[b+2] in ['0'..'9']) )
      then delete(instr,b,3);
  end;
  stripcolor:=instr;
end;

{ Write an entry to the sysop log. }
procedure sl1(s:string);
begin
  if (slogging) then begin
    if (systat.stripclog) then s:=stripcolor(s);
    if (textrec(sysopf).mode<>fmoutput) then opensysopf;
    writeln(sysopf,s);
    if ((thisuser.slogseperate) and (textrec(sysopf1).mode=fmoutput)) then
      writeln(sysopf1,s);
  end;
end;

{ Write an entry to the sysop log. }
procedure sysoplog(s:string);
begin
  sl1('   '+s);
end;

{ Fit a value to two digits. }
function tch(s:string):string;
begin
  if (length(s)>2) then s:=copy(s,length(s)-1,2) else
    if (length(s)=1) then s:='0'+s;
  tch:=s;
end;

{ Format the current date or time for display. }
function time:string;
var h,m,s:string[3];
    hh,mm,ss,ss100:word;  { Clock fields }
begin
  gettime(hh,mm,ss,ss100);
  str(hh,h); str(mm,m); str(ss,s);
  time:=tch(h)+':'+tch(m)+':'+tch(s);
end;

{ Format hours and minutes. }
function hourmintime:string;
var
 h,m,s:string[3];
 hh,mm,ss,ss100:word;  { Clock fields }
begin
  gettime(hh,mm,ss,ss100);
  str(hh,h); str(mm,m); str(ss,s);
  hourmintime:=tch(h)+':'+tch(m);
end;

{ Format the current date or time for display. }
function date:string;
var r:registers;  { DOS or BIOS register block }
    y,m,d:string[3];
    yy,mm,dd,dow:word;  { Calendar fields }
begin
  getdate(yy,mm,dd,dow);
  str(yy-1900,y); str(mm,m); str(dd,d);
  date:=tch(m)+'/'+tch(d)+'/'+tch(y);
end;

(***************CONVERSIONS******************)
{ Parse a numeric string. }
function bytevalue(s:string):byte;
var i:byte;
    j:integer;
begin
  bytevalue:=0;
  val(s,i,j);
  if (j<>0) then begin
    s:=copy(s,1,j-1);
    val(s,i,j)
  end;
  If (i >0) and (i<256) then bytevalue:=i;
  if (s='') then bytevalue:=0;
end;

{ Parse a numeric string. }
function value(s:string):longint;
var i:longint;
    j:integer;
begin
  val(s,i,j);
  if (j<>0) then begin
    s:=copy(s,1,j-1);
    val(s,i,j)
  end;
  value:=i;
  if (s='') then value:=0;
end;

{ Convert a number to text. }
function cstr(i:longint):string;
var c:string[16];
begin
  str(i,c);
  cstr:=c;
end;
(*******************************************)

{ Format a caller name. }
function nam:string;
begin
  nam:=caps(thisuser.name)+' #'+cstr(usernum);
end;

{ Calculate the caller's age from the birth date. }
function ageuser(bday:string):integer;
var i:integer;
begin
  i:=value(copy(date,7,2))-value(copy(bday,7,2));
  if (daynum(copy(bday,1,6)+copy(date,7,2))>daynum(date)) then dec(i);
  ageuser:=i;
end;

{ Convert text to uppercase. }
function allcaps(s:string):string;
var i:integer;
begin
  for i:=1 to length(s) do s[i]:=upcase(s[i]);
  allcaps:=s;
end;

{ Capitalize the words in a string. }
function caps(s:string):string;
var i:integer;
begin
  for i:=1 to length(s) do
    if (s[i] in ['A'..'Z']) then s[i]:=chr(ord(s[i])+32);
  for i:=1 to length(s) do
    if (not (s[i] in ['A'..'Z','a'..'z'])) then
      if (s[i+1] in ['a'..'z']) then s[i+1]:=upcase(s[i+1]);
  s[1]:=upcase(s[1]);
  caps:=s;
end;

{ Test whether the year includes February 29. }
function leapyear(yr:integer):boolean;
begin
  leapyear:=(yr mod 4=0) and ((yr mod 100<>0) or (yr mod 400=0));
end;

{ Return the number of days in the requested month. }
function days(mo,yr:integer):integer;
var d:integer;
begin
  d:=value(copy('312831303130313130313031',1+(mo-1)*2,2));
  if ((mo=2) and (leapyear(yr))) then inc(d);
  days:=d;
end;

{ Convert calendar information to a day count. }
function daycount(mo,yr:integer):integer;
var m,t:integer;
begin
  t:=0;
  for m:=1 to (mo-1) do t:=t+days(m,yr);
  daycount:=t;
end;

{ Convert calendar information to a day count. }
function daynum(dt:string):integer;
var d,m,y,t,c:integer;
begin
  t:=0;
  m:=value(copy(dt,1,2));
  d:=value(copy(dt,4,2));
  y:=value(copy(dt,7,2))+1900;
  for c:=1985 to y-1 do
    if (leapyear(c)) then inc(t,366) else inc(t,365);
  t:=t+daycount(m,y)+(d-1);
  daynum:=t;
  if y<1985 then daynum:=0;
end;

{ Format the current date or time for display. }
function dat:string;
const mon:array [1..12] of string[3] =
          ('Jan','Feb','Mar','Apr','May','Jun',
           'Jul','Aug','Sep','Oct','Nov','Dec');
var ap,x,y:string; i:integer;  { AM or PM suffix }
    year,month,day,dayofweek,hour,minute,second,sec100:word;  { Calendar fields, Clock fields }
begin
  getdate(year,month,day,dayofweek);
  gettime(hour,minute,second,sec100);

  if (hour<12) then ap:='am'
  else begin
    ap:='pm';
    if (hour>12) then dec(hour,12);
  end;
  if (hour=0) then hour:=12;

  dat:=cstr(hour)+':'+tch(cstr(minute))+' '+ap+'  '+
       copy('SunMonTueWedThuFriSat',dayofweek*3+1,3)+' '+
       mon[month]+' '+cstr(day)+', '+cstr(year);
(*  5:43 pm  Fri Jul 28, 1989  *)

(*
  ap:=date;
  y:=mon[value(copy(ap,1,2))];
  x:=x+' '+y+' '+copy(ap,4,2)+', '+cstr(1900+value(copy(ap,7,2)));
  y:=time; i:=value(copy(y,1,2));
  if i>11 then ap:='pm' else ap:='am';
  if i>12 then i:=i-12;
  if i=0 then i:=12;
  dat:=cstr(i)+copy(y,3,3)+' '+ap+'  '+x;
*)
end;

{ Send the string over the serial line. }
procedure pr1(s:string);
var i:integer;
begin
  for i:=1 to length(s) do sendcom1(s[i]);
end;

{ Output the supplied text. }
procedure pr(s:string); (* IS THIS CRAP USED *)
begin
  pr1(s+#13);
end;

{ Match local text to the current color. }
procedure scc;    {* make local textcolor( = curco *}
var f:integer;
begin
  if (okansi) then begin
    f:=curco and 7;
    if (curco and 8)<>0 then inc(f,8);
    if (curco and 128)<>0 then inc(f,16);
    tc(f);
    textbackground((curco shr 4) and 7);
  end;
end;

{ Restore local colors. }
procedure sde; { restore curco colors (DOS and tc) loc. after local }
var c:byte;
    b:boolean;
begin
  if (okansi) then begin
    c:=curco; curco:=255-curco;
    b:=outcom; outcom:=FALSE;
    setc(c);
    outcom:=b;
  end;
end;

{ Restore local and remote colors. }
procedure sdc; { restore curco colors (DOS and tc) loc/rem after loc/rem }
var c:byte;
begin
  if (okansi) then begin
    c:=curco; curco:=255-curco;
    setc(c);
  end;
end;

{ Select cyan text on black. }
procedure stsc; (* THIS IS CRAP *)
begin
  textcolor(11); textbackground(0);
end;

{ Build the terminal color sequence. }
function getc(c:byte):string;
const xclr:array[0..7] of char=('0','4','2','6','1','5','3','7');
var s:string;
    b:boolean;

  { Update the output position. }
  procedure adto(ss:string);
  begin
    if (s[length(s)]<>';') and (s[length(s)]<>'[') then s:=s+';';
    s:=s+ss; b:=TRUE;
  end;

begin
  b:=FALSE;
  if ((curco and (not c)) and $88)<>0 then begin
    s:=#27+'[0';
    curco:=$07;
  end else
    s:=#27+'[';
  if (c and 7<>curco and 7) then adto('3'+xclr[c and 7]);
  if (c and $70<>curco and $70) then adto('4'+xclr[(c shr 4) and 7]);
  if (c and 128<>0) then adto('5');
  if (c and 8<>0) then adto('1');
  if (not b) then adto('3'+xclr[c and 7]);
  s:=s+'m';
  getc:=s;
end;

{ Translate a terminal color attribute. }
procedure omtcolor(c:byte);
const color:array[0..15] of byte=($00,$04,$02,$06,$01,$05,$03,$07,
                                  $08,$0C,$0A,$0E,$09,$0D,$0B,$0F);
var c1:byte;
begin
  if (thisuser.avatarcoloradjust) then begin
    c1:=color[c and $0F]+(color[(c and $70) shr 4] shl 4);
    if (c and $80<>0) then c1:=c1 or $80;
    pr1(^V^A+chr(c1));
  end else pr1(^V^A+chr(c and $7F));
  if (c and $80<>0) then pr1(^V^B);
end;

{ Select the terminal color for output. }
procedure setc(c:byte);
var s:string;
    i:integer;
begin
  if ((c<>curco) or (dosansion)) and (color in thisuser.ac) then begin
    s:=getc(c); curco:=c;
    if (okansi) then begin
      if (outcom) then if (okavatar) then omtcolor(c) else pr1(s);
      if (wantout) then begin
        textattr:=c;
        if (dosansion) then begin
          s:=#27+'[0;'+copy(s,3,length(s)-2);
          for i:=1 to length(s) do ansioutput(s[i]);
        end;
      end;
    end;
    scc;
  end;
end;

{ Select a color from the caller palette. }
procedure cl(c:integer);
begin
  if (c in [0..9]) then
      setc(thisuser.cols[(color in thisuser.ac)][c]);
end;

{ Remove excess spaces from the text. }
function sqoutsp(s:string):string;
begin
  while (pos(' ',s)>0) do delete(s,pos(' ',s),1);
  sqoutsp:=s;
end;

{ Extract the drive number from a path. }
function exdrv(s:string):byte;
begin
  s:=fexpand(s);
  exdrv:=ord(s[1])-64;
end;

{ Format a left-aligned text field. }
function mlnnomci(s:string; l:integer):string;
begin
  while (length(s)<l) do s:=s+' ';
  if (length(s)>l) then
    repeat s:=copy(s,1,length(s)-1) until (length(s)=l) or (length(s)=0);
  mlnnomci:=s;
end;

{ Format a left-aligned text field. }
function mln(s:string; l:integer):string;
begin
  while (lenn(s)<l) do s:=s+' ';
  if (lenn(s)>l) then
    repeat s:=copy(s,1,length(s)-1) until (lenn(s)=l) or (length(s)=0);
  mln:=s;
end;

{ Format a right-aligned text field. }
function mrn(s:string; l:integer):string;
begin
  while lenn(s)<l do s:=' '+s;
  if lenn(s)>l then s:=copy(s,1,l);
  mrn:=s;
end;

{ Format a number to the requested width. }
function mn(i,l:longint):string;
begin
  mn:=mln(cstr(i),l);
end;

{ Write a colored prompt. }
procedure lpromptc(c:char);
var ss:string;
    bb:byte;
begin
  if (c=^G) then exit;
  case c of
    ^H:if (pap>0) then dec(pap);
    ^J:begin
         if ((not ch) and (not write_msg) and (not reading_a_msg)) then
           if ((not ctrljoff) and (not dosansion)) then begin
             bb:=thisuser.cols[color in thisuser.ac][1];
             if ((outcom) and (okansi)) then
               if (okavatar) then omtcolor(bb) else pr1(getc(bb));
             curco:=bb; textattr:=bb;
           end else
             lil:=0;
         if (okscrollback) and not (reading_a_msg) then begin   {Add it to the line before LineFeed Is Printed}
           if beforeview then begin
             dec(curscrlline);
             dec(amtscrllines);
             beforeview:=false;
           end;
           addtoscroll(wherey);
           myscrolly:=wherey;
         end;
         if (wantout) then write(^J);
         inc(lil);
         if (lil>=thisuser.pagelen-1) then begin
           lil:=0;
           if (pause in thisuser.ac) {and (menur.emulation=0)} then pausescr;
         end;
         if not reading_a_msg then myscrolly:=wherey;
         exit;
       end;
    ^L:lil:=0;
    ^M:begin    {Outputing a return sequence}
         pap:=0;
       end;
    ^[:dosansion:=TRUE;
  end;
  if (okscrollback) and (myscrolly<>wherey) and not (reading_a_msg) then begin
    if beforeview then begin
      dec(curscrlline);
      dec(amtscrllines);
      beforeview:=false;
    end;
    addtoscroll(myscrolly);
    myscrolly:=wherey;
  end;
  if (wantout) then if (not dosansion) then write(c) else ansioutput(c);
end;

{ Write a prompt without advancing the line. }
procedure prompt(s:string);
var s1,s2:string;
    i:integer;
    bb:byte;
begin
  checkhangup;
  if (hangup) then exit;
  if (outcom) then begin
    s1:=s;
    while (pos(^J,s1)<>0) do begin
      i:=pos(^J,s1);
      s2:=copy(s,1,i-1); s1:=copy(s1,i+1,length(s1)-i);
      for i:=1 to length(s2) do sendcom1(s2[i]);
      if ((not ch) and (not write_msg) and (not reading_a_msg)) then
        if (not ctrljoff) then begin
          bb:=thisuser.cols[color in thisuser.ac][1];
          if (okansi) then
            if (okavatar) then omtcolor(bb) else pr1(getc(bb));
          curco:=bb;
        end else
          lil:=0;
      sendcom1(^J);
    end;
    for i:=1 to length(s1) do sendcom1(s1[i]);
  end;
  for i:=1 to length(s) do lpromptc(s[i]);
  if (trapping) then
    if (copy(s,length(s)-1,2)=^M^J) then
      writeln(trapfile,copy(s,1,length(s)-2))
    else
      write(trapfile,s);
end;

{ Output a line of text. }
procedure print(s:string);
begin
  prompt(s+^M^J);
end;

{ Insert spaces to fit the line width. }
function ins(max:integer;line:string):string;
var
 i:integer;
 s:string;
begin
  s:='';
  for i:=max downto length(stripcolor(line))+1 do s:=s+' ';
  ins:=s;
end;

{ Distribute extra spaces in the line. }
function extraspace(line:string; max:integer):string;
var i:integer;
    s:string;
begin
  s:='';
  for i:=max-1 downto length(line) do s:=s+' ';
  extraspace:=s;
end;

{ Advance to the next line. }
procedure nl;
begin
  prompt(^M^J);
end;

{ Write a prompt without advancing the line. }
procedure prt(s:string); (* KILL THIS *)
begin
  cl(3); sprompt(s); cl(5);
end;

{ Request a yes or no response. }
procedure ynq(s:string); (* FORCE TEN *)       (* FIX ENTIRE PYNQ THING *)
begin                                          (* .MSG->STRINGVAR PROC *)
  cl(6); sprompt(s);
  case systat.yntype of
    1:if dyny then sprompt(#3#7' ['#3#3'Y'#3#7'/'#3#3'n'#3#7']: ')
        else sprompt(#3#7' ['#3#3'y'#3#7'/'#3#3'N'#3#7']: ');
    2:if dyny then sprompt(#3#7' ['#3#3'Yes'#3#7']: ')
        else sprompt(#3#7' ['#3#3'No'#3#7']: ');
    3:begin
        sprompt('? ');
        if dyny then sprompt('[37;1;44m Yes [0;37;1;40m No ') else
          sprompt('[0;37;1;40m Yes [0;37;1;44m No [0;37;1;40m')
      end;
  end;
  cl(3);
end;

{ Mark the available input width. }
procedure mpl(c:integer);
var i,x:integer;
begin
  if (okansi) then begin
    cl(8);
    x:=wherex;
    if (outcom) then for i:=1 to c do sendcom1(' ');
    if (wantout) then for i:=1 to c do write(' ');
    gotoxy(x,wherey);
    if (outcom) then begin
      if (okavatar) then pr1(^Y+^H+chr(c)) else pr1(#27+'['+cstr(c)+'D');
    end;
  end;
  dec(pap,c);
  cl(5);
end;

{ Replace a matching substring. }
function substone(src,old,new:string):string;
var p:integer;
begin
  if (old<>'') then begin
    p:=pos(old,allcaps(src));
    if (p>0) then begin
      insert(new,src,p+length(old));
      delete(src,p,length(old));
    end;
  end;
  substone:=src;
end;

  { Interpret a special output code. }
  function specialcode(incode:string):boolean;
  begin
    incode:=allcaps(incode);
    if (incode='!!') or (incode='SP') or
       (incode='SC') or (incode='SD') then specialcode:=TRUE
    else specialcode:=FALSE;
  end;

  { Translate between message area numbering schemes. }
  function realmbase(bb:integer):integer;     {Convert Real Base # to Pack Base #}
  var
   ii:longint;
  begin
    ii:=1;    {iM Test}
    while ((mconfpk^[ii]<>bb) and (ii<=maxboards)) do inc(ii);
    realmbase:=ii;
  end;

  { Translate between file area numbering schemes. }
  function realfbase(fb:integer):integer;    {Convert Real Base # to Pack Base # }
  var
    ii:longint;
  begin
    ii:=0;
    while ((fconfpk^[ii]<>fb) and (ii<=maxuboards)) do inc(ii);
    realfbase:=ii;
  end;

  { Process a control character. }
  function controlcode(incode:string):string;
  var
   newscantotal,oldboard,b,pl,rn:integer;  { New entries found, Previous selection to restore, File record position or block count, Record number }
   f:ulfrec;  { File directory entry }
   tb:byte;  { Result of random }
   i:integer;
   tempstr:string;

  begin
    incode:=allcaps(incode);
    controlcode:='';

{* System *}
    if incode='SN' then controlcode:=cstr(nodenumber)
    else if incode='SB' then controlcode:=systat.bbsname
    else if incode='SZ' then begin
      tb:=random(99);
      if tb > 9 then controlcode:=cstr(tb) else
        controlcode:='0'+cstr(tb);
    end
    else if incode='SM' then controlcode:=cmdlist
    else if incode='SK' then begin
      loaduboard(fileboard);
      controlcode:=cstrl(freek(exdrv(memuboard.ulpath)));
    end
    else if incode='SL' then begin
      assign(lastcallf,systat.systempath+'LASTCALL.DAT');
      {$I-} reset(lastcallf); {$I+}
      if IOResult=0 then begin
        seek(lastcallf,filesize(lastcallf)-1);
        read(lastcallf,lastcall);
        controlcode:=lastcall.username;
      end
      else controlcode:='Error Reading Last Caller File';
    end
    else if incode='SR' then controlcode:=rumor_randomize
    else if incode='SP' then pausescr
    else if incode='SC' then cls
    else if incode='SD' then delay(500)
    else if incode='!!' then begin
      if (printingfile) then allowabort:=FALSE
    end

{* User Info *}

    else if incode='IA' then begin
      if thisuser.accountnote<>'' then controlcode:=thisuser.accountnote
      else controlcode:=' '
    end
    else if incode='ID' then controlcode:=cstr(thisuser.dsl)
    else if incode='IU' then controlcode:=thisuser.name
    else if incode='IR' then controlcode:=thisuser.realname
    else if incode='IS' then controlcode:=cstr(thisuser.sl)
    else if incode='IT' then controlcode:=tlef

{* Message Stats  *}

    else if incode='MB' then begin
      loadboard(board);
      controlcode:=stripcolor(memboard.name);
    end
    else if incode='MC' then controlcode:=cstr(msgconf)
    else if incode='MG' then controlcode:=cstr(msg_on + 1)
    else if incode='MH' then controlcode:=cstr(msg_total)
    else if incode='MI' then controlcode:=cstr(thisuser.incomingmail)
    else if incode='MN' then controlcode:=cstr(realmbase(board))
    else if incode='MO' then controlcode:=cstr(thisuser.outgoingmail)
    else if incode='MP' then controlcode:=cstr(thisuser.msgpost)
    else if incode='MR' then begin
      if postratio[thisuser.sl]>0 then controlcode:=cstr(1000 div postratio[thisuser.sl])
      else controlcode:='0'
    end
    else if incode='MY' then begin
      if thisuser.loggedon>0 then controlcode:=cstr(100*(thisuser.msgpost div thisuser.loggedon))
      else controlcode:='0'
    end

{* File Stats *}

    else if incode='FB' then begin
      loaduboard(fileboard);
      tempstr:=stripcolor(memuboard.name);
      if (fbnoratio in memuboard.fbstat) then tempstr:=tempstr+' <NR>';
      controlcode:=tempstr;
    end
    else if incode='FC' then controlcode:=cstr(fileconf)
    else if incode='FD' then controlcode:=cstr(thisuser.downloads)
    else if incode='FE' then controlcode:=cstr(thisuser.uploads)
    else if incode='FF' then controlcode:=cstr(fpcomp[thisuser.sl])
    else if incode='FG' then controlcode:=cstr(thisuser.dk)
    else if incode='FH' then controlcode:=cstr(thisuser.uk)
    else if incode='FK' then begin
      if dlkratio[thisuser.sl]>0 then controlcode:=cstr(100 div dlkratio[thisuser.sl])
      else controlcode:='0'
    end
    else if incode='FN' then controlcode:=cstr(realfbase(fileboard))

    else if incode='FP' then controlcode:=cstr(thisuser.filepoints)
    else if incode='FR' then begin
      if dlratio[thisuser.sl]>0 then controlcode:=cstr(100 div dlratio[thisuser.sl])
      else controlcode:='0'
    end
    else if incode='FS' then begin
      loaduboard(fileboard);
      controlcode:=cstrl(freek(exdrv(memuboard.ulpath)));
    end
    else if incode='FU' then begin
      if thisuser.downloads>0 then controlcode:=cstr(100*(thisuser.uploads div thisuser.downloads))
      else controlcode:='0'
    end
    else if incode='FY' then begin
      if thisuser.dk>0 then controlcode:=cstr(100*(thisuser.uk div thisuser.dk))
      else controlcode:='0'
    end
  end;

{ Decode a pipe formatting code. }
function pipecode(incode:string):boolean;

begin
  pipecode:=FALSE;
  if incode='00' then pipecode:=true;
  case value(incode) of
    {  Verify that it follows format |0x -- not |x only!  }
    1..9:if copy(incode,1,1)='0' then pipecode:=true;
    10..24:pipecode:=TRUE;
  end;
end;

{ Apply pipe formatting. }
procedure dopipecode(inval:integer);
var
 tempbg,
 tempco:Integer;  { Saved curco }
begin
  if inval<=24 then begin
    tempco:=curco;  tempbg:=0;
    while tempco>15 do begin dec(tempco,16); inc(tempbg); end;

    case inval of
      0:setc((tempbg * 16)+ inval);
      1..15:setc((tempbg * 16)+ inval);
      16..23:setc(tempco + ((inval-16)*16));
      24:if okavatar then fastwrite(^V+^B) else fastwrite('[5m');
    end;
  end;
end;

Type                  {WHAT ?!?}
 PrintFlagList=(
  Check,
  Hmm
 );

 PrintFlags=Set of PrintFlagList;

{ Print the supplied string. }
Procedure PrintStr(WorkStr:String; AbortCheck,Filter:Boolean; Var Abort,Next:Boolean);
Var
 i:Integer;
 TempStr, CodeStr:String;  { Encoded control string }
 CtrlCodesOk, ColorOk:Boolean;  { Permit control codes, Permit color changes }

 { Send the formatted string. }
 procedure outputstr(outstr:string);
 var
  o:integer;
  colorcodestr:string;  { Terminal attribute sequence }
  byt:byte;

  { Emit terminal output. }
  procedure out(outchar:char);
  Begin
    if outcom then sendcom1(outchar);
    lpromptc(outchar);
  end;

 begin
   if not colorok then outstr:=stripcolor(outstr);

   for o:=1 to length(outstr) do begin
     if outstr[o]=#3 then begin
       inc(o);
       case outstr[o] of
         #0..#9:cl(ord(outstr[o]));
       else begin dec(o); out(#3); end;
     end;
   end
   else if outstr[o]='^' then begin
     inc(o);
     case upcase(outstr[o]) of
       '0'..'9':begin cl(ord(outstr[o])-48); end;
     else if not filter then
       case upcase(outstr[o]) of
         'I':begin for byt := 1 to 5 do out(' '); end;
         'M':begin out(^M); out(^J); end;
         'G':begin sendcom1(^G); sound(200); delay(500); nosound; end;
       else begin dec(o); out('^'); end;
       end
       else begin dec(o); out('^'); end;
     end;
   end
   else if outstr[o]='|' then begin
     colorcodestr:=copy(outstr,o+1,2);
     if pipecode(colorcodestr) then begin
       inc(o,2);
       dopipecode(value(colorcodestr));
     end
     else out(outstr[o]);
   end
   else out(outstr[o]);

  end;
  if trapping then write(trapfile,outstr);
 end;

Const
 CtrlCode:Char=^K;

begin
  checkhangup;
  if hangup then exit;

  colorok:=okansi;

  if pos(^[,workstr)>0 then lil:=0;

  if printingfile then ctrlcodesok:=TRUE
  else ctrlcodesok:=(not filter) and (not write_msg) and ((not reading_a_msg) or (read_with_mci));

  if ctrlcodesok then
    while pos(ctrlcode,workstr)>0 do begin
      i:=pos(ctrlcode,workstr);
      if (i=1) then begin
        codestr:=copy(workstr,2,2);
        tempstr:=controlcode(codestr);
        outputstr(tempstr);
        if (tempstr<>'') or specialcode(codestr) then delete(workstr,1,3)
        else begin
          delete(workstr,1,1);
          outputstr(ctrlcode);
        end;
      end
      else begin
       outputstr(copy(workstr,1,i-1));
       delete(workstr,1,i-1);
      end;
    end;

  outputstr(workstr);

  if abortcheck and allowabort and not blockabort then wkey(abort,next);
end;

{ Write a prompt without advancing the line. }
procedure sprompt(instr:string);
var a,n:boolean;
begin
  printstr(instr,FALSE,FALSE,a,n);
end;

{ Output a line of text. }
procedure sprint(instr:string);
begin
  sprompt(instr+'^M');
end;

{ Display restriction information. }
procedure prestrict(u:userrec);
var r:uflags;
begin
  for r:=rlogon to rmsg do
    if (r in u.ac) then write(copy('LCVBA*PEKM',ord(r)+1,1)) else write('-');
  writeln;
end;

{ Test for empty input. }
function empty:boolean;
var e:boolean;
begin
  e:=(not keypressed);
  if ((incom) and (e)) then e:=(com_rx_empty);
  if (hangup) then begin com_flush_rx; e:=TRUE; end;
  empty:=e;
end;

{ Poll for a pending input character. }
function inkey:char;
var c:char;
begin
  c:=#0; inkey:=#0;
  checkhangup;
  if (keypressed) then begin
    If ChangedLights Then SetKeys(SavNum,SavCaps,SavScroll);
    c:=readkey;
    if ((c=#0) and (keypressed)) then begin
      c:=readkey;
      skey1(c);
      if (c=#68) then c:=#1 else c:=#0;
      if (buf<>'') then begin
        c:=buf[1];
        buf:=copy(buf,2,length(buf)-1);
      end;
    end;
    inkey:=c;
  end else
    if (incom) then inkey:=cinkey;
end;

{ Capture terminal output in the trap file. }
procedure outtrap(c:char);
begin
  if (c<>^G) then write(trapfile,c);
end;

{ Process an output control character. }
procedure docc2(c:char);
var i:integer;
begin
  case c of
    ^G:if (outcom) then for i:=1 to 4 do sendcom1(#0);
    ^J:begin
         if (wantout) then write(^J);
         inc(pap);
       end;
    ^L:begin
         if (wantout) then clrscr;
         lil:=0;
       end;
  end;
end;

{ Emit one character. }
procedure outkey(c:char);
var cs:string;  { Result of getmsg }
begin
  if (c=#29) then exit;
  if (not echo) then
    if ((systat.localpass) and (c in [#32..#255])) then begin
      cs:=getmsg('COMECHOC','');
      c:=cs[1];
    end;
  if (c=#27) then dosansion:=TRUE;
  if (not (c in [^J,^L])) then
    if (not ((c=^G) and (incom))) then
      if ((c<>#0) and (not nopfile) and (wantout)) then
        if (not dosansion) then write(c) else ansioutput(c);
  if ((not echo) and (c in [#32..#255])) then begin
    cs:=getmsg('COMECHOC','');
    c:=cs[1];
  end;
  if (outcom) then sendcom1(c);
  if (c<#32) then docc2(c);
end;

{ Test whether the event runs today. }
function checkeventday(i:integer; t:real):boolean;
var s:string;
    year,month,day,dayofweek:word;  { Calendar fields }
    e:integer;
begin
  checkeventday:=FALSE;
  with events[i]^ do begin
    getdate(year,month,day,dayofweek);
    e:=0;
    if (timer+t>=24.0*60.0*60.0) then begin
      inc(dayofweek); e:=1;
      if (dayofweek>6) then dayofweek:=0;
    end;
    if (monthly) then begin
      if (value(copy(date,4,2))+e=execdays) then
        checkeventday:=TRUE;
    end else begin
      if ((1 shl (6-dayofweek)) and execdays<>0) then
        checkeventday:=TRUE;
    end;
  end;
end;

{ Check the advance warning interval. }
function checkpreeventtime(i:integer; t:real):boolean;
begin
  with events[i]^ do
    if (busytime=0) then
      checkpreeventtime:=FALSE
    else
      checkpreeventtime:=intime(timer+t,exectime-busytime,exectime);
end;

{ Check whether the event time has arrived. }
function checkeventtime(i:integer; t:real):boolean;
begin
  with events[i]^ do
    if (duration=0) then
      checkeventtime:=FALSE
    else
      checkeventtime:=intime(timer+t,exectime,exectime+duration);
end;

{ Test whether the event applies to this node. }
function checkeventnode(i:integer; nodes:word):boolean;    {95á10}
begin
  checkeventnode:=False;
  if systat.multiline then begin
    with events[i]^ do
      if (nodes and (1 shl (9-nodenumber)) <> 0) then checkeventnode:=True;
  end else checkeventnode:=True;   {Just in case..}
end;

{ Check for scheduled events that are due. }
function checkevents(t:real):integer;
var i:integer;
begin
  for i:=0 to numevents do
    with events[i]^ do
      if (active) and ( (systat.multiline and checkeventnode(i,nodes)) or (not systat.multiline) ) then  {95á10}
        if (checkeventday(i,t)) then begin
          checkevents:=i;
          if (checkpreeventtime(i,t)) or (checkeventtime(i,t)) then begin
            if (etype in ['D','E','P']) then exit;
            if ((etype='A') and (not aacs(execdata)) and (useron)) then exit;
          end;
        end;
  checkevents:=0;
end;

{ Interpret a display command. }
procedure dm(i:string; var c:char);
begin
  buf:=i;
  if (buf<>'') then begin
    c:=buf[1];
    buf:=copy(buf,2,length(buf)-1);
  end;
end;

{ Process scheduled events. }
procedure doeventstuff;
var s:string;
    e,savpap:integer;  { Saved pap }
    aaa:boolean;  { Result of allowabort }
begin
  case telluserevent of
    0:begin
        oltime:=timer;
        e:=checkevents(systat.eventwarningtime);
        if (e<>0) then begin
          telluserevent:=1;
{          nl;}
          sysoplog('[> '+date+' '+time+' - Displayed "REVENT'+cstr(e)+'" in preparation for event #'+cstr(e));
          savpap:=pap;
          aaa:=allowabort; allowabort:=FALSE;
          printf('revent'+cstr(e));
          allowabort:=aaa;
          if (nofile) then begin
            varstr:=copy(ctim(systat.eventwarningtime),4,5);
            prfmsg('COMREVT',varstr);
          end;
          pap:=savpap;
        end else
          if (checkevents(0)=0) then telluserevent:=0;
      end;
    1:begin
        oltime:=timer;
        e:=checkevents(0);
        if (e<>0) then begin
          telluserevent:=2;
          sysoplog('[> '+date+' '+time+' - Logged user off in preparation for '+
                   'event #'+cstr(e));
          prfmsg('COMEVNOW','');
          hangup:=TRUE;
        end;
      end;
  end;
end;


{ Wait for a keypress. }
procedure getkey(var c:char);
var dt,ddt:datetimerec;  { Calendar and clock fields }
    aphase,e:integer;  { Parser phase }
    abort,next,b,tf,t1,bufalready:boolean;  { Cancellation requested, Skip to the next entry, Buffer already populated }
    lightpos,
    lightcount:real;  { Timer sample }

begin
  if chatactivated then begin
    savcaps:=capson;
    savnum:=numon;
    savscroll:=scrollon;
    changedlights:=TRUE;
  end
  else changedlights:=FALSE;

  lightcount:=timer;
  lightpos:=1;

  lil:=0; 
  if (buf<>'') then begin
    c:=buf[1];
    buf:=copy(buf,2,length(buf)-1);
  end else begin
    if (not empty) then begin
      if (ch) then c:=chinkey else c:=inkey;
    end else begin
      getdatetime(tim);
      t1:=FALSE; tf:=FALSE;
      c:=#0;

      if (alert in thisuser.ac) then aphase:=1 else aphase:=0;

      while ((c=#0) and (not hangup)) do begin

       if chatactivated then begin
         if abs(timer-lightcount)>0.5 then begin
           lightpos:=lightpos+0.5;
           lightcount:=timer;
         end;
         if lightpos>1.5 then lightpos:=0.5;
         setkeys(lightpos=0.5,lightpos=1.0,lightpos=1.5);
       end;

        if (aphase<>0) then begin
         case aphase of
            1:begin sound(1000); delay(35); end;
            2:begin sound(1500); delay(40); end;
            3:begin sound(1900); delay(45); end;
            4:begin sound(2300); delay(50); end;
            5:begin sound(3400); delay(55); end;
          end;
          aphase:=aphase mod 5+1;
        end;

        if (ch) then c:=chinkey else c:=inkey;

        getdatetime(dt);
        timediff(ddt,tim,dt);
        if (systat.timeout<>-1) and
           (dt2r(ddt)>systat.timeout*60) and (c=#0) then begin
          printf('timedout');
          if (nofile) then begin
            varstr:=time;
            prfmsg('COMTOUT',varstr);
          end;
          hangup:=TRUE;
          sysoplog(#3#7+'!*!*! Time-out at '+time+' !*!*!');
        end;
        if (systat.timeoutbell<>-1) and
           (dt2r(ddt)>systat.timeoutbell*60) and (not tf) and (c=#0) then begin
          tf:=TRUE;
          outkey(^G); delay(100); outkey(^G);
        end;
        checkhangup;
      end;

      if changedlights then setkeys(savnum,savcaps,savscroll);

      nosound;
    end;
  end;
  if (checkit) then
    if (ord(c) and 128>0) then checkit:=FALSE;
  if (c<#32) then skey(c);
end;

{ Clear the display. }
procedure cls;
begin
  if okscrollback then begin
    if beforeview then begin
      dec(curscrlline);
      dec(amtscrllines);
      beforeview:=false;
    end;
    addtoscroll(wherey);
  end;  {Scrollback Shit}
  setc(7);
  if (okansi) then begin
    if (outcom) then begin
      if (okavatar) then pr(^L) else pr(#27+'[2J');
    end;
    if (wantout) then clrscr;
  end else
    outkey(^L);
  if (trapping) then writeln(trapfile,^L);
  cl(1);
  lil:=0;
end;

{ Toggle an access flag. }
function togac(c:char;var u:userrec):boolean;
Var
 r:uflags;
begin
  c:=#0;
  case c of
    'L':r:=rlogon;
    'C':r:=rchat;
    'V':r:=rvalidate;
    'B':r:=rbackspace;
    'A':r:=ramsg;
    '*':r:=rpostan;
    'P':r:=rpost;
    'E':r:=remail;
    'K':r:=rvoting;
    'M':r:=rmsg;
    '1':r:=fnodlratio;
    '2':r:=fnopostratio;
    '3':r:=fnofilepts;
    '4':r:=fnodeletion;
  end;
  togac:=FALSE;
  if (c<>#0) then begin
   if (r in u.ac) then u.ac:=u.ac-[r] else u.ac:=u.ac+[r];

   if (r in u.ac) then togac:=TRUE;
  end;
end;

{ Toggle a user access flag. }
procedure swac(var u:userrec; r:uflags);
begin
  if (r in u.ac) then
    u.ac:=u.ac-[r] else u.ac:=u.ac+[r];
end;

{ Translate an access letter into a flag. }
function tacch(c:char):uflags;
begin
  case c of
    'L':tacch:=rlogon;
    'C':tacch:=rchat;
    'V':tacch:=rvalidate;
    'B':tacch:=rbackspace;
    'A':tacch:=ramsg;
    '*':tacch:=rpostan;
    'P':tacch:=rpost;
    'E':tacch:=remail;
    'K':tacch:=rvoting;
    'M':tacch:=rmsg;
    '1':tacch:=fnodlratio;
    '2':tacch:=fnopostratio;
    '3':tacch:=fnofilepts;
    '4':tacch:=fnodeletion;
  end;
end;

{ Apply the access flag identified by a letter. }
procedure acch(c:char; var u:userrec);
begin
  swac(u,tacch(c));
end;

{ Choose between two labels using a Boolean value. }
function aonoff(b:boolean; s1,s2:string):string;
begin
  if (b) then aonoff:=s1 else aonoff:=s2;
end;

{ Format a switch as on or off. }
function onoff(b:boolean):string;
begin
  if (b) then onoff:='On ' else onoff:='Off';
end;

{ Format a Boolean as yes or no. }
function syn(b:boolean):string;
begin
  if (b) then syn:='Yes' else syn:='No ';
end;
  
{ Ask for confirmation. }
procedure pyn(b:boolean);
begin
  print(syn(b));
end;

{ Ask for confirmation. }
function yn:boolean;  (* FORCE TEN *) {MORE OF THAT PYNQ SHIT}
var c:char; n:byte;

  { Invert the selected switch. }
  procedure flip(f:byte);
  begin
    if ((n=1) and (c<>'Y')) or ((n=2) and (c<>'N')) then
      if n=1 then sprompt('[0;37;1;40m Yes [37;1;44m No [0;37;1;40m')
        else sprompt('[0;37;1;44m Yes [0;37;1;40m No ');
    if f=0 then if n=1 then n:=2 else n:=1;
  end;

begin
  if dyny then n:=1 else n:=2;
  if (not hangup) then begin
    cl(3);
    repeat
      getkey(c);
      c:=upcase(c);
      if (systat.yntype=3) and not (c in ['Y','N',^M,^N]) then flip(0);
      if (systat.yntype=3) and (c in ['Y','N']) then flip(1);
    until (c in ['Y','N',^M,^N]) or (hangup);
    if (systat.yntype=3) and (c in [^M,^N]) then
      if n=1 then c:='Y' else c:='N';
    if (dyny) and (c<>'N') then c:='Y';
    if (not dyny) and (c<>'Y') then c:='N';
    if (c='Y') then begin
      if systat.yntype<>3 then begin
        print('Yes'); nl;
      end else nl;
      yn:=TRUE;
    end else begin
      if systat.yntype<>3 then begin
        print('No');
      end else nl;
      yn:=FALSE;
    end;
    if (hangup) then yn:=FALSE;
  end;
  dyny:=FALSE;
end;

{ Ask for confirmation. }
function pynq(s:string):boolean;
begin
  ynq(s);
  pynq:=yn;
end;

{ Read a key from the permitted set. }
procedure onek(var c:char; ch:string);
var s:string;
begin
  repeat
    if (not (onekey in thisuser.ac)) and (not forceonek) then begin
      input(s,3);
      if length(s)>=1 then c:=s[1] else
        if (s='') and (pos(^M,ch)<>0) then c:=^M else
          c:=' ';
    end else begin
      getkey(c);
      c:=upcase(c);
    end;
  until (pos(c,ch)>0) or (hangup);
  if (hangup) then c:=ch[1];
  if (onekey in thisuser.ac) or (forceonek) then begin
    if (onekda) then
      if (c in [#13,#32..#255]) then begin
        outkey(c);
        if (trapping) then write(trapfile,c);
      end;
    if (onekcr) then nl;
  end;
  forceonek:=FALSE;
  onekcr:=TRUE;
  onekda:=TRUE;
end;

{ Center text in the available width. }
function centre(s:string):string;
var i,j:integer;
begin
  if (pap<>0) then nl;
  if (s[1]=#2) then s:=copy(s,2,length(s)-1);
  i:=length(s); j:=1;
  while (j<=length(s)) do begin
    if s[j]=#3 then begin
      dec(i,2);
      inc(j);
    end;
    inc(j);
  end;
  if i<thisuser.linelen then
    s:=copy('                                               ',1,
      (thisuser.linelen-i) div 2)+s;
  centre:=s;
end;

{ Wait for a keypress. }
procedure wkey(var abort,next:boolean);
var c:char;
begin
 If (Empty) then Exit;
 if ((abort) or (hangup)) then exit;

  getkey(c);
  case upcase(c) of
  'X',' ',^C,^X,^K:abort:=TRUE;
          'N',^N:begin abort:=TRUE; next:=TRUE; end;
          'P',^S:getkey(c);
  end;
  if (not allowabort) then begin abort:=FALSE; next:=FALSE; end;
  if (abort) then begin com_purge_tx; prfmsg('COMABORT',''); end;
end;

{ Format a time interval. }
function ctim(rl:real):string;
var h,m,s:string;
begin
  s:=tch(cstr(trunc(rl-int(rl/60.0)*60.0)));
  m:=tch(cstr(trunc(int(rl/60.0)-int(rl/3600.0)*60.0)));
  h:=cstr(trunc(rl/3600.0));
  if (length(h)=1) then h:='0'+h;
  ctim:=h+':'+m+':'+s;

  ctim:=cstr((trunc(int(rl/60.0)-int(rl/3600.0)*60.0))+(60*(trunc(rl/3600.0))));
end;

{ Return the caller's remaining time. }
function tlef:string;
begin
  tlef:=ctim(nsl);
end;

{ Format a time interval. }
function longtim(dt:datetimerec):string;
var s:string;
    d:integer;

  { Append a nonzero duration with its unit. }
  procedure ads(comma:boolean; i:integer; lab:string);
  begin
    if (i<>0) then begin
      s:=s+cstrl(i)+' '+lab;
      if (i<>1) then s:=s+'s';
      if (comma) then s:=s+', ';
    end;
  end;

begin
  s:='';
  with dt do begin
    d:=day;
    if (d>=7) then begin
      ads(TRUE,d div 7,'week');
      d:=d mod 7;
    end;
    ads(TRUE,d,'day');
    ads(TRUE,hour,'hour');
    ads(TRUE,min,'minute');
    ads(FALSE,sec,'second');
  end;
  if (s='') then s:='0 seconds';
  if (copy(s,length(s)-1,2)=', ') then s:=copy(s,1,length(s)-2);
  longtim:=s;
end;

{ Convert a date and time to a numeric value. }
function dt2r(dt:datetimerec):real;
begin
  with dt do dt2r:=day*86400.0+hour*3600.0+min*60.0+sec;
end;

{ Decode a numeric date and time. }
procedure r2dt(r:real; var dt:datetimerec);
begin
  with dt do begin
    day:=trunc(r/86400.0); r:=r-(day*86400.0);
    hour:=trunc(r/3600.0); r:=r-(hour*3600.0);
    min:=trunc(r/60.0); r:=r-(min*60.0);
    sec:=trunc(r);
  end;
end;

{ Calculate the time between timestamps. }
procedure timediff(var dt:datetimerec; dt1,dt2:datetimerec);
begin
  with dt do begin
    day:=dt2.day-dt1.day;
    hour:=dt2.hour-dt1.hour;
    min:=dt2.min-dt1.min;
    sec:=dt2.sec-dt1.sec;

    if (day<0) then day:=1;
    if (hour<0) then begin inc(hour,24); dec(day); end;
    if (min<0) then begin inc(min,60); dec(hour); end;
    if (sec<0) then begin inc(sec,60); dec(min); end;
  end;
end;

{ Read the system date and time. }
procedure getdatetime(var dt:datetimerec);
var w1,w2,w3,w4:word;
begin
  gettime(w1,w2,w3,w4);
  with dt do begin
    day:=daynum(date);
    hour:=w1;
    min:=w2;
    sec:=w3;
  end;
end;

{ Convert a number to text. }
function cstrl(li:longint):string;
var c:string;
begin
  str(li,c);
  cstrl:=c;
end;

{ Convert a number to text. }
function cstrr(rl:real; base:integer):string;
var i:integer;
    s:string;
    r1,r2:real;
begin
  if (rl<=0.0) then cstrr:='0'
  else begin
    r1:=ln(rl)/ln(1.0*base);
    r2:=exp(ln(1.0*base)*(trunc(r1)));
    s:='';
    while (r2>0.999) do begin
      i:=trunc(rl/r2);
      s:=s+copy('0123456789ABCDEF',i+1,1);
      rl:=rl-i*r2;
      r2:=r2/(1.0*base);
    end;
    cstrr:=s;
  end;
end;

{ Process display codes while writing text. }
procedure printacr(s:string; var abort,next:boolean);
var org:string;
    p,op,rp,rop,nca:integer;  { Operation code }
    okdoit,sram,turnoff:boolean;  { Action permitted, Sram flag, Disable after processing }

  { Draw a framed heading. }
  procedure doboxedtitle(s:string);
  const B_UL='Ö'; B_UR='·'; B_LL='Ó'; B_LR='½';
        B_TOP='Ä'; B_BOT='Ä'; B_LFT='º'; B_RGT='º';
  var b:array[0..7] of char;
      x,numsp:integer;  { Space count }
      i:string;

    { Write formatted text. }
    function ritr(c:char; l:integer):string;
    var s:string;
        i:integer;
    begin
      s:='';
      for i:=1 to l do s:=s+c;
      ritr:=s;
    end;

  begin
    i:=s;
    if (i[length(i)]=#1) then i:=copy(i,1,length(i)-1);
    if (okansi) then
      for x:=0 to 7 do
        case x of
          0:b[x]:=B_UL;   1:b[x]:=B_UR;   2:b[x]:=B_LL;  3:b[x]:=B_LR;
          4:b[x]:=B_TOP;  5:b[x]:=B_BOT;  6:b[x]:=B_LFT; 7:b[x]:=B_RGT;
        end
    else
      for x:=0 to 7 do
        case x of
          0:b[x]:='.';  1:b[x]:='.';  2:b[x]:='`';  3:b[x]:='''';
          4:b[x]:='-';  5:b[x]:='-';  6:b[x]:=':';  7:b[x]:=':';
        end;
    numsp:=(thisuser.linelen div 2)-((lenn(i)+4) div 2);
    printacr(#3#4+ritr(#32,numsp)+b[0]+ritr(b[4],lenn(i)+2)+b[1],abort,next);
    printacr(#3#4+ritr(#32,numsp)+b[6]+' '+#3#3+i+#3#4+' '+b[7],abort,next);
    printacr(#3#4+ritr(#32,numsp)+b[2]+ritr(b[5],lenn(i)+2)+b[3]+#3#1,abort,next);
  end;

begin
  if ((allowabort) and (abort)) then exit;

  if (s[length(s)]=#1) then
    if (copy(s,length(s)-1,1)<>#3) then s:=copy(s,1,length(s)-1);

  okdoit:=TRUE; abort:=FALSE; nopfile:=FALSE;
  turnoff:=(s[length(s)]=#29);

  CheckHangup;

  if (pos(^[,s)>0) or (reading_a_msg) then begin
    PrintStr(s,TRUE,false,abort,next); (* false used to be true 96b3 *)
    if ((not turnoff) and (not croff)) then begin
      nl;
      if (trapping) then writeln(trapfile);
    end;
    croff:=FALSE;
    exit;
  end else
  if (s[1]=#2) then begin
    PrintStr(centre(s),TRUE,false,abort,next); (* see above *)
    if (not turnoff) then nl;
    croff:=FALSE; exit;
  end else
  if (length(s)>=3) and (copy(s,1,3)=BOXEDTITLE) then begin
    doboxedtitle(copy(s,4,length(s)-3));
    croff:=FALSE; exit;
  end else begin
    PrintStr(s,TRUE,false,abort,next); (* see above *)
    if (abort) then begin curco:=255-curco; cl(1); end;

    if ((not croff) and (not turnoff)) then
      if (not abort) then nl;
  end;
  croff:=FALSE;
end;

{ Display a text file to the caller. }
Procedure pfl(fn:string; var abort,next:boolean; cr:boolean);
Var fil:text;  { Stream for sqoutsp }
    ofn:string;
    ls:string[255];
    ctrlcount,i,ps:integer;  { Control character count }
    c:char;
    oldpause,oaa:boolean;  { Saved pause, Result of allowabort }

begin
  printingfile:=TRUE;
  oaa:=allowabort;
  allowabort:=TRUE;
  abort:=FALSE; next:=FALSE;
{  if (not allowabort) then begin
    abort:=FALSE; next:=FALSE;
  end;}
  oldpause:=(pause in thisuser.ac);
  nofile:=FALSE;
  if (not hangup) then begin
    assign(fil,sqoutsp(fn));
    {$I-} reset(fil); {$I+}
    if (ioresult<>0) then nofile:=TRUE
    else begin
      abort:=FALSE;
      while ((not eof(fil)) and (not nofile) and
             (not abort) and (not hangup)) do begin
        ps:=0;
        ctrlcount:=0;
        repeat
          inc(ps);
          read(fil,ls[ps]);
          If (ls[ps]='#') or (ls[ps]='|') or (ls[ps]='@') then inc(ctrlcount);
        until ((ls[ps]=^M) or (ctrlcount=5) or (ps=200) or (eof(fil)) or (hangup));

        if ((ls[ps]=^C) or (ls[ps]='@') or (ls[ps]='#') or (ls[ps]='|')) and (not eof(fil)) then begin
          inc(ps);
          read(fil,ls[ps]);
          if (ls[ps-1]='#') or (ls[ps-1]='|') then begin
            inc(ps);
            read(fil,ls[ps]);
          end;
        end;

        ls[0]:=chr(ps);
        if (ls[ps]=^M) then begin
          if (not eof(fil)) then read(fil,c);
          ls[0]:=chr(ps-1);
        end else
          croff:=TRUE;
        if (pos(^[,ls)<>0) then ctrljoff:=TRUE;

        printacr(ls,abort,next);
      end;
      close(fil);
{      if (abort) then nl;}
    end;
  end;
  if (oldpause) then thisuser.ac:=thisuser.ac+[pause];

  allowabort:=oaa;
  blockabort:=FALSE;
  printingfile:=FALSE;
  ctrljoff:=FALSE;
  curco:=255-curco; cl(1);
  redrawforansi;
end;

{ Check whether the file exists. }
function exist(fn:string):boolean;
var srec:searchrec;  { DOS directory search result }
begin
  findfirst(sqoutsp(fn),anyfile,srec);
  exist:=(doserror=0);
end;

{ Display a text file to the caller. }
procedure printfile(fn:string);
var s:string;
    year,month,day,dayofweek:word;  { Calendar fields }
    i,j:integer;
    abort,next:boolean;  { Cancellation requested, Skip to the next entry }
begin
  fn:=allcaps(fn); s:=fn;
  if (copy(fn,length(fn)-3,4)='.ANS') then begin
    if (exist(copy(fn,1,length(fn)-4)+'.AN1')) then
      repeat
        i:=random(10);
        if (i=0) then
          fn:=copy(fn,1,length(fn)-4)+'.ANS'
        else
          fn:=copy(fn,1,length(fn)-4)+'.AN'+cstr(i);
      until (exist(fn));

    getdate(year,month,day,dayofweek);
    s:=fn; s[length(s)-1]:=chr(dayofweek+48);
    if (exist(s)) then fn:=s;
  end;
  pfl(fn,abort,next,TRUE);
end;

{ Display a text file to the caller. }
procedure printf(fn:string);              { see if an *.ANS file is available }
var ffn,ps,ns,es:string;                  { if you have ansi graphics invoked }
    i,j:integer;
begin
  nofile:=TRUE;
  fn:=sqoutsp(fn);
  if (fn='') then exit;
  if (pos('\',fn)<>0) then j:=1
  else begin
    j:=2;
    fsplit(fexpand(fn),ps,ns,es);
    if (not exist(systat.TextPath+ns+'.*')) then
      if (not exist(systat.SystemPath+ns+'.*')) then exit;
  end;
  for i:=1 to j do begin
    ffn:=fn;
    if ((pos('\',fn)=0) and (pos(':',fn)=0)) then
      case i of
        1:ffn:=systat.TextPath+ffn;
        2:ffn:=systat.SystemPath+ffn;
      end;
    ffn:=fexpand(ffn);
    if (pos('.',fn)<>0) then printfile(ffn)
    else begin
      if (okavatar) and (exist(ffn+'.avt')) then printfile(ffn+'.avt')
      else if (okansi) and (exist(ffn+'.ans')) then printfile(ffn+'.ans');
      if (nofile) then
        if (thisuser.linelen<80) and (exist(ffn+'.40c')) then
          printfile(ffn+'.40c')
        else
          if (exist(ffn+'.msg')) then printfile(ffn+'.msg');
    end;
    if (not nofile) then exit;
  end;
end;

{ Process local sysop hotkeys. }
procedure skey(c:char);   (* Global user keys *) (* WHY IS THIS COMMENTED *)
var ddt,dt:datetimerec;   (* LETS THROW A WHO'S ONLINE GLOBAL HERE *)
    s:string;
    savpap:integer;  { Saved pap }
    bb:byte;
begin
  case c of
   ^D,^E,^F,^R:
      if (macok) and (buf='') then dm(' '+macros.macro[pos(c,^D^E^F^R)],c);
   ^T:begin
        bb:=curco;
        savpap:=pap;
    {   nl; }

(*      if (useron) then
 *        sprint('^M'+#3+chr(systat.sysopcolor)+systat.bbsname+
 *          ' ('+systat.bbsphone+')');
 *
 *      if (useron) then begin
 *        s:='^M'+#3+chr(systat.sysopcolor)+systat.bbsname;
 *        if (fidor.net<>0) then s:=s+', '+cstr(fidor.zone)+':'+
 *          cstr(fidor.net)+'/'+cstr(fidor.node)+'.'+cstr(fidor.point);
 *        s:=s+' ('+systat.bbsphone+')';
 *        sprint(s);
 *      end;
 *)
{       nl;}
        varstr:=dat; prfmsg('COMDTIM',varstr);
(*
 *      if (useron) then begin
 *        sprint(#3#0+'Logged on..: '+#3#5+
 *        r2dt(nsl,dt);
 *        sprint(#3#0+'Time left..: '+#3#5+longtim(dt));
 *        getdatetime(dt);
 *        timediff(ddt,timeon,dt);
 *        sprint(#3#0+'Time on....: '+#3#5+longtim(ddt));
 *      end;
 *)
{       nl;}
        pap:=savpap; curco:=bb; sdc;
      end;
 #127:c:=#8;
  end;
end;

{ Check the current position. }
function checkpos(confnum:integer; s:string):boolean; {IS THIS USELESS NOW?}
var l,j:integer; t:boolean;
begin
  t:=false;
  if pos('C'+cstr(Confnum),s) > 0 then begin
    l:=pos('C'+cstr(confnum),s);
    j:=l+length(cstr(confnum))+1;
    if not (s[j] in ['0'..'9']) then t:=true;
  end;
  checkpos:=t;
end;


{ Evaluate the access condition for this caller. }
function confacs(confnum:integer; s:string):boolean;   {12/27/92}
begin
  s:=allcaps(s);
{  if checkpos(confnum,s) then confacs:=true else }    {iM Test 95á6}
  if pos('C'+cstr(confnum),s) > 0 then confacs:=true else
    if pos('C0',s) > 0 then confacs:=true else
      confacs:=false;
end;

{ Evaluate the access condition for this caller. }
function aacs1(u:userrec; un:integer; s:string):boolean;
var s1,s2:string;
    p1,p2,i,j:integer;
    c,c1,c2:char;
    b:boolean;

  { Read the remainder of the expression. }
  procedure getrest;
  begin
    s1:=c;
    p1:=i;
    if ((i<>1) and (s[i-1]='!')) then begin s1:='!'+s1; dec(p1); end;
(*    {iM Test - 95á6}
    If (c in ['C']) then begin
      If (s[i+1] in ['M','F']) then begin s1:=s1+s[i+1]; Inc(i); End;
    End;
    {iM Test End.}    *)

    if (c in ['C','F','G','R','V','X']) then begin {95á6 added C}
      s1:=s1+s[i+1];
      inc(i);
    end else begin
      j:=i+1;
      repeat
        if (s[j] in ['0'..'9']) then begin
          s1:=s1+s[j];
          inc(j);
        end;
      until ((j>length(s)) or (not (s[j] in ['0'..'9'])));
      i:=j-1;
    end;
    p2:=i;
  end;

  { Test an access argument. }
  function argstat(s:string):boolean;
  var vs:string;  { Numeric input }
      year,month,day,dayofweek,hour,minute,second,sec100:word;  { Calendar fields, Clock fields }
      workconf:char;  { Current conference }
      vsi:integer;
      boolstate,res:boolean;  { Boolstate flag, Reserved space }
      msgonly,fileonly:boolean;  { Limit to message areas, Limit to file areas }
  begin
    boolstate:=(s[1]<>'!');
    if (not boolstate) then s:=copy(s,2,length(s)-1);
    vs:=copy(s,2,length(s)-1); vsi:=value(vs);
    case s[1] of
      'A':res:=(ageuser(u.bday)>=vsi);
      'B':res:=((value(connectspd)>=value(vs+'00')) or (spd='KB'));
      'C':begin     (* Conf Acs, does nothing *)
            res:=true;
          end;

      'D':res:=(u.dsl>=vsi);
      'F':begin
            with u do begin
              if (fnopostratio in ac) or AacsSystatPCR then ar:=ar+['@']
              else begin
                if loggedon>0 then begin
                  if (msgpost>0) and (postratio[sl]>0) then
                    if (msgpost div loggedon)>=(10 div postratio[sl]) then
                      ar:=ar+['@'] else ar:=ar-['@']
                    else if (postratio[sl]<=0) or (loggedon<(10 div postratio[sl])) then ar:=ar+['@'];
                end
                else ar:=ar+['@'];
              end;
            end;
            res:=(upcase(vs[1]) in u.ar);
          end;
      'G':res:=(u.sex=upcase(vs[1]));
      'H':begin
            gettime(hour,minute,second,sec100);
            res:=(hour=vsi);
          end;
      'N':res:=(NodeNumber=vsi);        {iM Test}
      'O':res:=(currentsystem=vsi);
      'P':res:=(u.filepoints>=vsi);
      'R':res:=(tacch(upcase(vs[1])) in u.ac);
      'S':res:=(u.sl>=vsi);
      'T':res:=(trunc(nsl) div 60>=vsi);
      'U':res:=(un=vsi);
      'V':res:=((u.sl>systat.newsl) or (u.dsl>systat.newdsl) or
           ((systat.newsl=systat.autosl) and (systat.newdsl=systat.autodsl)));
      'W':begin
            getdate(year,month,day,dayofweek);
            res:=(dayofweek=ord(s[1])-48);
          end;
      'Y':res:=(trunc(timer) div 60>=vsi);
    end;
    if (not boolstate) then res:=not res;
    argstat:=res;
  end;

begin
  s:=allcaps(s);
  i:=0;
  while (i<length(s)) do begin
    inc(i);
    c:=s[i];
    if (c in ['A'..'Z']) and (i<>length(s)) then begin
      getrest;
      b:=argstat(s1);
      delete(s,p1,length(s1));
      if (b) then s2:='^' else s2:='%';
      insert(s2,s,p1);
      dec(i,length(s1)-1);
    end;
  end;
  s:='('+s+')';
  while (pos('&',s)<>0) do delete(s,pos('&',s),1);
  while (pos('^^',s)<>0) do delete(s,pos('^^',s),1);
  while (pos('(',s)<>0) do begin
    i:=1;
    while ((s[i]<>')') and (i<=length(s))) do begin
      if (s[i]='(') then p1:=i;
      inc(i);
    end;
    p2:=i;
    s1:=copy(s,p1+1,(p2-p1)-1);
    while (pos('|',s1)<>0) do begin
      i:=pos('|',s1);
      c1:=s1[i-1]; c2:=s1[i+1];
      s2:='%';
      if ((c1 in ['%','^']) and (c2 in ['%','^'])) then begin
        if ((c1='^') or (c2='^')) then s2:='^';
        delete(s1,i-1,3);
        insert(s2,s1,i-1);
      end else
        delete(s1,i,1);
    end;
    while(pos('%%',s1)<>0) do delete(s1,pos('%%',s1),1);   {leave only "%"}
    while(pos('^^',s1)<>0) do delete(s1,pos('^^',s1),1);   {leave only "^"}
    while(pos('%^',s1)<>0) do delete(s1,pos('%^',s1)+1,1); {leave only "%"}
    while(pos('^%',s1)<>0) do delete(s1,pos('^%',s1),1);   {leave only "%"}
    delete(s,p1,(p2-p1)+1);
    insert(s1,s,p1);
  end;
  aacs1:=(not (pos('%',s)<>0));
end;

{ Evaluate the access condition for this caller. }
function aacs(s:string):boolean;
begin
  AacsSystatPCR:=aacs1(thisuser,usernum,systat.nopostratio);
  aacs:=aacs1(thisuser,usernum,s);
end;

{ load account "i" if i<>usernum; else use "thisuser" account }
{ Read a user record by number. }
procedure loadurec(var u:userrec; i:integer);
var ufo:boolean;  { User file was open }
begin
  ufo:=(filerec(UserF).mode<>fmclosed);
  if (i<>usernum) then begin
    if (not ufo) then reset(UserF);
    seek(UserF,i);
    read(UserF,u);
    if (not ufo) then close(UserF);
  end
  else u:=thisuser;
end;

{ save account "i" if i<>usernum; save data into "thisuser" account if same }
{ Write the user record back to disk. }
procedure saveurec(u:userrec; i:integer);
var ufo:boolean;  { User file was open }
begin
  ufo:=(filerec(UserF).mode<>fmclosed);
  if (not ufo) then reset(UserF);
  seek(UserF,i); write(UserF,u);
  if (i=usernum) then thisuser:=u;
  if (not ufo) then close(UserF);
end;

{ Read a keyboard selection. }
function GIMMEKEY(var where:boolean) : Char;
var
  c:char;
  dick:boolean;
begin           {if WHERE is true then the key comes from the COMport}
                {ELSE if WHERE is FALSE then the key comes from the KEYBOARD}
  dick:=true;
  repeat
    if incom then dick:=com_rx_empty;
  until (not dick) or (KEYPRESSED);
  if (not com_rx_empty) and (incom) then begin
    where:=true;
    gimmekey:=com_rx;
  end else if keypressed then begin
    where:=false;
    c:=readkey;
    if ((c=#0) and (keypressed)) then begin
      c:=readkey;
      if (C<>#80) and (c<>#72) then begin
        skey1(c);
        if (c=#68) then c:=#1 else c:=#0;
        if (buf<>'') then begin
          c:=buf[1];
          buf:=copy(buf,2,length(buf)-1);
        end;
      end else gimmekey:=c;
    end else gimmekey:=c;
  end;
end;
{************************************************}

{ Read an extended selection. }
function GIMMEKEY2(var where:boolean) : Char;
var
  dick:boolean;
begin           {if WHERE is true then the key comes from the COMport}
                {ELSE if WHERE is FALSE then the key comes from the KEYBOARD}
  dick:=true;
  repeat
    if (incom) then dick:=com_rx_empty;
  until (not dick) or (KEYPRESSED);
   if (not com_rx_empty) and (incom) then begin
    where:=true;
    gimmekey2:=com_rx;
  end else if keypressed then begin
    where:=false;
    gimmekey2:=readkey;
  end;
end;
{************************************************}

{ Write directly to the screen. }
procedure fastwrite (s:string);
var i : byte;
begin
  if (outcom) and (not localioonly) then
    for i:=1 to length(s) do com_tx(s[i]);
  for i:=1 to length(s) do lpromptc(s[i]);
end;

{***************************************************************}
{                COSMETIC SHIT NOW FOLLOWS, RICK CODE           }
{***************************************************************}

{ Draw a bar display. }
procedure bars(stg:string);
var num:byte; fuck:string;  { Entry number }
begin
  if okansi then begin
    fuck:='';
    for num:=1 to (length(stg)+2) do fuck:=fuck+'Ü';
    print('[36;1m'+fuck);
    fuck:=' '+stg+' ';
    print('[0;44;36m'+fuck+'[0;40m'); fuck:='';
    for num:=1 to (length(stg)+2) do fuck:=fuck+'ß';
    print('[0;40;36m'+fuck);
    fastwrite('[0;40m');
  end else begin
    fuck:='Ú'; for num:=1 to (length(stg)+2) do fuck:=fuck+'Ä'; fuck:=fuck+'¿';
    fastwrite(fuck); nl; fuck:='';
    fuck:='³ '+stg+' ³';
    fastwrite(fuck); nl; fuck:='';
    fuck:='À'; for num:=1 to (length(stg)+2) do fuck:=fuck+'Ä'; fuck:=fuck+'Ù';
    fastwrite(fuck); nl; fuck:='';
  end;
end;

{ Draw a multicolored bar. }
procedure lsdbars(stg:string);
var num:byte; fuck:string;  { Entry number }
begin
  if okansi then begin
    fuck:='';
    for num:=1 to (length(stg)+2) do fuck:=fuck+'Ü';
    print('[37;1m'+fuck);
    fuck:=' '+stg+' ';
    print('[0;47;34m'+fuck+'[0;40m'); fuck:='';
    for num:=1 to (length(stg)+2) do fuck:=fuck+'ß';
    print('[1;40;30m'+fuck);
    fastwrite('[0;40m');
  end
  else begin
    fuck:='Ú'; for num:=1 to (length(stg)+2) do fuck:=fuck+'Ä'; fuck:=fuck+'¿';
    fastwrite(fuck); nl; fuck:='';
    fuck:='³ '+stg+' ³';
    fastwrite(fuck); nl; fuck:='';
    fuck:='À'; for num:=1 to (length(stg)+2) do fuck:=fuck+'Ä'; fuck:=fuck+'Ù';
    fastwrite(fuck); nl; fuck:='';
  end;
end;

{ Draw the upper border. }
procedure writetop(i:string);
begin
  if i='' then begin
    sprint(#3#9+'ÕÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍ¸');
  end else begin
    i:=(#3#9+'ÕÍÍ'+#3#0+'þ '+#3#1+i+#3#0+' þ'+#3#9);
    while (length(stripcolor(i)))<=77 do i:=(i+'Í');
    i:=(i+'¸');
    sprint(i);
  end;
end;

{ Draw a text box. }
procedure writebox(i:string);
begin
  i:=i + #27 + '[' + (cstr(75-length(stripcolor(i))) + 'C' );    {iM Test 95á6}
  sprint(#3#9+'³ '+i+#3#9' ³');
end;

{ Draw the lower border. }
procedure writebottom;
begin
  sprint(#3#9+'ÔÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍ¾');
end;

{MSG File Procedures Begin Here}

{ Look up a substitution value. }
procedure getvar(var varstr,thevar:string);
var c:char; done:boolean; lv,count:integer;  { Loop exit flag, Argument to delete, Number of entries }
begin
  thevar:=''; done:=false; count:=1;
  if ((length(varstr)>0) and (varstr<>' ')) then begin
    repeat
      c:=varstr[count];
      if (c='~') or (count>length(varstr)) then done:=true else thevar:=thevar+c;
      inc(count);
    until done;
    lv:=length(thevar);
    delete(varstr,1,lv+1);
  end;
end;

{ Process embedded string codes. }
procedure procstr(rawstr:string; var varstr,newstr:string);
var tempstr,newvar,space:string; numspace,place,size,i:integer; found:boolean;  { Argument to getvar, Numeric input, Space count, Argument to delete, File size in bytes, Match located }
begin
  found:=true;
  repeat
    if (pos('%BR%',rawstr) > 0) then begin
      place:=pos('%BR%',rawstr);
      delete(rawstr,place,4);
      insert('}',rawstr,place);
    end else found:=false;
  until not found;
  found:=true;
  repeat
    if (pos('%VAR%',rawstr) > 0) then begin
      place:=pos('%VAR%',rawstr);
      size:=length(rawstr); space:='00'; numspace:=0;
      if ((place+5) <= (size-3)) then begin
        if rawstr[place+5]='`' then begin
          space:=copy(rawstr,place+6,2);
          numspace:=value(space);
        end;
      end;
      getvar(varstr,newvar);
      if (numspace>0) then begin
        space:='';
        if (numspace>length(stripcolor(newvar))) then begin
          for i:=1 to (numspace-(length(stripcolor(newvar)))) do space:=space+' ';
          newvar:=newvar+space;
        end else if (numspace<length(stripcolor(newvar))) then newvar[0]:=chr(numspace);
        delete(rawstr,place,8);
      end else delete(rawstr,place,5);
      insert(newvar,rawstr,place);
      newstr:=rawstr;
    end else begin
      newstr:=rawstr;
      found:=false;
    end;
  until not found;
end;

{ Format a message with substitutions. }
function prfmsg1(msgfilnam,which:string; varstr:string):boolean;
var msgfile:text; open,found,done,abort,next:boolean;  { Loop control, cancellation and selection state }
    compstr,instr,str1,str2:string;  { Result of instr, Source string }
    lwhich:integer;  { Line selection }
begin
  prfmsg1:=false;
  assign(msgfile,start_dir+'\'+msgfilnam+'.MSG');
  reset(msgfile);
  found:=false; open:=false;
  repeat
    readln(msgfile,instr);
    lwhich:=length(which); compstr:=instr;
    compstr[0]:=chr(lwhich);
    if (compstr=which) and (instr[lwhich+1]=' ') then found:=true;
  until eof(msgfile) or found;

  if found then begin
    done:=false; abort:=false; next:=false;
    if (pos('{',instr) > 0) then begin
      str1:=instr; delete(str1,1,(pos('{',instr))); open:=true;
      if (pos('}',str1)=0) then begin
        procstr(str1,varstr,str2);
        printacr(str2,abort,next);
        if abort then begin
          done:=true;
          prfmsg1:=true;
        end;
      end else begin
        delete(str1,(pos('}',str1)),(length(str1)));
        procstr(str1,varstr,str2);
        if (str2[1]='ë') then begin  (* External File Support *)
          delete(str2,1,1);          (* Must be all on one line *)
          printf(str2);              (* ie: HELLO {ëC:\HI.TXT} *)
        end else sprompt(str2);
        done:=true;
      end;
    end;
    if ((not done) and (not abort)) then repeat
      readln(msgfile,instr);
      if ((open=FALSE) and (pos('{',instr)>0)) then begin
        str1:=instr; delete(str1,1,(pos('{',instr))); instr:=str1;
      end;
      if (pos('}',instr)=0) then begin
        procstr(instr,varstr,str2);
        printacr(str2,abort,next);
        if abort then begin
          done:=true;
          prfmsg1:=true;
        end;
      end else begin
        delete(instr,(pos('}',instr)),(length(instr)));
        procstr(instr,varstr,str2);
        sprompt(str2);
        done:=true;
      end;
    until (eof(msgfile)) or (done) or (abort);
  end else sprint(#3#7+'*** ERROR: System Message '+which+' Not Found In Message Files!');
  close(msgfile);
end;

{MSG File->Variable Procedures Begin Here}

{ Retrieve message text. }
function getmsg1(msgfilnam,which:string; varstr:string):string;
var msgfile:text; open,found,done:boolean; compstr,instr,str1,str2:string;  { Loop control, cancellation and selection state }
    lwhich:integer;  { Line selection }
begin
  assign(msgfile,start_dir+'\'+msgfilnam+'.MSG');
  reset(msgfile);
  found:=false; open:=false;
  repeat
    readln(msgfile,instr);
    lwhich:=length(which); compstr:=instr;
    compstr[0]:=chr(lwhich);
    if (compstr=which) and (instr[lwhich+1]=' ') then found:=true;
  until eof(msgfile) or found;

  if found then begin
    done:=false;
    if (pos('{',instr) > 0) then begin
      str1:=instr; delete(str1,1,(pos('{',instr))); open:=true;
      if (pos('}',str1)=0) then begin
        procstr(str1,varstr,str2);
        getmsg1:=str2;
        done:=true;
      end else begin
        delete(str1,(pos('}',str1)),(length(str1)));
        procstr(str1,varstr,str2);
        getmsg1:=str2;
        done:=true;
      end;
    end;
  end else sprint(#3#7+'*** ERROR: System Message '+which+' Not Found In Message Files!');
  close(msgfile);
end;

{ Print a formatted message. }
procedure prfmsg(which:string; varstr:string);
var tv,tempfil:string; junk:boolean;  { Argument to prfmsg1 }
begin
  tv:=copy(which,1,2); tempfil:='';
  if (tv='AM') then tempfil:='REVOMSG'  else
  if (tv='AN') then tempfil:='REVOMSG'  else
  if (tv='AR') then tempfil:='REVARCS'  else
  if (tv='CA') then tempfil:='REVGAMES' else
  if (tv='CF') then tempfil:='REVCONFG' else
  if (tv='CO') then tempfil:='REVELATE' else
  if (tv='CU') then tempfil:='REVCONFG' else
  if (tv='DO') then tempfil:='REVGAMES' else
  if (tv='FB') then tempfil:='REVFILE'  else
  if (tv='FS') then tempfil:='REVMISC'  else
  if (tv='LO') then tempfil:='REVLOGIN' else
  if (tv='LT') then tempfil:='REVGAMES' else
  if (tv='MB') then tempfil:='REVMSG'   else
  if (tv='MN') then tempfil:='REVMENUS' else
  if (tv='MS') then tempfil:='REVMISC'  else
  if (tv='ND') then tempfil:='REVELATE' else
  if (tv='NU') then tempfil:='REVNEW'   else
  if (tv='NV') then tempfil:='REVNEW'   else
  if (tv='ON') then tempfil:='REVOMSG'  else
  if (tv='OS') then tempfil:='REVCONFG' else
  if (tv='QW') then tempfil:='REVMSG'   else
  if (tv='RE') then tempfil:='REVELATE' else
  if (tv='RU') then tempfil:='REVOMSG'  else
  if (tv='TT') then tempfil:='REVMISC'  else
  if (tv='UC') then tempfil:='REVCONFG' else
  if (tv='UE') then tempfil:='REVCONFG' else
  if (tv='WA') then tempfil:='REVOMSG'  else
  tempfil:='REVELATE';
  junk:=prfmsg1(tempfil,which,varstr);
end;

{ Print a message with arguments. }
function prfmsga(which:string; varstr:string):boolean;
var tv,tempfil:string; junk:boolean;  { Argument to prfmsg1 }
begin
  prfmsga:=false;
  tv:=copy(which,1,2); tempfil:='';
  if (tv='AM') then tempfil:='REVOMSG'  else
  if (tv='AN') then tempfil:='REVOMSG'  else
  if (tv='AR') then tempfil:='REVARCS'  else
  if (tv='CA') then tempfil:='REVGAMES' else
  if (tv='CF') then tempfil:='REVCONFG' else
  if (tv='CO') then tempfil:='REVELATE' else
  if (tv='CU') then tempfil:='REVCONFG' else
  if (tv='DO') then tempfil:='REVGAMES' else
  if (tv='FB') then tempfil:='REVFILE'  else
  if (tv='FS') then tempfil:='REVMISC'  else
  if (tv='LO') then tempfil:='REVLOGIN' else
  if (tv='LT') then tempfil:='REVGAMES' else
  if (tv='MB') then tempfil:='REVMSG'   else
  if (tv='MN') then tempfil:='REVMENUS' else
  if (tv='MS') then tempfil:='REVMISC'  else
  if (tv='ND') then tempfil:='REVELATE' else
  if (tv='NU') then tempfil:='REVNEW'   else
  if (tv='NV') then tempfil:='REVNEW'   else
  if (tv='ON') then tempfil:='REVOMSG'  else
  if (tv='OS') then tempfil:='REVCONFG' else
  if (tv='QW') then tempfil:='REVMSG'   else
  if (tv='RE') then tempfil:='REVELATE' else
  if (tv='RU') then tempfil:='REVOMSG'  else
  if (tv='TT') then tempfil:='REVMISC'  else
  if (tv='UC') then tempfil:='REVCONFG' else
  if (tv='UE') then tempfil:='REVCONFG' else
  if (tv='WA') then tempfil:='REVOMSG'  else
  tempfil:='REVELATE';
  prfmsga:=prfmsg1(tempfil,which,varstr);
end;

{ Look up message text. }
function getmsg(which:string; varstr:string):string;
var tv,tempfil:string;  { Argument to getmsg1 }
begin
  tv:=copy(which,1,2); tempfil:='';
  if (tv='AM') then tempfil:='REVOMSG'  else
  if (tv='AN') then tempfil:='REVOMSG'  else
  if (tv='AR') then tempfil:='REVARCS'  else
  if (tv='CA') then tempfil:='REVGAMES' else
  if (tv='CF') then tempfil:='REVCONFG' else
  if (tv='CO') then tempfil:='REVELATE' else
  if (tv='CU') then tempfil:='REVCONFG' else
  if (tv='DO') then tempfil:='REVGAMES' else
  if (tv='FB') then tempfil:='REVFILE'  else
  if (tv='FS') then tempfil:='REVMISC'  else
  if (tv='LO') then tempfil:='REVLOGIN' else
  if (tv='LT') then tempfil:='REVGAMES' else
  if (tv='MB') then tempfil:='REVMSG'   else
  if (tv='MN') then tempfil:='REVMENUS' else
  if (tv='MS') then tempfil:='REVMISC'  else
  if (tv='ND') then tempfil:='REVELATE' else
  if (tv='NU') then tempfil:='REVNEW'   else
  if (tv='NV') then tempfil:='REVNEW'   else
  if (tv='ON') then tempfil:='REVOMSG'  else
  if (tv='OS') then tempfil:='REVCONFG' else
  if (tv='QW') then tempfil:='REVMSG'   else
  if (tv='RE') then tempfil:='REVELATE' else
  if (tv='RU') then tempfil:='REVOMSG'  else
  if (tv='TT') then tempfil:='REVMISC'  else
  if (tv='UC') then tempfil:='REVCONFG' else
  if (tv='UE') then tempfil:='REVCONFG' else
  if (tv='WA') then tempfil:='REVOMSG'  else
  tempfil:='REVELATE';
  getmsg:=getmsg1(tempfil,which,varstr);
end;

end.
