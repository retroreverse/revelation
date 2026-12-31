{ÖÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ·
 º ú                        Revelation BBS Systems                          ú º
 º                          ÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍ                            º
 º                                                                            º
 º FileName   : LOTTERY.PAS                                                   º
 º Description: Instant and Pick-6 Lotteries                                  º
 º Version    : v0.1000                                                       º
 º                                                                            º
 º ú                                                                        ú º
 ÓÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ½}
{$A+,B+,E+,F+,G+,I+,L+,N-,O+,R-,S+,V-}
unit lottery;
interface
  procedure lotto;
  procedure nightlotto;

implementation

uses
 dos,crt,common,miscx;

const
  noone='Nobody!                            0 Points       ';

type
  pickitrec=record
    jackpot:longint;  { Current prize pool }
    lastpick:array [1..6] of integer;  { Previous lottery selection }
    winners:array [1..10] of string;  { Winning entries }
{Force Ten #1                      150 points     01/01/80}
    numsold:longint;  { Tickets sold }
  end;

var
 top,ln1,ln2,ln3,bar,c2,c3,c4,c5,c6,c7,c8,c9,ct,cj,cq,ck,ca,btm,
 gtp,gln,gbr,g1,g2,g3,g4,g5,g6,gbm,ga,gb,gc,gd,ge,gf,gg,gh,gi,
 bln1,bln2,bln3,bln4,bln5,bln6,bln7,bln8,bln9,bln10,bln11:string;  { Lottery display line }

{ Initialize the cards. }
procedure initcards(game:integer);
begin
  prfmsg('LTINIT','');
  case game of
    1:begin
        top:=getmsg('LTTOP',''); ln1:=getmsg('LTLN1','');
        ln2:=getmsg('LTLN2',''); ln3:=getmsg('LTLN3','');
        bar:=getmsg('LTBAR',''); c2:=getmsg('LTC2','');
         c3:=getmsg('LTC3','');  c4:=getmsg('LTC4','');
         c5:=getmsg('LTC5','');  c6:=getmsg('LTC6','');
         c7:=getmsg('LTC7','');  c8:=getmsg('LTC8','');
         c9:=getmsg('LTC9','');  ct:=getmsg('LTCT','');
         cj:=getmsg('LTCJ','');  cq:=getmsg('LTCQ','');
         ck:=getmsg('LTCK','');  ca:=getmsg('LTCA','');
        btm:=getmsg('LTBTM','');
      end;
    2:begin
        gtp:=getmsg('LTGTP',''); gln:=getmsg('LTGLN','');
        gbr:=getmsg('LTGBR',''); gbm:=getmsg('LTGBM','');
        g1:=getmsg('LTG1','');    g2:=getmsg('LTG2','');
        g3:=getmsg('LTG3','');    g4:=getmsg('LTG4','');
        g5:=getmsg('LTG5','');    g6:=getmsg('LTG6','');
        ga:=getmsg('LTGA','');    gb:=getmsg('LTGB','');
        gc:=getmsg('LTGC','');    gd:=getmsg('LTGD','');
        ge:=getmsg('LTGE','');    gf:=getmsg('LTGF','');
        gg:=getmsg('LTGG','');    gh:=getmsg('LTGH','');
        gi:=getmsg('LTGI','');
      end;
    3:begin
        bln1:=getmsg('LTBLN1',''); bln2:=getmsg('LTBLN2','');
        bln3:=getmsg('LTBLN3',''); bln4:=getmsg('LTBLN4','');
        bln5:=getmsg('LTBLN5',''); bln6:=getmsg('LTBLN6','');
        bln7:=getmsg('LTBLN7',''); bln8:=getmsg('LTBLN8','');
        bln9:=getmsg('LTBLN9',''); bln10:=getmsg('LTBLN10','');
        bln11:=getmsg('LTBLN11','');
      end;
  end;
  prfmsg('LTINITD','');
end;

{ Check for three matching cards. }
procedure threeofakind(gz:integer);
var ticket:array[1..6] of integer;  { Current ticket }
    deck:array[2..14] of integer;  { Available cards }
    i:integer;

  { Draw a card. }
  function card(cardnum:integer):string;
  begin
    case cardnum of
      2:card:=getmsg('LTTWO',''); 3:card:=getmsg('LTTHR','');
      4:card:=getmsg('LTFOU',''); 5:card:=getmsg('LTFIV','');
      6:card:=getmsg('LTSIX',''); 7:card:=getmsg('LTSEV','');
      8:card:=getmsg('LTEIG',''); 9:card:=getmsg('LTNIN','');
     10:card:=getmsg('LTTEN',''); 11:card:=getmsg('LTJAC','');
     12:card:=getmsg('LTQUE',''); 13:card:=getmsg('LTKIN','');
     14:card:=getmsg('LTACE','');
    end;
  end;

  { Credit points won. }
  function wonpts(cardnum:integer):integer;
  begin
    case cardnum of
      2..9:wonpts:=value(getmsg('LTP00','')); 10:wonpts:=value(getmsg('LTP10',''));
      11:wonpts:=value(getmsg('LTP11',''));   12:wonpts:=value(getmsg('LTP12',''));
      13:wonpts:=value(getmsg('LTP13',''));   14:wonpts:=value(getmsg('LTP14',''));
    end;
  end;

begin
  initcards(1);
  thisuser.filepoints:=thisuser.filepoints-gz;
  for i:=1 to 6 do ticket[i]:=0; for i:=2 to 14 do deck[i]:=0;
  prfmsg('LT3KH','');
  randomize;
  for i:=1 to 6 do ticket[i]:=random(12)+1;
  sprint(top); sprint(ln1); sprint(ln2); sprint(ln3); sprint(bar);
  for i:=1 to 6 do begin
    case ticket[i] of
      1:sprint(c2);  2:sprint(c3);  3:sprint(c4);  4:sprint(c5);
      5:sprint(c6);  6:sprint(c7);  7:sprint(c8);  8:sprint(c9);
      9:sprint(ct);  10:sprint(cj); 11:sprint(cq); 12:sprint(ck);
      13:sprint(ca);
    end;
    if i<>6 then sprint(bar);
  end;
  sprint(btm);
  for i:=1 to 6 do inc(deck[ticket[i]+1]);
  for i:=2 to 14 do
    if deck[i] >= 3 then begin
      varstr:=card(i)+'~'+cstr(wonpts(i));
      prfmsg('LT3KW',varstr);
      thisuser.filepoints:=thisuser.filepoints+wonpts(deck[i]);
    end;
  pausescr;
end;


{ Play the guessing game. }
procedure guessit(gz:integer);
var ticket:array[1..6] of integer;  { Current ticket }
    choices:array[1..3] of integer;  { Player selections }
    prizes:array[1..9] of integer;  { Award amounts }
    i:integer; already:boolean;  { Previously selected }

  { Determine the prize. }
  function pz(num:integer):string;
  begin
    case num of
      1:pz:=ga; 2:pz:=gb; 3:pz:=gc; 4:pz:=gd;
      5:pz:=ge; 6:pz:=gf; 7:pz:=gg; 8:pz:=gh;
      9:pz:=gi;
    end;
  end;

  { Award a prize. }
  function prize(num:integer):integer;
  begin
    case num of
      1:prize:=value(getmsg('LTGP1','')); 2:prize:=value(getmsg('LTGP2',''));
      3:prize:=value(getmsg('LTGP3','')); 4:prize:=value(getmsg('LTGP4',''));
      5:prize:=value(getmsg('LTGP5','')); 6:prize:=value(getmsg('LTGP6',''));
      7:prize:=value(getmsg('LTGP7','')); 8:prize:=value(getmsg('LTGP8',''));
      9:prize:=value(getmsg('LTGP9',''));
    end;
  end;

  { Reveal the lottery result. }
  function showme(num,priz:integer):string;

    { Check whether the result may be shown. }
    function oktoshow:boolean;
    var j:integer; okay:boolean;  { Okay flag }
    begin
      okay:=false; j:=1;
      while ((j<4) and (not okay)) do begin
        if choices[j]=num then okay:=true;
        inc(j);
      end;
      oktoshow:=okay;
    end;

  begin
    case num of
      1:if oktoshow then showme:=pz(priz) else showme:=g1;
      2:if oktoshow then showme:=pz(priz) else showme:=g2;
      3:if oktoshow then showme:=pz(priz) else showme:=g3;
      4:if oktoshow then showme:=pz(priz) else showme:=g4;
      5:if oktoshow then showme:=pz(priz) else showme:=g5;
      6:if oktoshow then showme:=pz(priz) else showme:=g6;
    end;
  end;

  { Report a winning play. }
  function verygood:boolean;
  var okay:boolean; q:integer;  { Okay flag }
  begin
    okay:=FALSE;
    okay:=choices[i] in [1..6];
    case i of
      2:okay:=((okay) and (choices[i]<>choices[i-1]) and (choices[i]<>choices[i+1]));
      3:okay:=((okay) and (choices[i]<>choices[i-2]) and (choices[i]<>choices[i-1]));
    end;
    verygood:=okay;
  end;

begin
  initcards(2);
  thisuser.filepoints:=thisuser.filepoints-gz;
  for i:=1 to 6 do ticket[i]:=0; for i:=1 to 3 do choices[i]:=0; for i:=1 to 9 do prizes[i]:=0;
  prfmsg('LTGHDR','');
  randomize; for i:=1 to 6 do ticket[i]:=random(8)+1;
  sprint(gtp); sprint(gln); sprint(gbr); sprint(g1); sprint(gbr); sprint(g2); sprint(gbr); sprint(g3); sprint(gbr);
  sprint(g4);  sprint(gbr); sprint(g5);  sprint(gbr); sprint(g6); sprint(gbm);
  prfmsg('LTGINS','');
  for i:=1 to 3 do repeat prfmsg('LTGPT',cstr(i)); inu(choices[i]); until verygood;
  for i:=1 to 3 do inc(prizes[ticket[choices[i]]]);
  sprint(gtp); sprint(gln); sprint(gbr);
  for i:=1 to 6 do begin
    sprint(showme(i,ticket[i])); if i<>6 then sprint(gbr);
  end;
  sprint(gbm);
  prfmsg('LTGAFT',''); already:=false;
  i:=1; while ((i<4) and (not already)) do begin
    if prizes[ticket[choices[i]]] >= 2 then begin
      prfmsg('LTGW',cstr(prize(ticket[choices[i]])));
      thisuser.filepoints:=thisuser.filepoints+prize(ticket[choices[i]]);
      already:=TRUE;
    end;
    inc(i);
  end;
  pausescr;
end;

{ Play the baseball lottery. }
procedure baseball(gz:integer);
var ig:array[1..9] of integer;
    I,Total,CPUFinal,BPrize:integer;  { Running total, Computer score, Baseball award }

  { Award a baseball prize. }
  function bbprize(num:integer):integer;
  begin
    case num of
      1:bbprize:=value(getmsg('LTBP1','')); 2:bbprize:=value(getmsg('LTBP2',''));
      3:bbprize:=value(getmsg('LTBP3','')); 4:bbprize:=value(getmsg('LTBP4',''));
      5:bbprize:=value(getmsg('LTBP5','')); 6:bbprize:=value(getmsg('LTBP6',''));
      7:bbprize:=value(getmsg('LTBP7','')); 8:bbprize:=value(getmsg('LTBP8',''));
      9:bbprize:=value(getmsg('LTBP9',''));
    end;
  end;

begin
  initcards(3);
  thisuser.filepoints:=thisuser.filepoints-gz;
  for i:=1 to 9 do ig[i]:=0; cpufinal:=0; bprize:=0; total:=0;
  prfmsg('LTBHDR','');
  randomize; for i:=1 to 9 do ig[i]:=random(2);
  for i:=1 to 9 do total:=total+ig[i];
  i:=0; i:=random(5);
  case i of
    0,1:cpufinal:=total;
    2,3:cpufinal:=total+1;
    4,5:cpufinal:=total-1;
  end;
  BPrize:=Random(8)+1; BPrize:=BBPrize(BPrize);
  sprint(bln1); sprint(bln2); sprint(bln3); sprint(bln4); sprint(bln5); sprint(bln6); sprint(bln7);
  varstr:=cstr(ig[1]);
  for i:=2 to 9 do varstr:=varstr+'~'+cstr(ig[i]);
  varstr:=varstr+'~'+cstr(total);
  prfmsg('LTBO1',varstr);
  sprint(bln8); sprint(bln9); sprint(bln10);
  varstr:=cstr(bprize)+'~'+cstr(cpufinal); prfmsg('LTBO2',varstr);
  sprint(bln11);
  prfmsg('LTBAFT','');
  if total>cpufinal then begin
    prfmsg('LTBW',cstr(bprize));
    thisuser.filepoints:=thisuser.filepoints+bprize;
  end;
  pausescr;
end;

{ Play the instant lottery. }
procedure instantlotto;
var bigbyte:byte; cost:array [1..3] of integer;  { Draw result, Delivery charge }
begin
  cost[1]:=value(getmsg('LTTC3K',''));
  cost[2]:=value(getmsg('LTTCGI',''));
  cost[3]:=value(getmsg('LTTCBB',''));
  repeat
    prfmsg('LTILMNU','');
    repeat
      prfmsg('LTILPMT','');
      ini(bigbyte);
    until bigbyte in [0..5];
    case bigbyte of
      1:begin
          printf(systat.textpath+'ILOTTO.MSG');
          pausescr;
        end;
      2:begin
          prfmsg('LTFPREM',cstr(thisuser.filepoints));
          pausescr;
        end;
      3:if pynq(getmsg('LTPYN',cstr(cost[1]))) then threeofakind(cost[1]);
      4:if pynq(getmsg('LTPYN',cstr(cost[2]))) then guessit(cost[2]);
      5:if pynq(getmsg('LTPYN',cstr(cost[3]))) then baseball(cost[3]);
      0:;
    end;
  until bigbyte=0;
end;

{ Run the nightly drawing. }
procedure nightlotto;
var uzer:userrec;  { Caller account }
    pick:pickitrec; uf:file of userrec;  { Menu selection, File of caller accounts }
    pickfile:file of pickitrec;  { File of pickit records }
    tick:set of 1..42;  { Tick options }
    i,j,k,unum,numwin,nummat,fourwin,fivewin:integer;  { Unum value, Winning count, Matching numbers, Winning combination }
    tt:array[1..6] of integer;  { Transfer time }
    tmp:astr;
    okeydokey,cool:boolean;  { Okeydokey flag, Cool flag }

  { Process a winning entry. }
  function winner:boolean;
  var i,counter:integer;  { Running count }
  begin
    counter:=0;
    for i:=1 to 6 do if thisuser.pickit[i] in tick then inc(counter);
    winner:=(counter=6);
  end;

begin
  assign(uf,systat.systempath+'USER.LST');
  unum:=0; numwin:=0; nummat:=0; okeydokey:=FALSE; tick:=[];
  fourwin:=value(getmsg('LTPIX4W','')); fivewin:=value(getmsg('LTPIX5W',''));
  randomize;

  for i:=1 to 6 do begin k:=random(41)+1; tick:=tick+[k]; tt[i]:=k; end;

  {$I-} assign(pickfile,systat.systempath+'LOTTERY.DAT'); reset(pickfile); {$I+}
  if ioresult=0 then begin
    read(pickfile,pick);
    for i:=1 to 6 do pick.lastpick[i]:=tt[i];
    seek(pickfile,filepos(pickfile)-1);
    write(pickfile,pick);
    close(pickfile);
  end;

  {$I-} reset(uf); {$I+}
  if ioresult=0 then okeydokey:=TRUE;
  {$I-} reset(pickfile); {$I+}
  okeydokey:=((okeydokey) and (ioresult=0));

  If okeydokey then begin read(pickfile,pick); close(pickfile); end;

  if okeydokey then while not eof(uf) do begin
    read(uf,uzer); inc(unum);
    if ((not uzer.deleted) and (unum>0) and (uzer.haspickit) and (winner)) then inc(numwin);
  end;
  close(uf); unum:=0;

  {$I-} reset(uf); {$I+}

  if ioresult=0 then while not eof(uf) do begin
    read(uf,uzer);
    if ((not uzer.deleted) and (unum>0) and (uzer.haspickit)) then begin
      uzer.haspickit:=FALSE;
      for i:=1 to 6 do if uzer.pickit[i] in tick then inc(nummat);
      case nummat of
        4:begin
            ssm(abs(unum),getmsg('LTNL4W',cstr(fourwin)));
            uzer.filepoints:=uzer.filepoints+fourwin;
            {$I-} assign(pickfile,systat.systempath+'LOTTERY.DAT'); rewrite(pickfile); {$I+}
            if ioresult=0 then begin
              for i:=2 to 10 do pick.winners[i]:=pick.winners[i-1];
              tmp:=uzer.name; j:=length(tmp);
              if j > 34 then tmp[0]:=chr(34) else for i:=1 to 34-j do tmp:=tmp+' ';
              pick.winners[1]:=tmp;
              tmp:=cstr(pick.jackpot div numwin)+' Points'; j:=length(tmp);
              if j > 15 then tmp[0]:=chr(15) else for i:=1 to 15-j do tmp:=tmp+' ';
              pick.winners[1]:=pick.winners[1]+tmp+date;
              pick.jackpot:=0;
              write(pickfile,pick);
              close(pickfile);
            end;
          end;
        5:begin
            ssm(abs(unum),getmsg('LTNL5W',cstr(fivewin)));
            uzer.filepoints:=uzer.filepoints+fivewin;
            {$I-} assign(pickfile,systat.systempath+'LOTTERY.DAT'); rewrite(pickfile); {$I+}
            if ioresult=0 then begin
              for i:=2 to 10 do pick.winners[i]:=pick.winners[i-1];
              tmp:=uzer.name; j:=length(tmp);
              if j > 34 then tmp[0]:=chr(34) else for i:=1 to 34-j do tmp:=tmp+' ';
              pick.winners[1]:=tmp;
              tmp:=cstr(pick.jackpot div numwin)+' Points'; j:=length(tmp);
              if j > 15 then tmp[0]:=chr(15) else for i:=1 to 15-j do tmp:=tmp+' ';
              pick.winners[1]:=pick.winners[1]+tmp+date;
              pick.jackpot:=0;
              write(pickfile,pick);
              close(pickfile);
            end;
          end;
        6:begin
            ssm(abs(unum),getmsg('LTNL6W',cstr(pick.jackpot div numwin)));
            uzer.filepoints:=uzer.filepoints+(pick.jackpot div numwin);
            {$I-} assign(pickfile,systat.systempath+'LOTTERY.DAT'); rewrite(pickfile); {$I+}
            if ioresult=0 then begin
              for i:=2 to 10 do pick.winners[i]:=pick.winners[i-1];
              tmp:=uzer.name; j:=length(tmp);
              if j > 34 then tmp[0]:=chr(34) else for i:=1 to 34-j do tmp:=tmp+' ';
              pick.winners[1]:=tmp;
              tmp:=cstr(pick.jackpot div numwin)+' Points'; j:=length(tmp);
              if j > 15 then tmp[0]:=chr(15) else for i:=1 to 15-j do tmp:=tmp+' ';
              pick.winners[1]:=pick.winners[1]+tmp+date;
              pick.jackpot:=0;
              write(pickfile,pick);
              close(pickfile);
            end;
          end;
      end;
      seek(uf,filepos(uf)-1);
      write(uf,uzer);
    end else begin
      uzer.haspickit:=FALSE;
      for i:=1 to 6 do uzer.pickit[i]:=0;
      seek(uf,filepos(uf)-1);
      write(uf,uzer);
    end;
    inc(unum);
  end;
  close(uf); reset(uf); cool:=true;
  if ioresult=0 then while (not (eof(uf))) And (Cool) do begin
    read(uf,uzer);
    if uzer.name=thisuser.name then begin thisuser:=uzer; cool:=false; end;
  end;
  close(uf);
end;

{ Play the number selection lottery. }
procedure pickitlotto;
var bigbyte,i,j:byte; k,gz:integer;  { Draw result }
    pick:pickitrec;  { Menu selection }
    pickfile:file of pickitrec;  { File of pickit records }
    sure:boolean;  { Confirmation received }

  { Report a winning play. }
  function verygood:boolean;
  var okay:boolean; q:integer;  { Okay flag }
  begin
    okay:=FALSE;
    okay:=thisuser.pickit[i] in [1..42];
    for q:=1 to 6 do
      if q<>i then
        if thisuser.pickit[q]=thisuser.pickit[i] then okay:=false;
    verygood:=okay;
  end;

begin
  gz:=value(getmsg('LTTCPS',''));
  {$I-}
  assign(pickfile,systat.systempath+'LOTTERY.DAT');
  reset(pickfile);
  {$I+}
  If IOResult=0 then begin read(pickfile,pick); close(pickfile); end
  else begin
    rewrite(pickfile);
    pick.jackpot:=0;
    for i:=1 to 6 do pick.lastpick[i]:=0;
    for i:=1 to 10 do pick.winners[i]:=noone+date;
    pick.numsold:=0;
    write(pickfile,pick);
    close(pickfile);
  end;
  repeat
    prfmsg('LTPIXM','');
    repeat
      prfmsg('LTPIXP','');
      ini(bigbyte);
    until bigbyte in [0..7];
    case bigbyte of
      1:begin
          printf(systat.textpath+'PLOTTO.MSG');
          pausescr;
        end;
      2:begin
          prfmsg('LTFPREM',cstr(thisuser.filepoints));
          pausescr;
        end;
      3:begin
          prfmsg('LTPIXJP',cstr(pick.jackpot));
          pausescr;
        end;
      4:begin
          prfmsg('LTPIXPW','');
          for i:=1 to 10 do prfmsg('LTPIXWL',cstr(i)+'~'+pick.winners[i]);
          prfmsg('LTPIXPZ','');
          pausescr;
        end;
      5:begin
          prfmsg('LTPIXST','');
          if thisuser.haspickit then begin
            varstr:=cstr(thisuser.pickit[1]);
            for i:=2 to 6 do varstr:=varstr+'~'+cstr(thisuser.pickit[i]);
            prfmsg('LTPIXSA',varstr);
          end else prfmsg('LTPIXSB','');
          varstr:=cstr(pick.numsold)+'~'+cstr(pick.jackpot)+'~'+cstr(pick.lastpick[1]);
          for i:=2 to 6 do varstr:=varstr+'~'+cstr(pick.lastpick[i]);
          prfmsg('LTPIXND',varstr);
          pausescr;
        end;
      6:begin
          prfmsg('LTPIXBY','');
          if thisuser.haspickit then prfmsg('LTPIXAB','')
          else if pynq(getmsg('LTPYN',cstr(gz))) then begin
            thisuser.filepoints:=thisuser.filepoints-gz;
            thisuser.haspickit:=TRUE;
            pick.jackpot:=pick.jackpot+gz;
            inc(pick.numsold);
            prfmsg('LTPIXBZ','');
            repeat
              prfmsg('LTPIXQC','');
              ini(j);
            until j in [1..2];
            case j of
              1:begin
                  randomize;
                  for i:=1 to 6 do thisuser.pickit[i]:=random(41)+1;
                  varstr:=cstr(thisuser.pickit[1]);
                  for i:=2 to 6 do varstr:=varstr+'~'+cstr(thisuser.pickit[i]);
                  prfmsg('LTPIXQP',varstr);
                end;
              2:begin
                  randomize;
                  sure:=FALSE;
                  repeat
                    for i:=1 to 6 do
                      repeat
                        prfmsg('LTPIXCC',cstr(i));
                        inu(thisuser.pickit[i]);
                      until verygood;
                    varstr:=cstr(thisuser.pickit[1]);
                    for i:=2 to 6 do varstr:=varstr+'~'+cstr(thisuser.pickit[i]);
                    prfmsg('LTPIXCY',varstr);
                    if pynq(getmsg('LTPIXOK','')) then sure:=TRUE;
                  until sure;
                end;
            end;
{            nl; }
            pausescr;
          end;
        end;
      7:if mso then begin
           nightlotto;
        end;
      0:;
    end;
  until bigbyte=0;
  {$I-} rewrite(pickfile); {$I+}
  If Ioresult=0 then begin
    write(pickfile,pick);
    close(pickfile);
  end;
end;

{ Offer the lottery games. }
procedure lotto;
var bigbyte:byte;  { Draw result }
begin
  repeat
    prfmsg('LTMENU','');
    repeat
      prfmsg('LTPMT','');
      ini(bigbyte);
    until bigbyte in [0..4];
    case bigbyte of
      1:begin
          printf(systat.systempath+'GLOTTO.MSG');
          pausescr;
        end;
      2:begin
          prfmsg('LTFPREM',cstr(thisuser.filepoints));
          pausescr;
        end;
      3:instantlotto;
      4:if systat.lottonight then pickitlotto else
          prfmsg('LTNOPIX',systat.sysopname);
      0:;
    end;
  until bigbyte=0;
end;

END.

