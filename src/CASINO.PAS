{ÖÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ·
 º ú                        Revelation BBS Systems                          ú º
 º                          ÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍ                            º
 º                                                                            º
 º FileName   : CASINO.PAS                                                    º
 º Description: Casino Games Module                                           º
 º Version    : v0.1000                                                       º
 º                                                                            º
 º ú                                                                        ú º
 ÓÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ½}
unit casino;

{$O+,G+,R+,E+,B+,S+}

interface

uses crt,dos,common,myio,tmpcom;

procedure dingleberry;

implementation

{ Run the casino menu and games. }
procedure dingleberry;
var choice,dice,die1,die2,point,bet,points,trigger:integer;  { Game selection, dice, wagers and point balance }
    quit,ending,afs:boolean;  { Loop exit flag, Ending flag }
    ptsa,ptsb,money,value_of_a_point:longint;  { Ptsa value, Ptsb value, Player balance, Exchange rate for points }
    darting:array[1..4] of integer;  { Dart scores }
    input:string;  { Input buffer }

{ Format a dollar amount. }
procedure dollars;
begin
  ptsa:=money div value_of_a_point;
  ptsb:=thisuser.filepoints*value_of_a_point;
  varstr:=cstr(money)+tilde+cstr(ptsa)+tilde+cstr(ptsb)+tilde+cstr(thisuser.filepoints);
  prfmsg('CADOLLAR',varstr);
end;

{ Roll the dice. }
procedure rolldice;
var chance:integer;  { Result of random }
begin
  randomize;
  die1 := random(6) + 1;
  die2 := random (6) + 1;
  dice := die1+die2;
  if (dice=7) or (dice=11) then begin
    chance:=random(3)+1;
    if chance<>1 then dec(dice);
  end;
end;

{ Roll a pair of dice for craps. }
procedure roll_craps_dice(var fff: integer; bigpt:integer);
var chance:integer;  { Result of random }
begin
  randomize;
  die1 := random(6) + 1;
  die2 := random (6) + 1;
  if fff >= 6 then begin
    fff := 0;
    die1 := 3;
    die2 := 4;
  end;
  dice := die1+die2;
  if dice=bigpt then begin
    chance:=random(3)+1;
    if chance<>1 then if die1 > 1 then dec(die1) else inc(die1);
  end;
  dice:=die1+die2;
end;

{ Display the cash balance. }
procedure cash;
begin
  varstr:=cstr(money); prfmsg('CACASH',varstr);
end;

(*procedure getbet;
begin
  quit:=false;
  if (money < 1) then begin
    prfmsg('CANOCASH','');
    quit := true;
  end;
  if quit then exit;
  repeat
    repeat
      varstr:=cstr(money); prfmsg('CAMONEY',varstr);
      repeat
        prfmsg('CAGETBET','');
        inputl(input,4);
        bet:=value(input);
      until (bet >=0) or hangup;
      if bet=0 then quit:=true;
      if (bet>money) then begin                 {Simplified this if statement}
        prfmsg('CABIGBET','');
        bet:=0;
      end;
    until ((bet > 0) and (bet<=money)) or quit or hangup;
  until (bet>0) or quit or hangup;
end; *)

{ Request the wager. }
procedure getbet;
begin
  quit:=FALSE;
  if (money < 1) then begin
    prfmsg('CANOCASH','');
    quit := TRUE;
  end else repeat
    varstr:=cstr(money); prfmsg('CAMONEY',varstr);
    prfmsg('CAGETBET','');
    inputl(input,4);
    bet:=value(input);
    if (bet=0) then quit:=true;
    if (bet>money) then begin                 {Simplified this if statement}
      prfmsg('CABIGBET','');
      bet:=0;
    end;
  until ((bet > 0) and (bet<=money)) or quit or hangup;
end;


{ Settle a losing craps bet. }
procedure losecraps;
begin
   prfmsg('CACRAPL','');
   dec(money,bet);
   if (money < 0) then money:=0;
end;

{ Award winnings. }
procedure win;
begin
   prfmsg('CAWINNER','');
   inc(money,bet);
   if (money > 32000) then begin
     prfmsg('CAFBIWIN','');
     money:=500;
   end;
end;

{ Show the casino introduction. }
procedure intro;
begin
  prfmsg('CACRAPSH','');
  if (money<1) then begin
    prfmsg('CANOCASH','');
    quit := true;
  end else
    if pynq(getmsg('CAVIEWIQ',''))
      then printfile(systat.textpath+'crapsins');
end;

{ Exchange points for money. }
procedure pointstomoney;
begin
  if thisuser.filepoints < 1 then begin
    prfmsg('CANOPTS','');
    exit;
  end;
  varstr:=cstr(thisuser.filepoints); prfmsg('CANUMPTS',varstr);
  prfmsg('CACVTPMT','');
  inputl(input,4);
  points:=value(input);
  if (points<0) or (points=0) then exit;
  if points>thisuser.filepoints then begin
    prfmsg('CABIGPTS','');
    points:=0;
    exit;
  end;
  money:=money+(points*value_of_a_point);
  thisuser.filepoints:=thisuser.filepoints-points;
  prfmsg('CANLA','');
end;

{ Exchange money for points. }
procedure moneytopoints;
begin
  if money>0 then begin
    if money div value_of_a_point>32767 then begin
      varstr:=cstr(money div value_of_a_point);
      prfmsg('CATOMUCH',varstr);
      money:=32767*value_of_a_point;
    end;
    varstr:=cstr(money)+tilde+cstr(money div value_of_a_point);
    prfmsg('CACVTING',varstr);
    thisuser.filepoints:=thisuser.filepoints+(money div value_of_a_point);
    money:=0;
  end else
    if (not ending) then prfmsg('CANOMONY','');
end;

{ Resolve a bank robbery attempt. }
procedure robbank;
var  n:integer;
     ds:integer;
begin
  if (die1=1) or (die1=2) then begin
    thisuser.filepoints:=thisuser.filepoints*5;
    varstr:=cstr(thisuser.filepoints); prfmsg('CAROBWIN',varstr);
  end else begin
    prfmsg('CAROBLOS','');
    thisuser.filepoints:=0;
    afs:=true; quit:=true;
  end;
end;

{ Play the bank robbery game. }
procedure robthebank;
begin
  prfmsg('CAROBH','');
  if (money > 0) then moneytopoints;
  if (thisuser.filepoints<=0) then begin
    prfmsg('CAROBNP','');
    exit;
  end;
  prfmsg('CAROBINS','');
  if pynq(getmsg('CAROBRQ','')) then begin
    rolldice;
    robbank;
  end;
end;

{ Exchange cash and points. }
procedure convert;
var q:integer;
begin
  repeat
    prfmsg('CABNKMNU','');
    prfmsg('CABNKPMT','');
    inputl(input,2);
    q:=value(input);
    case q of
      1:dollars;
      2:pointstomoney;
      3:moneytopoints;
      4:robthebank;
    end
  until (q=0) or (q=5) or hangup or afs;
  afs:=false;
  if (hangup) and (money > 0) then moneytopoints;
end;

{ Process a turn of roulette. }
procedure clicker;
var dotter:integer; clickstr:string;  { Dotter value, Result of getmsg }
begin
  dotter:=0;
  prfmsg('CACLICKC','');
  clickstr:=getmsg('CACLICKR','');
  repeat
    sprompt(clickstr);
    delay (145);
    inc(dotter);
  until (dotter=20) or hangup;
end;

{ Advance the roulette game. }
procedure click;
var dotter:integer; clickstr:string;  { Dotter value, Result of getmsg }
begin
  dotter:=0;
  clickstr:=getmsg('CACLICKR','');
  repeat
    sprompt(clickstr);
    delay (100);
    inc(dotter);
  until (dotter=6) or hangup;
end;

{ Show game instructions. }
procedure sendhelp;
begin
    printfile(systat.textpath+'gamehelp');
end;

{ Play a round of craps. }
procedure crapsgame;
var winlose:integer;  { Outcome of the round }
    fff : integer;  { Argument to succ }
begin
  quit := false;
  intro;
  if quit then exit;
  prfmsg('CANLB','');
  if money>0 then begin
    repeat
      cash;
      bet:=0;
      getbet;
      if quit then exit;
      if not quit then begin
        prfmsg('CAFINDPT','');
        rolldice;
        click;
        varstr:=cstr(dice); prfmsg('CASHOWPT',varstr);
        winlose:=0;
        if dice=7 then winlose:=2;
        if dice=11 then winlose:=2;
        if winlose=2 then win else begin
          point:=dice;
          varstr:=cstr(dice); prfmsg('CANEEDPT',varstr);
          fff := 0;
          repeat
            winlose:=0;
            fff := succ(fff);
            roll_craps_dice(fff,point);
            click;
            varstr:=cstr(die1)+tilde+cstr(die2)+tilde+cstr(dice);
            prfmsg('CAYOUROL',varstr);
            if dice=7 then winlose:=1;
            if dice=11 then winlose:=1;
            if dice=point then winlose:=2;
          until (winlose>0) or hangup;
          if winlose=2 then win;
          if winlose=1 then losecraps;
        end;
        if (money=0) then quit:=true;
      end;
    until quit or hangup;
  end;
  if money<1 then prfmsg('CANOCASH','');
end;

{ Resolve a roulette turn. }
procedure russian;
var thing:char;
begin
  if money > 10 then bet:=(money div 10) else bet:=1;
  if quit then exit;
  if bet = 0 then exit;
  varstr:=cstr(money); prfmsg('CAMONEY',varstr);
  varstr:=cstr(bet); prfmsg('CARRWIN',varstr);
  prfmsg('CARRPULL','');
  inputl(input,4);
  thing:=upcase(input[1]);
  if thing = 'Q' then begin
    quit:=true;
    exit;
  end else begin
    rolldice;
    if die1=1 then begin
      prfmsg('CANLC','');
      clicker;
      prfmsg('CANLD','');
      prfmsg('CARRBANG','');
      money:=0;
      quit := true
    end else begin
      prfmsg('CANLC','');
      clicker;
      prfmsg('CANLD','');
      prfmsg('CARRCLIK','');
      money:=money+bet;
    end;
  end;
end;

{ Start the roulette game. }
procedure startrussian;
begin
  quit:=false;
  prfmsg('CARRH','');
  if money>0 then
    repeat
      russian;
      if (money=0) then quit:=true;
    until (die1=1) or (quit) or (hangup);
  if money<1 then prfmsg('CANOCASH','');
end;

{ Play the darts game. }
Procedure darts;
var pts,sss,shs,q:integer;  { File credits, Loop index, Result of random }
begin
  prfmsg('CADARTSH','');
  pts:=0; bet:=0; sss:=0;
  getbet;
  if (quit) or (bet=0) then exit;
  prfmsg('CADARTH','');
  for sss:=1 to 5 do begin
    nl;
    varstr:=cstr(sss)+tilde+cstr(pts); prfmsg('CADRTRND',varstr);
    repeat
      prfmsg('CADRTPMT','');
      inputl(input,4);
      if input = '?' then prfmsg('CADRTHLP','') else q:=value(input);
    until (((q>0) and (q<4)) and (input<>'?')) or hangup;
    case q of
      1:begin
          darting[1]:=60;
          darting[2]:=100;
          darting[3]:=100;
          darting[4]:=100;
        end;
      2:begin
          darting[1]:=98;
          darting[2]:=64;
          darting[3]:=40;
          darting[4]:=4;
        end;
      3:begin
          darting[1]:=95;
          darting[2]:=70;
          darting[3]:=56;
          darting[4]:=10;
        end;
    end;
    shs:=random(100)+1;
    clicker;
    if shs>=darting[1] then begin
      prfmsg('CADRTBE','');
      inc(pts,40);
    end else begin
      if shs>=darting[2] then begin
        prfmsg('CADRTTH','');
        inc(pts,30);
      end else begin
        if shs>=darting[3] then begin
          prfmsg('CADRTTW','');
          inc(pts,20);
        end else begin
          if shs>=darting[4] then begin
            prfmsg('CADRTTE','');
            inc(pts,10);
          end;
        end;
      end;
    end;
    if (shs<darting[1]) and (shs<darting[2]) and (shs<darting[3])
    and (shs<darting[4]) then prfmsg('CADRTMS','');
  end;
  varstr:=cstr(pts);
  prfmsg('CADRTFS',varstr);
  if pts>=100 then begin
    win;
    cash;
  end else begin
    dec(money,bet);
    prfmsg('CADRTLOS','');
    cash;
  end;
end;

{ Run the casino hacking game. }
Procedure hacking;
var   word  : array[1..5] of char;  { Word table }
      typed : array[1..5] of char;  { Typed response }
      correctnum,tries,x:integer;  { Correctnum value, Attempt count }
      reduce,earnings:real;  { Reduce value, Winnings this round }
begin
  prfmsg('CAHACKH','');
  randomize;
  correctnum := 0;
  tries := 1;
  getbet;
  if quit then exit;
  if bet = 0 then exit;
  varstr:=cstr(bet); prfmsg('CAHACKBT',varstr);
  reduce:=bet div 26;
  earnings:=bet;
  prfmsg('CAMAKEPW','');
  clicker;
  for x := 1 TO 5 do begin
    word[x] := ' ';
    word[x] := chr(((random(1)) + 65 + (random(25))));
  end;
  prfmsg('CANLE','');
  repeat
    repeat
      varstr:=cstr(tries)+tilde+cstr(round(earnings)); prfmsg('CAHACKP',varstr);
      inputl(input,5);
      if (length(input)=1) and (input = 'Q') or
      (length(input)=1) and (input = 'q') then begin
        varstr:=cstr(bet); prfmsg('CAHACKQL',varstr);
        dec(money,bet);
        exit;
      end;
      if (length(input)<5) or (length(input)>5) then prfmsg('CANEEDF','');
    until (length(input)=5) or hangup;
    earnings:=earnings-reduce;
    for x := 1 to 5 do typed[x]:=upcase (input[x]);
    correctnum := 0;
    for x := 1 to 5 do
      if typed[x] = word[x] then inc(correctnum);
    varstr:=cstr(correctnum); prfmsg('CANUMCOR',varstr);
    if (tries = 52) and (correctnum < 5) then begin
      dec(money,bet);
      varstr:=cstr(bet); prfmsg('CAXTRYS',varstr);
    end;
    if correctnum = 5 then begin
      prfmsg('CAHACKW','');
      inc(money,(round(earnings)));
      if (tries>26) then begin
        varstr:=cstr(tries)+tilde+cstr(round(abs(earnings)));
        prfmsg('CATOOKL',varstr);
      end;
      if (tries<27) then begin
        varstr:=cstr(tries)+tilde+cstr(round(abs(earnings)));
        prfmsg('CATOOKW',varstr);
      end;
      varstr:=cstr(money);
      prfmsg('CATOTWIN',varstr);
    end;
    tries:=succ(tries);
  until (correctnum = 5) or (tries = 52) or (hangup);
 end;

{ Show casino announcements. }
procedure propaganda;
var password:string[4];  { Access password }
    entry:string;  { Field being edited }
    tries:integer;  { Attempt count }
    escape:boolean;  { Leave the game }
begin
  cls; escape:=false; password:='RUSH'; tries:=1; nl;
  repeat
    prfmsg('CAPRPMT','');
    inputl(entry,4);
    if ((allcaps(entry))=(allcaps(password))) then escape:=true;
    prfmsg('CANLF',''); inc(tries);
  until (tries=3) or (escape) or (hangup);
  if not escape then prfmsg('CAPRBAD','') else prfmsg('CAPRWIN','');
end;

{ Process the casino selection. }
procedure casinostuff;
var q:integer;
    b:longint;
begin
  value_of_a_point:=3;
  money:=0;
  afs := false;
  ending:=false;
  pointstomoney;
  repeat
    prfmsg('CAMENU','');
    prfmsg('CAPROMPT','');
    inputwc(input,4);
    q:=value(input);
    case q of
      1:dollars;
      2:convert;
      3:crapsgame;
      4:startrussian;
      5:darts;
      6:hacking;
      7:propaganda;
      8:sendhelp;
      0:begin
          ending:=true;
          moneytopoints;
        end;
    end
  until (q=0) or hangup or afs;
  if (hangup) and (money > 0) then moneytopoints;
  afs := false;
end;

begin
  loadurec(thisuser,usernum);
  prfmsg('CAHEADER','');
  sysoplog('Entered Casino With '+cstr(thisuser.filepoints)+' File Points.');
  casinostuff;
  sysoplog('Left The Casino With '+cstr(thisuser.filepoints)+' File Points.');
  saveurec(thisuser,usernum);
end;

end.
