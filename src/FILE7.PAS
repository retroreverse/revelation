{ ASCII file transfers. }
{$A+,B+,E+,F+,I+,L+,N-,O+,R-,S+,V-}
unit file7;

interface

uses
  crt,dos,overlay,
  file0,
  common;

procedure recvascii(fn:astr; var dok:boolean; tpb:real);
procedure sendascii(fn:astr);

implementation

{ Receive a plain text file. }
procedure recvascii(fn:astr; var dok:boolean; tpb:real);
var f:file;  { Working binary file }
    r1:array[0..1023] of byte;
    byte_count,start_time:longint;  { Bytes transferred, Transfer start time }
    bytes_this_line,kbyte_count,line_count:integer;  { Line length, Kilobytes transferred, Lines transferred }
    b:byte;
    start,abort,error,done,timeo,kba,prompti:boolean;  { Loop control, cancellation and selection state }
    c:char;

    { Poll the keyboard during transfer. }
    procedure checkkb;
    var c:char;
    begin
      if (keypressed) then begin
        c:=readkey;
        if (c=#27) then begin
          abort:=TRUE; done:=TRUE; kba:=TRUE;
          prfmsg('FBAULA','');
        end;
      end;
    end;

begin
  abort:=FALSE; done:=FALSE; timeo:=FALSE; kba:=FALSE;
  line_count:=0; start:=FALSE;
  start_time:=trunc(timer); byte_count:=0;
  assign(f,fn);
  {$I-} rewrite(f,1); {$I+}
  if (ioresult<>0) then begin
    if (useron) then prfmsg('FBDEUUL','');
    done:=TRUE; abort:=TRUE;
  end;
  prompti:=pynq(getmsg('FBYWPIQ',''));
  if (useron) then prfmsg('FBAULHDR','');
  while (not done) and (not hangup) do begin
    error:=TRUE;
    checkkb;
    if (kba) then begin
      done:=TRUE;
      abort:=TRUE;
    end;
    if (not kba) then
      if (prompti) then begin
        com_flush_rx;
        sendcom1('>');
      end;
    if (not done) and (not abort) and (not hangup) then begin
      start:=FALSE;
      error:=FALSE;
      checkkb;
      if (not done) then begin
        bytes_this_line:=0;
        repeat
          getkey(c); b:=ord(c);
          if (b=26) then begin
            start:=TRUE; done:=TRUE;
            if (useron) then prfmsg('FBAULEOF','');
          end else begin
            if (b<>10) then begin         (* ignore LF *)
              r1[bytes_this_line]:=b;
              bytes_this_line:=bytes_this_line+1;
            end;
          end;
        until (bytes_this_line>250) or (b=13) or (timeo) or (done);
        if (b<>13) then begin
          r1[bytes_this_line]:=13;
          bytes_this_line:=bytes_this_line+1;
        end;
        r1[bytes_this_line]:=10;
        bytes_this_line:=bytes_this_line+1;
        seek(f,byte_count);
        {$I-} blockwrite(f,r1,bytes_this_line); {$I+}
        if (ioresult<>0) then begin
          if (useron) then prfmsg('FBAULDE','');
          done:=TRUE; abort:=TRUE;
        end;
        inc(line_count);
        byte_count:=byte_count+bytes_this_line;
      end;
    end;
  end;
  close(f);
  kbyte_count:=0;
  while (byte_count>1024) do begin
    inc(kbyte_count);
    byte_count:=byte_count-1024;
  end;
  if (byte_count>512) then inc(kbyte_count,1);
  if (hangup) then abort:=TRUE;
  if (abort) then erase(f)
  else begin
    varstr:=cstr(line_count)+'~'+cstr(kbyte_count);
    prfmsg('FBAULCNT',varstr);
    if (timer<start_time) then start_time:=start_time-24*60*60;
  end;
  dok:=not abort;
end;

{ Transmit a plain text file. }
procedure sendascii(fn:astr);
var f:file of char;  { File of char records }
    i:integer;
    c,c1:char;
    abort:boolean;  { Cancellation requested }

  { Check for a transfer control key. }
  procedure ckey;
  begin
    checkhangup;
    while (not empty) and (not abort) and (not hangup) do begin
      if (hangup) then abort:=TRUE;
      c1:=inkey;
      if (c1=^X) or (c1=#27) or (c1=' ') then abort:=TRUE;
      if (c1=^S) then getkey(c1);
    end;
  end;

begin
  assign(f,fn);
  {$I-} reset(f); {$I+}
  if (ioresult<>0) then prfmsg('FBNOFILE','') else begin
    abort:=FALSE;
    prfmsg('FBAULBEG','');
    repeat getkey(c) until (c=^M) or (hangup);
    while (not hangup) and (not abort) and (not eof(f)) do begin
      read(f,c); if (outcom) then sendcom1(c);
      if (c<>^G) then write(c);
      ckey;
    end;
    close(f);
    prompt(^Z);
    prfmsg('FBAULXFC','');
  end;
end;

end.
