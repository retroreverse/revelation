{ÖÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ·
 º ú                        Revelation BBS Systems                          ú º
 º                          ÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍ                            º
 º                                                                            º
 º FileName   : CFGLISTS.PAS                                                  º
 º Description: Configurable Listings Module                                  º
 º Version    : v0.1000                                                       º
 º                                                                            º
 º ú                                                                        ú º
 ÓÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ½}
{$A+,B+,E+,F+,I+,L+,N-,O+,R-,S+,V-}
unit CFGLISTS;

interface

procedure cfglisttop(foundfile:boolean; var inf:Text; listtype:word);
procedure cfglistbot(foundfile:boolean; var inf:Text; listtype:word);

{
  Types:  1 = Message Area List   5 = Who's On-Line
          2 = File Area List      6 = NUV Results
          3 = User List           7 = FSE Header
          4 = Last Caller List    Not Using System: Message HEADERS
}

implementation

uses dos,common;


{ Draw the configuration list heading. }
procedure cfglisttop(foundfile:boolean; var inf:text; listtype:word);
var abort,next:boolean;  { Cancellation requested, Skip to the next entry }
    temp: string; i:integer;

Begin
 abort:=FALSE; next:=FALSE;

 if not foundfile then
   case listtype of
     1:prfmsg('CFGMSGT',''); {Message Areas}
     2:prfmsg('CFGFILT',''); {File Areas}
     3:prfmsg('CFGUALT',stripcolor(systat.bbsname)); {User List}
     4:prfmsg('CFGLCLT',''); { Last Caller List }
     5:prfmsg('CFGWOLT',''); {Who's OnLine}
     6:prfmsg('CFGNUVT',''); {NUV Results}
     7:;
   end
 else
   for i:=1 to 4 do begin
     readln(inf,temp);
     if (temp<>'') then printacr(temp,abort,next);
   end;

end;

{---------------------------------------------------------------------------}

{ Draw the configuration list footer. }
procedure cfglistbot(foundfile:boolean; var inf:text; listtype:word);

var abort,next:boolean;  { Cancellation requested, Skip to the next entry }
    temp:string;

begin
 abort:=FALSE; next:=FALSE;

 if (not foundfile) then
   case listtype of
     1:prfmsg('CFGMSGB',''); {Message Areas}
     2:prfmsg('CFGFILB',''); {File Areas}
     3:prfmsg('CFGUALB',''); {User List}
     4:prfmsg('CFGLCLB',''); {Last Callers}
     5:prfmsg('CFGWOLB',''); {Who's OnLine}
     6:prfmsg('CFGNUVB',''); {NUV Results}
     7:;
   end
 else while (not eof(inf)) and (not abort) do begin
   readln(inf,temp);
   printacr(temp,abort,next);
 end;

end;

end.
