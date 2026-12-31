{ÖÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ·
 º ú                        Revelation BBS Systems                          ú º
 º                          ÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍ                            º
 º                                                                            º
 º FileName   : ONELINER.PAS                                                  º
 º Description: OneLiners Feature                                             º
 º Version    : v0.1000                                                       º
 º                                                                            º
 º ú                                                                        ú º
 ÓÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ½}
{$A+,B+,E+,F+,G+,I+,L+,N-,O+,R-,S+,V-}
unit oneliner;

interface
  procedure oneliners;

implementation

uses
 dos,crt,common;

Const
  MaxAmtOnes=14;  {0-14 is 15}
type
  OneRec = string;  {Only 15 Oneliners Max Now, Possible Of As Many As We Want
                     Possible Sysop Option Maybe!}
var
  amtoneliners:integer;  { Stored one-line messages }

{ List one-line messages. }
Procedure List;
Var
  OneFil:File Of OneRec;  { File of one records }
  One:OneRec;  { One-line message }
  I:Integer;
Begin
  prfmsg('ONEHEADR','');
  {$I-}
  assign(OneFil,Systat.Systempath+'ONELINER.DAT');
  reset(OneFil);
  {$I+}
  if IOResult=0 then begin
    i:=0;
    while not eof(OneFil) and (i<=MaxAmtOnes) do begin
      one:='';
      read(OneFil,One);
      varstr:=One; prfmsg('ONELIST',varstr);
      inc(i);
    end;
    AmtOneLiners:=i-1;   {AmtOneLiners Is Now The Amount Of Oneliners Present}
    close(OneFil);
  end else prfmsg('ONENONE','');
  prfmsg('ONEBOTM','');
End;

{ Post a one-line message. }
Procedure Add;
var
  OneFil:File Of OneRec;  { File of one records }
  One,TempOne:OneRec;  { One-line message }
  I,J:Integer; Temp:String;
begin
  {$I-}
  assign(OneFil,Systat.SystemPath+'ONELINER.DAT');
  reset(OneFil);
  {$I+}
  if IOResult<>0 then rewrite(OneFil);
  prfmsg('ONEGETIT','');
  mpl(77); inputl(Temp,77);
  if AmtOneLiners<MaxAmtOnes then seek(OneFil,AmtOneLiners+1) else begin
    for i:=0 to MaxAmtOnes-1 do begin
      seek(OneFil,i+1);
      read(OneFil,TempOne);
      seek(OneFil,i);
      write(OneFil,TempOne);
    end;
    seek(OneFil,AmtOneLiners);
  end;
  One:=Temp;
  write(OneFil,One);
  Close(OneFil);
end;

{ Browse or post one-liners. }
Procedure OneLiners;
Begin
  AmtOneLiners:=-1;
  List;
  if pynq(getmsg('ONEADDYQ','')) then Add;
End;

end.
