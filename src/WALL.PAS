{ÖÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ·
 º ú                        Revelation BBS Systems                          ú º
 º                          ÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍ                            º
 º                                                                            º
 º FileName   : WALL.PAS                                                      º
 º Description: The Grafitti Wall                                             º
 º Version    : v0.1000                                                       º
 º                                                                            º
 º ú                                                                        ú º
 ÓÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ½}
{ NOTE - INCORPORATE A SYSOP FUNCTION TO CLEAR WALL AND CLEAR USERS POINTER    }
{$A+,B+,E+,F+,G+,I+,L+,N-,O+,R-,S+,V-}
unit wall;

interface
  procedure mainwall;

implementation

uses
 dos,crt,common;

type
  wallrec = record
    line1,line2,line3:string;
    name:string[40];
  end;
  {The new wallrecord}

var
  filename:string[80];

Procedure Readit;
var
  Infix : file of wallrec;
  wall:wallrec;
  I,current : byte;
  readstring : string [80];
  abort,next:boolean;

begin
  {$I-}
  assign(infix,filename);
  reset(infix);
  {$I+}
  if IOResult=0 then begin
    if (thisuser.wallread>filesize(infix)) or (thisuser.wallread < 1) then
      thisuser.wallread:=1;
    if thisuser.wallread>1 then seek(infix,thisuser.wallread);
    current:=0; abort:=false;
    While (not (eof(infix))) And (Not (Abort)) do begin
      inc(current);
      read(infix,wall);
      prfmsg('WALTOP','');
      varstr:=wall.name+'~'+wall.line1+'~'+wall.line2+'~'+wall.line3;
      prfmsg('WALBODY',varstr);
      if current=4 then begin
        pausescr;
        current:=0;
      end;
    end;
    prfmsg('WALBOT','');
    thisuser.wallread:=filepos(infix);    {Reassign last read position}
    close(infix);
  end;
end;

Procedure Appendit;
var
  Outer : file of wallrec;
  wall:wallrec;
begin
  {$I-}
  assign(outer,filename);
  reset(outer);
  {$I+}
  if IOResult<>0 then begin
    Assign(Outer,filename);
    Rewrite(outer);
  end else seek(outer,filesize(outer));   {Skip to end of data file}
  {Set up the output to the file}

  fillchar(wall,sizeof(wall),#00);  {Initialization}

  prfmsg('WALINP','');
  fastwrite('[1;34m');
	inputwc(wall.line1,79);
  inputwc(wall.line2,79);
  inputwc(wall.line3,79);
  {Get use input of what they want to say}

  wall.name:=thisuser.name;   {Assign the user who wrote this to the record}
  write(outer,wall);
  Close(Outer);
end;

procedure mainwall;
begin
  filename:=systat.systempath+'wall.msg';
  prfmsg('WALHDR','');
  readit;
  if pynq(getmsg('WALWYLAQ','')) then appendit;
end;

end.
