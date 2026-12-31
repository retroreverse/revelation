{ Conference setup. }
unit conf;

interface
  procedure initializeconfs(InitFiles:Boolean;InitMsgs:Boolean);

implementation

uses dos,common,msg0,msg2;

{ Initialize conference data. }
procedure initializeconfs(InitFiles:Boolean;InitMsgs:Boolean);

var ulfo,test,dork:boolean;  { File area data was open }
    i,tempval:integer;


begin

  prfmsg('COMINITC','');

  if InitMsgs then begin
    for i:=1 to maxboards do mconfpk^[i]:=0; {Nil It Out}
    i:=1;
    tempval:=1;

    while (i<=maxboard) do begin

      {Read THIS Message Base Info..}
      ulfo:=(filerec(bf).mode<>fmclosed);
      if (not ulfo) then reset(bf);
      if ((i>=0) and (i<=filesize(bf)-1)) then begin
        seek(bf,i-1);    {95á10}
        read(bf,memboard);
      end; {Finish Reading THIS Message Base Info.}

      if aacs(memboard.acs) then begin
        if (msgconf<>0) then begin      {If Conferencing ON}
          if confacs(msgconf,memboard.acs) then begin
             mconfpk^[tempval]:=i;
             inc(tempval);
          end;
        end else begin                  {If Conferencing OFF/Inactive}
             mconfpk^[tempval]:=i;
             inc(tempval);
        end;
      end;   {if not access to the board, or any of above, then not packed.}
      inc(i);
    end;
{    board:=mconfpk^[1];    }
    changeboard(mconfpk^[2]);     {iM - Don't ask me WHY these two are}
    changeboard(mconfpk^[1]);     {necessary, but they ARE!  Arrgh..}
    numboards:=tempval-1;
  end;    {Finish Initializing Msgs}

  if initfiles then begin   {Begin Initializing FILES.}

    for i := 0 to maxuboards do fconfpk^[i]:=0; {Nil It Out}
    i:=0;  tempval:=0;

    While (I<=maxulb) do begin

      {Read THIS File Base's Info..}
      ulfo:=(filerec(ulf).mode<>fmclosed);
      if (not ulfo) then reset(ulf);
      if ((i>=0) and (i<=filesize(ulf)-1)) then begin
        seek(ulf,i);
        read(ulf,memuboard);
      end; {Finish Reading THIS File Base Info.}

      if aacs(memuboard.acs) then begin

        if (fileconf<>0) then begin      {ie: if NOT just logging on}
          if confacs(fileconf,memuboard.acs) then begin
             fconfpk^[tempval]:=i;
             inc(tempval);
          end;
        end else begin               {if JUST logging on, no confs req'd.}
             fconfpk^[tempval]:=i;
             inc(tempval);
        end;

      end;   {if not access to the board, or any of above, then not packed.}

      inc(i);
    end;

    fileboard:=fconfpk^[0];
    maxfboard:=tempval-1;
  end;         {Done FILE CONFERENCING}
end;
end.

