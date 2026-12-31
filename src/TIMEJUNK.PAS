{ÖÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ·
 º ú                        Revelation BBS Systems                          ú º
 º                          ÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍ                            º
 º                                                                            º
 º FileName   : TIMEJUNK.PAS                                                  º
 º Description: Time/Date Functions                                           º
 º Version    : v0.1000                                                       º
 º                                                                            º
 º ú                                                                        ú º
 ÓÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ½}
{$A+,B+,E+,F+,I+,L+,N-,O+,R-,S+,V-}
unit timejunk;

interface

uses dos,overlay;

type
  packdate=array[1..3] of byte;
  packtime=array[1..3] of byte;
  packdatetimepp=^packdatetime;
  packdatetime=array[1..6] of byte;   { packdate + packtime, in that order }
  ldatetimerec=
  record
    year,month,day,hour,min,sec,sec100:word;
  end;

procedure pt2dt(pt:packtime; var dt:ldatetimerec);
procedure dt2pt(dt:ldatetimerec; var pt:packtime);
procedure pd2dt(pd:packdate; var dt:ldatetimerec);
procedure dt2pd(dt:ldatetimerec; var pd:packdate);
procedure pdt2dt(pdt:packdatetime; var dt:ldatetimerec);
procedure dt2pdt(dt:ldatetimerec; var pdt:packdatetime);
procedure getdatetime(var dt:ldatetimerec);
procedure getpackdatetime(pdtpp:packdatetimepp);
procedure getdayofweek(var dow:byte);
procedure s2pd(s:string; var pd:packdate; var errors:byte);
function pdt2dat(pdtpp:packdatetimepp; dow:byte):string;
Function NetDate(NetStr:string):string;
function msgdt(pdtpp:packdatetimepp):string;
function pdt2mdyhms(pdtpp:packdatetimepp):string;

implementation

{ Decode a packed time. }
procedure pt2dt(pt:packtime; var dt:ldatetimerec);
begin
  with dt do begin
    hour:=((pt[1] and 248) shr 3);
    min:=((pt[1] and 7) shl 3)+((pt[2] and 224) shr 5);
    sec:=((pt[2] and 31) shl 1)+((pt[3] and 128) shr 7);
    sec100:=(pt[3] and 127);
  end;
end;

{ Pack the time fields. }
procedure dt2pt(dt:ldatetimerec; var pt:packtime);
begin
  with dt do begin
    pt[1]:=((hour and 31) shl 3)+((min and 56) shr 3);
    pt[2]:=((min and 7) shl 5)+((sec and 62) shr 1);
    pt[3]:=((sec and 1) shl 7)+(sec100 and 127);
  end;
end;

{ Decode a packed date. }
procedure pd2dt(pd:packdate; var dt:ldatetimerec);
begin
  with dt do begin
    year:=((pd[1] shl 7)+((pd[2] and 254) shr 1))+1800;
    month:=((pd[2] and 1) shl 3)+((pd[3] and 224) shr 5);
    day:=(pd[3] and 31);
    hour:=0; min:=0; sec:=0;
  end;
end;

{ Pack the date fields. }
procedure dt2pd(dt:ldatetimerec; var pd:packdate);
begin
  with dt do begin
    pd[1]:=(((year-1800) and 32641) shr 7);
    pd[2]:=(((year-1800) and 127) shl 1)+((month and 8) shr 3);
    pd[3]:=((month and 7) shl 5)+(day and 31);
  end;
end;

{ Unpack the date and time fields. }
procedure pdt2dt(pdt:packdatetime; var dt:ldatetimerec);
var pd:packdate;  { Argument to pd2dt }
    pt:packtime;  { Argument to pt2dt }
begin
  pd[1]:=pdt[1]; pd[2]:=pdt[2]; pd[3]:=pdt[3];
  pt[1]:=pdt[4]; pt[2]:=pdt[5]; pt[3]:=pdt[6];
  pd2dt(pd,dt); pt2dt(pt,dt);
end;

{ Pack the date and time fields. }
procedure dt2pdt(dt:ldatetimerec; var pdt:packdatetime);
var pd:packdate;  { Argument to dt2pd }
    pt:packtime;  { Argument to dt2pt }
begin
  dt2pd(dt,pd); dt2pt(dt,pt);
  pdt[1]:=pd[1]; pdt[2]:=pd[2]; pdt[3]:=pd[3];
  pdt[4]:=pt[1]; pdt[5]:=pt[2]; pdt[6]:=pt[3];
end;

{ Read the system date and time. }
procedure getdatetime(var dt:ldatetimerec);
var dow:word;  { Calendar fields }
begin
  getdate(dt.year,dt.month,dt.day,dow);
  gettime(dt.hour,dt.min,dt.sec,dt.sec100);
end;

{ Read the system date and time. }
procedure getpackdatetime(pdtpp:packdatetimepp);
var dt:ldatetimerec;  { Calendar and clock fields }
begin
  getdatetime(dt);
  dt2pdt(dt,pdtpp^);
end;

{ Determine the weekday. }
procedure getdayofweek(var dow:byte);
var y,m,d,dd:word;  { Calendar fields }
begin
  getdate(y,m,d,dd);
  dow:=dd;
end;

{ Parse a packed date. }
procedure s2pd(s:string; var pd:packdate; var errors:byte);
var dt:ldatetimerec;  { Calendar and clock fields }
    m,d,y:longint;
    y1,m1,d1,dow1:word;  { Calendar fields }
    zz:integer;
begin
  errors:=0;
  while (pos(' ',s)<>0) do delete(s,pos(' ',s),1);
  while (pos('-',s)<>0) do s[pos('-',s)]:='/';
  val(copy(s,1,pos('/',s)-1),m,zz);
  s:=copy(s,pos('/',s)+1,length(s)-pos('/',s));
  val(copy(s,1,pos('/',s)-1),d,zz);
  s:=copy(s,pos('/',s)+1,length(s)-pos('/',s));
  val(s,y,zz);
  if ((m<1) or (m>12)) then begin errors:=1; exit; end;
  if ((d<1) or (d>31)) then begin errors:=1; exit; end;
  if ((y>=0) and (y<100)) then begin
    getdate(y1,m1,d1,dow1);
    y1:=(y1 div 100)*100;
    inc(y,y1);
  end;
  if (y<1800) then begin errors:=1; exit; end;
  with dt do begin
    year:=y; month:=m; day:=d;
    hour:=0; min:=0; sec:=0; sec100:=0;
  end;
  dt2pd(dt,pd);
end;

{ Format a network date. }
Function NetDate(NetStr:string):string;
Var
 Day,Month,Year:string[2];  { Calendar fields }
 time:string[6];  { File time stamp }

 { Convert text to uppercase. }
 Function AllCaps(s:string):string;
 Var
  i:integer;
 Begin
  for i:=1 to length(s) do s[i]:=upcase(s[i]);
  allcaps:=s;
 End;

Begin
 If Pos('JAN',AllCaps(NetStr))<>0 then Month:='01'
 Else If Pos('FEB',AllCaps(NetStr))<>0 then Month:='02'
 Else If Pos('MAR',AllCaps(NetStr))<>0 then Month:='03'
 Else If Pos('APR',AllCaps(NetStr))<>0 then Month:='04'
 Else If Pos('MAY',AllCaps(NetStr))<>0 then Month:='05'
 Else If Pos('JUN',AllCaps(NetStr))<>0 then Month:='06'
 Else If Pos('JUL',AllCaps(NetStr))<>0 then Month:='07'
 Else If Pos('AUG',AllCaps(NetStr))<>0 then Month:='08'
 Else If Pos('SEP',AllCaps(NetStr))<>0 then Month:='09'
 Else If Pos('OCT',AllCaps(NetStr))<>0 then Month:='10'
 Else If Pos('NOV',AllCaps(NetStr))<>0 then Month:='11'
 Else If Pos('DEC',AllCaps(NetStr))<>0 then Month:='12';
 Day:=copy(NetStr,1,2);
 Year:=copy(NetStr,8,2);
 Time:=copy(NetStr,11,14);

 NetDate:=Month+'/'+Day+'/'+Year+' '+Time;

End;


{ Format a message timestamp. }
function msgdt(pdtpp:packdatetimepp):string;
var s,x:string;
    pdt:packdatetime;  { Date and time stamp }
    dt:ldatetimerec;  { Calendar and clock fields }
    i:integer;
    ispm:boolean;  { Afternoon indicator }
begin
  pdt:=pdtpp^;
  pdt2dt(pdt,dt);
  with dt do begin
    str(month,x); s:=x+'/';
    str(day,x); s:=s+x+'/';
    str(year,x); s:=s+copy(x,3,2);
    s:=s+' ';
    i:=hour; ispm:=(i>=12);
    if (ispm) then
      if (i>12) then dec(i,12);
    if (not ispm) then
      if (i=0) then i:=12;
    str(i,x); s:=s+x+':';
    str(min,x); if (min<10) then x:='0'+x; s:=s+x;
    if (ispm) then s:=s+'p' else s:=s+'a';
{    s:=s+'m';}
  end;
  msgdt:=s;
end;

{ Format a packed timestamp. }
function pdt2dat(pdtpp:packdatetimepp; dow:byte):string;
var s,x:string;
    pdt:packdatetime;  { Date and time stamp }
    dt:ldatetimerec;  { Calendar and clock fields }
    i:integer;
    ispm:boolean;  { Afternoon indicator }
begin
  pdt:=pdtpp^;
  pdt2dt(pdt,dt);
  with dt do begin
    i:=hour; ispm:=(i>=12);
    if (ispm) then
      if (i>12) then dec(i,12);
    if (not ispm) then
      if (i=0) then i:=12;
    str(i,x); s:=x+':';
    str(min,x); if (min<10) then x:='0'+x; s:=s+x+' ';
    if (ispm) then s:=s+'p' else s:=s+'a';
    s:=s+'m  '+
         copy('SunMonTueWedThuFriSat',dow*3+1,3)+' '+
         copy('JanFebMarAprMayJunJulAugSepOctNovDec',(month-1)*3+1,3)+' ';
    str(day,x); s:=s+x+', ';
    str(year,x); s:=s+x;
  end;
  pdt2dat:=s;
end;

{ Format a packed timestamp. }
function pdt2mdyhms(pdtpp:packdatetimepp):string;
var pdt:packdatetime;  { Date and time stamp }
    dt:ldatetimerec;  { Calendar and clock fields }
    s:string;

  { Convert a number to text. }
  function cstr(i:integer):string;
  var s:string;
  begin
    str(i,s); if (i<10) then s:='0'+s;
    cstr:=s;
  end;

begin
  pdt:=pdtpp^;
  pdt2dt(pdt,dt);
  with dt do
    s:=cstr(month)+'/'+cstr(day)+'/'+cstr(year)+' '+
       cstr(hour)+':'+cstr(min)+':'+cstr(sec)+'.'+cstr(sec100);
  pdt2mdyhms:=s;
end;


(*                      |               |
                        |               |
             Byte #1    |    Byte #2    |    Byte #3
         ===============|===============|===============
         4 3 2 1 0 9 8 7|6 5 4 3 2 1 0 9|8 7 6 5 4 3 2 1
         `---------------------------' `-----' `-------'
                Year    |              Month     Day
               (15 bits)|             (4 bits) (5 bits)
                        |               |
                        |               |
             Byte #1    |    Byte #2    |    Byte #3
         ===============|===============|===============
         4 3 2 1 0 9 8 7|6 5 4 3 2 1 0 9|8 7 6 5 4 3 2 1
         `-------' `---------' `---------' `-----------'
           Hour      Minute      Second |  1/100 Seconds
         (5 bits)   (6 bits)    (6 bits)|    (7 bits)
                        |               |
*)

end.
