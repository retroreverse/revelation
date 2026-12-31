{ÖÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ·
 º ú                        Revelation BBS Systems                          ú º
 º                          ÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍ                            º
 º                                                                            º
 º FileName   : MENUS2.PAS                                                    º
 º Description: General Menuing Functions                                     º
 º Version    : v0.2000                                                       º
 º                                                                            º
 º ú                                                                        ú º
 ÓÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ½}
{$A+,B+,E+,F+,I+,L+,N-,O+,R-,S+,V-}
unit menus2;

interface

uses
  crt, dos, overlay,
  File0, {Substall}
  common;

procedure readin;
procedure showcmds(listtype:integer);
function oksecurity(i:integer; var cmdnothid:boolean):boolean;
procedure genericmenu(t:integer);
procedure showthismenu;
function getbarcommandnum(searchbar : byte) : byte;
procedure movemenubar(movelen : integer);

implementation

{ Load the menu definition. }
procedure readin;
var globalmenu,filv:text;  { Stream for systat.menupath, Stream for curmenu }
    s,lcmdlistentry:astr;  { Command listing entry }
    i,j:integer;
    useglobal,b:boolean;  { Include global commands }
begin
  cmdlist:='';
  noc:=0;
  assign(filv,curmenu);
  {$I-} reset(filv); {$I-}
  if (ioresult<>0) then begin
    sysoplog('"'+allcaps(curmenu)+'" is MISSING.');
    prfmsg('MNUISMSG',allcaps(curmenu));
    curmenu:=allcaps(systat.menupath+menur.fallback)+'.MNU';
    assign(filv,curmenu);
    {$I-} reset(filv); {$I-}
    if (ioresult<>0) then begin
      sysoplog('"'+curmenu+'" is MISSING - Hung user up.');
      prfmsg('MNUFBMSG','');
      hangup:=TRUE;
    end;
  end;

  if (not hangup) then begin
   assign(globalmenu,systat.menupath+global_menufile+'.MNU');
   {$I-} reset(globalmenu); {$I-}
   If IOResult<>0 then UseGlobal:=FALSE
   Else UseGlobal:=TRUE;
  end;

  if (not hangup) then begin
    with menur do begin
      readln(filv,menuname[1]);
      readln(filv,menuname[2]);
      readln(filv,menuname[3]);
      readln(filv,directive);
      readln(filv,tutorial);
      readln(filv,menuprompt);
      readln(filv,acs);
      readln(filv,password);
      readln(filv,fallback);
      readln(filv,forcehelplevel);
      readln(filv,gencols);
      for i:=1 to 3 do readln(filv,gcol[i]);
{<!>}
      readln(filv,inputcase);
      readln(filv,inputstyle);
      readln(filv,emulation);


      readln(filv,s);
      s:=allcaps(s); menuflags:=[];
      if (pos('C',s)<>0) then menuflags:=menuflags+[clrscrbefore];
      if (pos('D',s)<>0) then menuflags:=menuflags+[dontcenter];
      if (pos('N',s)<>0) then menuflags:=menuflags+[nomenuprompt];
      if (pos('P',s)<>0) then menuflags:=menuflags+[forcepause];
      if (pos('T',s)<>0) then menuflags:=menuflags+[autotime];
    end;
   If UseGlobal Then Begin
    For i:=1 to 18 do readln(GlobalMenu);
    repeat
      inc(noc);
      with cmdr^[noc] do begin
        readln(GlobalMenu,NodeStatus);  {95á8}
        readln(GlobalMenu,sdesc);
        readln(GlobalMenu,ckeys);
        readln(GlobalMenu,acs);
        readln(GlobalMenu,cmdkeys);
        readln(GlobalMenu,mstring);
        readln(GlobalMenu,s);
        s:=allcaps(s); commandflags:=[];
        if (pos('H',s)<>0) then commandflags:=commandflags+[hidden];
        if (pos('U',s)<>0) then commandflags:=commandflags+[unhidden];
      end;
    until (eof(GlobalMenu));
    Close(GlobalMenu);
   End;

    repeat
      inc(noc);
      with cmdr^[noc] do begin
        readln(filv,NodeStatus); {95á8}
        readln(filv,sdesc);
        readln(filv,ckeys);
        readln(filv,acs);
        readln(filv,cmdkeys);
        readln(filv,mstring);
        readln(filv,s);
        s:=allcaps(s); commandflags:=[];
        if (pos('H',s)<>0) then commandflags:=commandflags+[hidden];
        if (pos('U',s)<>0) then commandflags:=commandflags+[unhidden];
      end;
    until (eof(filv));
    close(filv);

    mqarea:=FALSE; fqarea:=FALSE;
    rumorview:=FALSE; rumorviewstring:='';
    emailview:=FALSE; msgview:=FALSE;

    lcmdlistentry:=''; j:=0;
    for i:=1 to noc do begin
      if (cmdr^[i].ckeys<>lcmdlistentry) then begin
        b:=(aacs(cmdr^[i].acs));
        if (b) then inc(j);
(*
        if (b) and (j<>1) then cmdlist:=cmdlist+',';
        if (b) then cmdlist:=cmdlist+cmdr^[i].ckeys;
*)
        if (b) then begin
          with menur do
           if ((cmdr^[i].ckeys<>'FIRSTCMD') and (cmdr^[i].ckeys<>'GTITLE')
            and (not(hidden in cmdr^[i].commandflags))) then begin
             if (j<>1) then cmdlist:=cmdlist+',';
             cmdlist:=cmdlist+cmdr^[i].ckeys;
           end else dec(j);
        end;
        lcmdlistentry:=cmdr^[i].ckeys;
      end;
      if (cmdr^[i].cmdkeys='M#') then mqarea:=TRUE;
      if (cmdr^[i].cmdkeys='F#') then fqarea:=TRUE;
      if (cmdr^[i].cmdkeys='E#') then emailview:=TRUE;
      if (cmdr^[i].cmdkeys='P#') then msgview:=TRUE;
      if (cmdr^[i].cmdkeys='R#') then begin
       rumorview:=TRUE;
       rumorviewstring:=cmdr^[i].mstring;
      end;
    end;
  end;
end;

{ Display available commands. }
procedure showcmds(listtype:integer);
const sepr9=#3#5+#3#9+':'+#3#5;
var i,j,numrows:integer;  { Number of rows }
    s,s1:astr;
    abort,next:boolean;  { Cancellation requested, Skip to the next entry }

  { Render a menu entry. }
  function type1(i:integer):astr;
  begin
    type1:=mn(i,3)+mlnnomci(cmdr^[i].ckeys,3)+mlnnomci(cmdr^[i].cmdkeys,4)+
           mlnnomci(cmdr^[i].mstring,15);
  end;

  { Show the flag letter or a dash. }
  function sfl(b:boolean; c:char):char;
  begin
    if (b) then sfl:=c else sfl:='-';
  end;

begin
  abort:=FALSE; next:=FALSE;
  if (noc<>0) then begin
    case listtype of
      0:begin
          prfmsg('MNUCLH1','');
          i:=1;
          while (i<=noc) and (not abort) and (not hangup) do begin
            varstr:=mn(i,2)+'~'+mlnnomci(cmdr^[i].ckeys,14)+'~'+
                     sfl(hidden in cmdr^[i].commandflags,'H')+'~'+
                     sfl(unhidden in cmdr^[i].commandflags,'U')+'~'+
                     mlnnomci(cmdr^[i].acs,10)+'~'+
                     mlnnomci(cmdr^[i].cmdkeys,2)+'~'+cmdr^[i].mstring;
            prfmsg('MNUCLL1',varstr);
            inc(i);
          end;
        end;
      1:begin
          numrows:=(noc+2) div 3;
          i:=1;
          s:=getmsg('MNUCLH2A','');
          s1:=getmsg('MNUCLH2B','');
          while (i<=numrows) and (i<3) do begin
            s:=s+getmsg('MNUCLH2C','');
            s1:=s1+getmsg('MNUCLH2D','');
            inc(i);
          end;
          printacr(s,abort,next);
          printacr(s1,abort,next);
          i:=0;
          repeat
            inc(i);
            s:=type1(i);
            for j:=1 to 2 do
              if i+(j*numrows)<=noc then
                s:=s+' '+type1(i+(j*numrows));
            printacr(getmsg('MNUCLOUT',s),abort,next);
          until ((i>=numrows) or (abort) or (hangup));
        end;
    end;
  end
  else prfmsg('MNUNOCOM','');
end;

{ Test access to this command. }
function oksecurity(i:integer; var cmdnothid:boolean):boolean;
begin
  oksecurity:=FALSE;
  if (unhidden in cmdr^[i].commandflags) then cmdnothid:=TRUE;
  if (not aacs(cmdr^[i].acs)) then exit;
  oksecurity:=TRUE;
end;

{ Render the current menu. }
procedure genericmenu(t:integer);
var glin:array [1..maxmenucmds] of astr;  { Glin table }
    s,s1:astr;
    gcolors:array [1..3] of byte;  { Generated menu palette }
    onlin,i,j,colsiz,numcols,numglin,maxright:integer;  { Caller online status, Menu column width, Number of columns, Global line count, Rightmost column }
    abort,next,b,cmdnothid:boolean;  { Cancellation requested, Skip to the next entry, Command visible to caller }

  { Generate a color menu. }
  function gencolored(keys,desc:astr; acc:boolean):astr;
  begin
    s:=desc;
    j:=pos(allcaps(keys),allcaps(desc));
    if (j<>0) and (pos(#3,desc)=0) then begin
      insert(#3+chr(gcolors[3]),desc,j+length(keys)+1);
      insert(#3+chr(gcolors[1]),desc,j+length(keys));
      if (acc) then insert(#3+chr(gcolors[2]),desc,j);
      if (j<>1) then
        insert(#3+chr(gcolors[1]),desc,j-1);
    end;
    gencolored:=#3+chr(gcolors[3])+desc;
  end;

  { Handle a semicolon command sequence. }
  function semicmd(s:string; x:integer):string;
  var i,p:integer;
  begin
    i:=1;
    while (i<x) and (s<>'') do begin
      p:=pos(';',s);
      if (p<>0) then s:=copy(s,p+1,length(s)-p) else s:='';
      inc(i);
    end;
    while (pos(';',s)<>0) do s:=copy(s,1,pos(';',s)-1);
    semicmd:=s;
  end;

  { Select generated menu colors. }
  procedure newgcolors(s:string);
  var s1:string;
  begin
    s1:=semicmd(s,1); if (s1<>'') then gcolors[1]:=value(s1);
    s1:=semicmd(s,2); if (s1<>'') then gcolors[2]:=value(s1);
    s1:=semicmd(s,3); if (s1<>'') then gcolors[3]:=value(s1);
  end;

  { Generate the tutorial menu. }
  procedure gen_tuto;
  var i,j:integer;
      b:boolean;
  begin
    numglin:=0; maxright:=0; glin[1]:='';
    for i:=1 to noc do begin
      b:=oksecurity(i,cmdnothid);
      if (((b) or (unhidden in cmdr^[i].commandflags)) and
          (not (hidden in cmdr^[i].commandflags))) then
        if (cmdr^[i].ckeys='GTITLE') then begin
          inc(numglin); glin[numglin]:=cmdr^[i].sdesc;  {ldesc?}
          j:=lenn(glin[numglin]); if (j>maxright) then maxright:=j;
          if (cmdr^[i].mstring<>'') then newgcolors(cmdr^[i].mstring);
        end else
          if (cmdr^[i].sdesc<>'') then begin    {ldesc?}
            inc(numglin);
            glin[numglin]:=gencolored(cmdr^[i].ckeys,cmdr^[i].sdesc,b); {ldesc?}
            j:=lenn(glin[numglin]); if (j>maxright) then maxright:=j;
          end;
    end;
  end;

  { Strip terminal formatting from the text. }
  procedure stripc(var s1:astr);
  var s:astr;
      i:integer;
  begin
    s:=''; i:=1;
    while (i<=length(s1)) do begin
      if (s1[i]=#3) then inc(i) else s:=s+s1[i];
      inc(i);
    end;
    s1:=s;
  end;

  { Adjust menu text for display. }
  procedure fixit(var s:astr; len:integer);
  var s1:astr;
  begin
    s1:=s;
    stripc(s1);
    if (length(s1)<len) then
      s:=s+copy('                                        ',1,len-length(s1))
    else
      if (length(s1)>len) then s:=s1;
  end;

  { Render the current menu. }
  procedure gen_norm;
  var s1:astr;
      i,j:integer;
      b,un,hid:boolean;  { Account number }
  begin
    s1:=''; onlin:=0; numglin:=1; maxright:=0; glin[1]:='';
    for i:=1 to noc do begin
      b:=oksecurity(i,cmdnothid);
      un:=(unhidden in cmdr^[i].commandflags);
      hid:=(not (hidden in cmdr^[i].commandflags));
      if ((b) or (un)) and (hid) then begin
{      if ((b) or (unhidden in cmdr^[i].commandflags)) and
          (not (hidden in cmdr^[i].commandflags)) then begin }
        if (cmdr^[i].ckeys='GTITLE') then begin
          if (onlin<>0) then inc(numglin);
          glin[numglin]:=#2+cmdr^[i].sdesc;  {ldesc?}
          inc(numglin); glin[numglin]:='';
          onlin:=0;
          if (cmdr^[i].mstring<>'') then newgcolors(cmdr^[i].mstring);
        end else begin
          if (cmdr^[i].sdesc<>'') then begin
            inc(onlin); s1:=gencolored(cmdr^[i].ckeys,cmdr^[i].sdesc,b);
            if (onlin<>numcols) then fixit(s1,colsiz);
            glin[numglin]:=glin[numglin]+s1;
          end;
          if (onlin=numcols) then begin
            j:=lenn(glin[numglin]); if (j>maxright) then maxright:=j;
            inc(numglin); glin[numglin]:=''; onlin:=0;
          end;
        end;
      end;
    end;
    if (onlin=0) then dec(numglin);
  end;

  { Center text in the available width. }
  function tcentered(c:integer; s:astr):astr;
  const spacestr='                                               ';
  begin
{    c:=(c div 2)-(lenn(s) div 2); }
    c:=(c div 2)-(lenn(stripcolor(s)) div 2);
    if (c<1) then c:=0;
    tcentered:=copy(spacestr,1,c)+s;
  end;

  { Draw menu titles. }
  procedure dotitles;
  var i:integer;
      b:boolean;
  begin
    b:=FALSE;
    if (clrscrbefore in menur.menuflags) then begin
      cls;
      {nl; nl;}
    end;
    for i:=1 to 3 do
      if (menur.menuname[i]<>'') then begin
        if (not b) then begin prfmsg('MNUDTNB',''); b:=TRUE; end;
        if (dontcenter in menur.menuflags) then
          sprompt(menur.menuname[i])
{          printacr(menur.menuname[i],abort,next)}
        else
{          printacr(tcentered(maxright,menur.menuname[i]),abort,next);}
          sprompt(tcentered(maxright,menur.menuname[i]));
      end;
    If (menur.emulation=0) Then prfmsg('MNUDTE0','');
  end;

begin
  for i:=1 to 3 do gcolors[i]:=menur.gcol[i];
  numcols:=menur.gencols;
  case numcols of
    2:colsiz:=39; 3:colsiz:=25; 4:colsiz:=19;
    5:colsiz:=16; 6:colsiz:=12; 7:colsiz:=11;
  end;
  if (numcols*colsiz>=thisuser.linelen) then
    numcols:=thisuser.linelen div colsiz;
  abort:=FALSE; next:=FALSE;
  if (t=2) then gen_norm else gen_tuto;
  dotitles;
  for i:=1 to numglin do
    if (glin[i]<>'') then
      if (glin[i][1]<>#2) then
        printacr(glin[i],abort,next)
      else
        printacr(tcentered(maxright,copy(glin[i],2,length(glin[i])-1)),
                 abort,next);
end;

{ Locate a menu bar tab. }
function bartabpos(workstr : string) : byte;
var byt : byte;
begin
 byt := 1;
 while (byt <= length(workstr))
   and ((workstr[byt] = '^') and (upcase(workstr[byt + 1]) = 'I'))
     do inc(byt, 2);

 bartabpos := byt - 1;
end;

{ Strip menu bar tab markers. }
function deletebartabs(workstr : string) : string;
begin
 delete(workstr, 1, bartabpos(workstr));
 deletebartabs := workstr;
end;

{ Render the current menu. }
procedure showthismenu;
var s:astr;
    CmdNotHid,
    Ok        : Boolean;  { Operation succeeded }
    i         : integer;

begin
  if (menur.emulation = 7) then begin
   cls;
   case chelplevel of
    3:s:=menur.tutorial;
    else s:=menur.directive;
   end;
   printf(s);

   totalmenubars := 0;

   for i := 1 to noc do begin
     ok := oksecurity(i, cmdnothid);
     if ok or (unhidden in cmdr^[I].commandflags) and
        (not (hidden in cmdr^[i].commandflags)) then begin
      if (cmdr^[i].sdesc <> '') then inc(totalmenubars);
     end;
   end;

   menubar := 0;
   for i := 1 to noc do begin
     ok := oksecurity(i, cmdnothid);
     if ok or (unhidden in cmdr^[I].commandflags) and
        (not (hidden in cmdr^[i].commandflags)) then begin
      if (cmdr^[i].sdesc <> '') then begin
       inc(menubar);
       s := cmdr^[i].sdesc;
       movexy(bartabpos(s) * 5, menubar + ((20 - totalmenubars) div 2));
       s := deletebartabs(s);
       sprompt('|' + cstr(menur.gcol[1]) + s + ins(menur.gcol[3], stripcolor(s))  + '|16');
      end;
     end;
   end;

   menubar := 0;
   movemenubar(-1);
  End
  Else Begin
   case chelplevel of
    2:begin
        nofile:=TRUE; s:=menur.directive;
        if (s<>'') then begin
          if (pos('@S',s)<>0) then
            printf(substall(s,'@S',cstr(thisuser.sl)));
          if (nofile) then printf(substall(s,'@S',''));
        end;
      end;
    3:begin
        nofile:=TRUE; s:=menur.tutorial;
        if (s<>'') then begin
          if (pos('.',s)=0) then s:=s+'.tut';
          if (pos('@S',s)<>0) then
            printf(substall(s,'@S',cstr(thisuser.sl)));
          if (nofile) then printf(substall(s,'@S',''));
        end;
      end;
   end;

   If ((nofile) and (chelplevel in [2,3])) then genericmenu(chelplevel);
  End;
end;

{ Resolve the highlighted command. }
function getbarcommandnum(searchbar : byte) : byte;
var intgr,
    commandnum,
    barsfound   : integer;  { Menu bars identified }
    cmdnothid   : boolean;  { Command visible to caller }
begin
 intgr := 1; barsfound := 0; commandnum := -1;
 while (intgr <= noc) and (commandnum <> barsfound) do begin
  if oksecurity(intgr, cmdnothid) or (unhidden in cmdr^[intgr].commandflags) and
     (not (hidden in cmdr^[intgr].commandflags)) then begin
   if (cmdr^[intgr].sdesc <> '') then begin
    inc(barsfound);
    if barsfound = searchbar then commandnum := intgr;
   end;
  end;
  inc(intgr);
 end;
 getbarcommandnum := commandnum;
end;


{ Move the menu highlight. }
procedure movemenubar(movelen : integer);
var oldmenubar : byte;  { Saved menubar }
    colorstr,
    s          : string;

 { Fetch the command description. }
 function getdesc(barnum : byte) : string;
 begin
  getdesc := cmdr^[getbarcommandnum(barnum)].sdesc;
 end;

begin
 oldmenubar := menubar;

 if (movelen = -3) or (movelen = - 1) then inc(menubar, movelen + 2)
 else menubar := movelen;

 if menubar > totalmenubars then menubar := 1;
 if menubar < 1 then menubar := totalmenubars;

 if oldmenubar > 0 then begin
  s := getdesc(oldmenubar);
  colorstr := '|' + cstr(menur.gcol[1]);
  movexy(bartabpos(s) * 5, oldmenubar + ((20 - totalmenubars) div 2));
  s := deletebartabs(s);
  sprompt(colorstr + s + ins(menur.gcol[3], stripcolor(s))  + '|16');
 end;

 s := getdesc(menubar);
 colorstr := '|' + cstr(menur.gcol[2]);
 movexy(bartabpos(s) * 5, menubar + ((20 - totalmenubars) div 2));
 s := deletebartabs(s);
 sprompt(colorstr + s + ins(menur.gcol[3], stripcolor(s))  + '|16');
end;

end.
