{ÖÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ·
 º ú                        Revelation BBS Systems                          ú º
 º                          ÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍ                            º
 º                                                                            º
 º FileName   : SYSOP7M.PAS                                                   º
 º Description: Menu Editor - Command Editor                                  º
 º Version    : v0.1500                                                       º
 º                                                                            º
 º ú                                                                        ú º
 ÓÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ½}
{$A+,B+,E+,F+,I+,L+,N-,O+,R-,S+,V-}
unit sysop7m;

interface

uses
  crt, dos, overlay,
  common,
  file9,
  menus2,
  sysop1;

procedure memm(scurmenu:astr; var menuchanged:boolean);

implementation

{ Modify a command. }
procedure memm(scurmenu:astr; var menuchanged:boolean);
var i1,i2,ii,z:integer;
    c:char;
    s:astr;
    b:byte;
    abort,
    next,
    bb:boolean;
begin
  NL;
  prt('^5^1Begin Editing At Which ^9[^21^9-^2'+cstr(noc)+'^9]: ^2'); inu(ii);
  c:=' ';
  if (ii>=1) and (ii<=noc) then begin
    while (c<>'Q') and (not hangup) do begin
      repeat
        with cmdr^[ii] do begin
          if (c<>'?') then begin
            cls;
            sprint('^5^1Menu Filename: ^1'+scurmenu);
            writetop('Command #'+cstr(ii)+' Of '+cstr(noc));
            writebox('');
            with cmdr^[ii] do begin
              writebox('^9[^21^9]^1 Description   :^5'+sdesc);
              writebox('^9[^22^9]^1 Cmd Letters   :^5'+ckeys);
              writebox('^9[^23^9]^1 ACS Required  :^5"'+acs+'"');
              writebox('^9[^24^9]^1 CmdKeys       :^5'+cmdkeys);
              writebox('^9[^25^9]^1 MString       :^5'+mstring);
              s:='';
              if (hidden in commandflags) then s:='Hidden';
              if (unhidden in commandflags) then begin
                if (s<>'') then s:=s+', ';
                s:=s+'UnHidden';
              end;
              if (s='') then s:='None';
              writebox('^9[^26^9]^1 Flags         :^5'+s);
              if systat.multiline then
              writebox('^9[^27^9]^1 Node Status   :^5'+NodeStatus);
              writebox('^9[^2Q^9]^1 Quit');
            end;
            writebox(''); writebottom;
          end;
          printacr('', abort, next);
          prt('^5^1Command Edit ^9[^2?^9/^2Help^9]: ^1');
          onek(c,'Q1234567[]FJL?'^M);
          nl;
          case c of
            '1':begin
                  prt('^5^1New Description: ');
									inputwn1(sdesc,80,'CE',menuchanged);
                end;
            '2':begin
                  prt('^5^1New Command Letters: '); mpl(14); input(s,14);
                  if (s<>'') then begin ckeys:=s; menuchanged:=TRUE; end;
                end;
            '3':begin
                  prt('^5^1New Security String: '); mpl(20);
									inputwn1(acs,20,'E',menuchanged);
                end;
            '4':begin
                  prt('^5^1New Command Type: '); mpl(2); input(s,2);
                  if (length(s)=2) then begin cmdkeys:=s; menuchanged:=TRUE; end;
                end;
            '5':begin
                  prt('^5^1New Command Data: '); mpl(60);
									inputwn1(mstring,80,'CE',menuchanged);
                end;
            '6':begin
                  If (Hidden In CommandFlags) then begin
                   CommandFlags:=CommandFlags-[Hidden];
                   CommandFlags:=CommandFlags+[UnHidden];
                  End
                  Else If (UnHidden In CommandFlags) then begin
                   CommandFlags:=CommandFlags-[Hidden];
                   CommandFlags:=CommandFlags-[UnHidden];
                  End
                  Else begin
                   CommandFlags:=CommandFlags+[Hidden];
                   CommandFlags:=CommandFlags-[UnHidden];
                  End;
                  MenuChanged:=TRUE;
(*
                  print('(H)idden command  -  (U)nhidden command');
                  nl;
                  prt('Choose : '); onek(c,'QHU'^M);
                  bb:=menuchanged; menuchanged:=TRUE;
                  case c of
                    'H':if (hidden in commandflags) then
                          commandflags:=commandflags-[hidden]
                     else commandflags:=commandflags+[hidden];
                    'U':if (unhidden in commandflags) then
                          commandflags:=commandflags-[unhidden]
                     else commandflags:=commandflags+[unhidden];
                  else
                        menuchanged:=bb;
                  end;
                  c:=#0;
*)
                end;
            '7':if systat.multiline then begin         {95á8}
                  prt('^5^1New OnLine Status: '); mpl(40);
									inputwn1(NodeStatus,40,'CE',menuchanged);
                end;
            '[':if (ii>1) then dec(ii) else c:=' ';
            ']':if (ii<noc) then inc(ii) else c:=' ';
            'F':if (ii<>1) then ii:=1 else c:=' ';
            'J':begin
                  prt('Jump to entry: ');
                  input(s,3);
                  if (value(s)>=1) and (value(s)<=noc) then ii:=value(s) else c:=' ';
                end;
            'L':if (ii<>noc) then ii:=noc else c:=' ';
            '?':ee_help;
          end;
        end;
      until (c in ['Q','[',']','F','J','L']) or (hangup);
    end;
  end;
end;

end.
