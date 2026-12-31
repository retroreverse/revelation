{ÖÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ·
 º ú                        Revelation BBS Systems                          ú º
 º                          ÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍ                            º
 º                                                                            º
 º FileName   : MISC2.PAS                                                     º
 º Description: Bulletins/BBS List                                            º
 º Version    : v0.2000                                                       º
 º                                                                            º
 º ú                                                                        ú º
 ÓÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ½}
{$A+,B+,E+,F+,I+,L+,N-,O+,R-,S+,V-}
unit misc2;

interface

uses
  crt, dos, overlay,
  common,
  file2;

procedure pstat;
procedure bulletins(par:astr);
procedure abbs;

implementation

{ Display personal statistics. }
procedure pstat;
var c:char;
begin
  outkey(^L);
  with systat do begin
    varstr:=newuserpw+'~';
    if (Not AllowNewUsers) then varstr:=varstr+'Closed' else varstr:=varstr+'Open';
    varstr:=varstr+'~'+cstr(numusers)+'~'+cstr(callernum)+'~'+dat;
    varstr:=varstr+'~'+cstr(systat.todayzlog.active);
    varstr:=varstr+'~'+cstr(systat.todayzlog.calls);
    varstr:=varstr+'~'+cstr(systat.todayzlog.pubpost);
    varstr:=varstr+'~'+cstr(systat.todayzlog.privpost);
    varstr:=varstr+'~'+cstr(systat.todayzlog.fback);
    varstr:=varstr+'~'+cstr(systat.todayzlog.uploads)+'~'+aonoff(sysop,'In','Out');
    varstr:=varstr+'~'+cstrl(freek(0))+'k'+'~';
    if (lowtime=hitime) then varstr:=varstr+'None'
    else
      varstr:=varstr+tch(cstr(lowtime div 60))+':'+tch(cstr(lowtime mod 60))+' to '+
                tch(cstr(hitime div 60))+':'+tch(cstr(hitime mod 60));
    prfmsg('MSCPSTAT',varstr);
  end;
  if (not useron) then begin
    prfmsg('MSCPSTAK','');
    getkey(c);
  end;
end;

{ Offer the bulletin list and display selected entries. }
procedure bulletins(par:astr);
var filv:text;  { Working text stream }
    main,subs,s:astr;  { Argument to printf, Subs text }
    i:integer;
begin
  prfmsg('MSCBULIN','');
  if (par='') then
    if (systat.bulletprefix='') then
      par:='bulletin;bullet'
    else
      par:='bulletin;'+systat.bulletprefix;
  if (pos(';',par)<>0) then begin
    main:=copy(par,1,pos(';',par)-1);
    subs:=copy(par,pos(';',par)+1,length(par)-pos(';',par));
  end else begin
    main:=par;
    subs:=par;
  end;
  printf(main);
  if (not nofile) then
    repeat
      i:=8-length(subs); if (i<1) then i:=1;
      prfmsg('MSCBULPT','');
      input(s,i); s:=sqoutsp(s);
      if (not hangup) then begin
        if (s='') then s:='Q';
        if (s='?') then printf(main);
        if ((s<>'Q') and (s<>'?') and (s<>'')) then printf(subs+s);
      end;
    until ((s='Q') or (hangup));
end;


{ Display the BBS directory. }
procedure abbs;
var filvar:text;  { Stream for systat.textpath }
    s,i1,i2:astr;
    c:char;
    tf:text;  { Stream for systat.textpath }
    there,abort,next:boolean;  { There flag, Cancellation requested, Skip to the next entry }
begin
  abort:=FALSE; next:=FALSE;
  if (not (ramsg in thisuser.ac)) then begin
    prfmsg('MSCADDBI','');
      repeat
        prfmsg('MSCADDEN',systat.bbsphone);
        mpl(12); input(i1,12);
      until (length(i1)=12) or (i1='') or hangup;
      assign(tf,systat.textpath+'bbslist.msg');
      {$I-} reset(tf); {$I+}
      nofile:=(ioresult<>0);
      there:=FALSE;
      if (not nofile) then begin
        while not eof(tf) do begin
          readln(tf,s);
          if (copy(s,1,12)=i1) then there:=TRUE;
        end;
        close(tf);
      end;
      if (there) then begin
        if (i1<>'') then prfmsg('MSCADDAT','') else prfmsg('MSCADDAB','');
        i1:='';
      end;
      s:=i1;
      if (s<>'') then begin
        prfmsg('MSCADDES','');
        mpl(41); inputl(i1,41);
        s:=mln(getmsg('MSCCNUM','')+s+'  '+getmsg('MSCCBBS','')+i1,56);

        prfmsg('MSCADDEB','');
        mpl(4); input(i2,4);
        if (i2='') then s:=s+'        '
        else
         s:=s+getmsg('MSCCBBR','')+'  '+getmsg('MSCBOBR','')+getmsg('MSCCBPS','')+i2+getmsg('MSCCBBR','')+getmsg('MSCBCBR','');
        if (i1<>'') then begin
          prfmsg('MSCADDEP','');
          mpl(11);
          input(i1,11);
          if (i1<>'') then
          s:=s+getmsg('MSCCPBR','')+' '+getmsg('MSCPOBR','')+getmsg('MSCCPRG','')+i1+getmsg('MSCCPBR','')+getmsg('MSCPCBR','');
          prfmsg('MSCADDOP',s);
          if pynq(getmsg('MSCADDIW','')) then begin
            assign(filvar,systat.textpath+'bbslist.msg');
            {$I-} append(filvar); {$I+}
            if (ioresult<>0) then begin
              assign(filvar,systat.textpath+'bbslist.msg');
              rewrite(filvar);
            end;
            writeln(filvar,s);
            close(filvar);
            sysoplog('Added to BBS list:');
            sl1(s);
          end;
        end;
      end;
  end else prfmsg('MSCADDNA','');
end;

end.
