{ÖÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ·
 º ú                        Revelation BBS Systems                          ú º
 º                          ÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍ                            º
 º                                                                            º
 º FileName   : SYSOP1.PAS                                                    º
 º Description: Protocol Editor                                               º
 º Version    : v0.1500                                                       º
 º                                                                            º
 º ú                                                                        ú º
 ÓÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ½}
{$A+,B+,E+,F+,G+,I+,L+,N-,O+,R-,S+,V-}
unit sysop1;

interface

procedure ee_help;
procedure exproedit;

implementation

uses
  crt, dos,
  common,
  file1,
  menus2;

var menuchanged:boolean;  { Unsaved edits }
    x:integer;  { Selected entry }

{ Show editor help. }
procedure ee_help;
begin
  nl;
  sprint('        ^5^9ÕÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍ¸');
  sprint('        ^5^9³ ^2Editing Commands ^9³Û');
  sprint('        ^5^9ÔÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍ¾Û');
  sprint('        ^5^9  ßßßßßßßßßßßßßßßßßßß'); nl;
  sprint('^5^9[^2#^9]^1 Modify Item         ^9[^2CR^9]^1 Redisplay Screen');
  sprint('^9[^2[^9]^1 Back One Entry      ^9[^2]^9]^1 Foreward One Entry');
  sprint('^9[^2J^9]^1 Jump To Entry       ^9[^2F^9]^1 First Entry In List');
  sprint('^9[^2L^9]^1 Last Entry In List  ^9[^2Q^9]^1 Quit And Save');
  nl;
end;

{ Edit external transfer protocols. }
procedure exproedit;
const sepr9=#3#5+#3#9+':'+#3#5;
var wrd:word;
    i1,i2,ii,xloaded:integer;  { Loaded entry number }
    c:char;
    abort,next:boolean;  { Cancellation requested, Skip to the next entry }
    st:astr;

  { Delete a protocol entry. }
  procedure xed(i:integer);
  var x:integer;
  begin
    if (i>=0) and (i<=filesize(xf)-1) then begin
      if (i>=0) and (i<filesize(xf)-1) then
        for x:=i to filesize(xf)-2 do begin
          seek(xf,x+1); read(xf,protocol);
          seek(xf,x); write(xf,protocol);
        end;
      seek(xf,filesize(xf)-1); truncate(xf);
    end;
  end;

  { Find an unused index number. }
  function newindexno:longint;
  var xpr:protrec;  { Transfer protocol settings }
      i,j:integer;
  begin
    reset(xf);
    j:=-1;
    for i:=1 to filesize(xf) do begin
      read(xf,xpr);
      if (xpr.permindx>j) then j:=xpr.permindx;
    end;
    inc(j);
    newindexno:=j;
  end;

  { Insert a protocol entry. }
  procedure xei(i:integer);
  var x:integer;
  begin
    if (i>=0) and (i<=filesize(xf)) and (filesize(xf)<maxprotocols) then begin
      for x:=filesize(xf)-1 downto i do begin
        seek(xf,x); read(xf,protocol);
        write(xf,protocol);  (* to next record *)
      end;
      with protocol do begin
        xbstat:=[xbxferokcode];
        ckeys:='!';
        descr:=#3#9+'['+#3#2+'!'+#3#9+'] '+#3#1+'New Protocol';
        acs:='';
        templog:='';
        uloadlog:=''; dloadlog:='';
        ulcmd:='QUIT'; dlcmd:='QUIT';
        for x:=1 to 6 do begin ulcode[x]:=''; dlcode[x]:=''; end;
        envcmd:='';
        dlflist:='';
        maxchrs:=128;
        logpf:=0; logps:=0;
        permindx:=newindexno;
        bidirect:=false;
        for x:=1 to 10 do res[x]:=0;
      end;
      seek(xf,i); write(xf,protocol);
    end;
  end;

  { Choose between upload and download. }
  function udq:integer;
  var c:char;
  begin
    prt('^5^1What Type ^9[^2U^9/^2Upload^9, ^2D^9/^2Download^9]: ^1');
    onek(c,'DU'); nl;
    if (c='U') then udq:=1 else udq:=2;
  end;

  { Replace a matching substring. }
  function substone(src,old,new:astr):astr;
  var p:integer;
  begin
    p:=pos(old,src);
    if (p>0) then begin
      insert(new,src,p+length(old));
      delete(src,p,length(old));
    end;
    substone:=src;
  end;

  { Show protocol substitution codes. }
  function showpmci(s:astr):astr;
  begin
    s:=substone(s,'%B',#3#3+'%B'+#3#1);
    s:=substone(s,'%C',#3#3+'%C'+#3#1);
    s:=substone(s,'%F',#3#3+'%F'+#3#1);
    s:=substone(s,'%G',#3#3+'%G'+#3#1);
    s:=substone(s,'%L',#3#3+'%L'+#3#1);
    s:=substone(s,'%P',#3#3+'%P'+#3#1);
    s:=substone(s,'%T',#3#3+'%T'+#3#1);
    showpmci:=s;
  end;

  { Modify a protocol entry. }
  procedure xem;
  var s:astr;
      i,j,i1,i2,ii:integer;
      c,c1:char;
      bb:byte;
      changed,b:boolean;  { Unsaved edits }

    { Suppress fields for built-in protocols. }
    function cfip(pt:integer; s:astr):astr;
    begin
      if (pt<1) or (pt>5) then cfip:=s else cfip:='';
    end;

    { Quote a nonempty value or mark it absent. }
    function nnon(s:astr):astr;
    begin
      if (s<>'') then nnon:='"'+s+'"' else nnon:='*None*';
    end;

    { Format a Boolean as yes or no. }
    function yesno(xx:boolean):astr;
    begin
      if xx=false then yesno:='No ';
      if xx=true then yesno:='Yes';
    end;

    { Print a protocol entry. }
    procedure pprint(s:astr);
    var i:integer;
    begin
      s:=showpmci(s);
      cl(1);
      for i:=1 to length(s) do
        if ((s[i]=#3) and (i<>length(s))) then begin
          cl(ord(s[i+1]));
          inc(i);
        end else
          outkey(s[i]);
      nl;
    end;

  begin
    xloaded:=-1;
    prt('^5^1Begin Editing At Which ^9[^20^9-^2'+cstr(filesize(xf)-1)+'^9]: ^1'); inu(ii);
    c:=' ';
    if (ii>=0) and (ii<=filesize(xf)-1) then begin
      while (c<>'Q') and (not hangup) do begin
        if (xloaded<>ii) then begin
          seek(xf,ii); read(xf,protocol);
          xloaded:=ii; changed:=FALSE;
        end;
        with protocol do
          repeat
            if (c<>'?') then begin
              cls;
              abort:=FALSE; next:=FALSE; i:=1;
              while ((i<=18) and (not abort)) do begin
                case i of
                  1:writetop('Protocol #'+cstr(ii)+' Of '+cstr(filesize(xf)-1));
                  2:writebox('');
                  3:writebox('[^2!^9] ^1Type/Protocl:^2'+
                      aonoff(xbactive in xbstat,'Active','NOT ACTIVE')+' - '+
                      aonoff(xbisbatch in xbstat,'Batch Protocol','Single Protocol')+
                      aonoff(xbisresume in xbstat,' - RESUME protocol',''));
                  4:writebox('[^21^9] ^1Keys/Descrip:^2"'+ckeys+'" / "'+descr+'^2"');
                  5:writebox('[^22^9] ^1ACS Required:^2 "'+acs+'"');
                  6:writebox('[^23^9] ^1Temp. Log   :^2 '+nnon(templog));
                  7:writebox('[^24^9] ^1<U>L Log    :^2 '+nnon(uloadlog));
                  8:if bidirect=false then writebox('    ^1<D>L Log    :^2 '+nnon(dloadlog))
                       else writebox('    ^1<D>L Log    :^2 N/A for BiDirectional Prot.');
                  9:writebox('[^25^9] ^1<U>L Command:^2 '+nnon(ulcmd));
                  10:if bidirect=false then writebox('    ^1<D>L Command: ^2'+nnon(dlcmd))
                       else writebox('    ^1<D>L Command: ^2N/A for BiDirectional Prot.');
                  11:writebox('[^26^9] ^1Codes Mean  :^2'+aonoff(xbxferokcode in xbstat,
                     'Transfer OK','Transfer Bad'));
                  12:begin
                       s:='[^27^9] ^1<U>L Codes  :^2';
                       for j:=1 to 6 do
                         s:=s+mln('('+cstr(j)+')"'+ulcode[j]+'" ',10);
                       writebox(copy(s,1,length(s)-1));
                     end;
                  13:begin
                     if bidirect=false then
                       begin
                         s:='    ^1<D>L Codes  :^2';
                         for j:=1 to 6 do
                           s:=s+mln('('+cstr(j)+')"'+dlcode[j]+'" ',10);
                         writebox(copy(s,1,length(s)-1));
                       end else begin
                         writebox('    ^1<D>L Codes  :^2 N/A for BiDirectional Prot.');
                       end;
                     end;

                  14:writebox('[^2E^9] ^1Environ. cmd: ^2'+nnon(envcmd));
                  15:writebox('[^2I^9] ^1DL File list: ^2'+nnon(dlflist));
                  16:writebox('[^2C^9] ^1Max DOS chrs:^2'+cstr(maxchrs)+
                           '   ^9[^2P^9] ^1Log position: ^1Filename: ^2'+cstr(logpf)+
                           ' ^1- Status: ^2'+cstr(logps));
                  17:writebox('^9[^2B^9] ^1BiDirectional Protocol?: '+yesno(bidirect));
                  18:writebottom;
                end;
                inc(i);
                wkey(abort,next);
              end;
            end;
            nl;
            prt('^5^1Edit Menu ^9[^2?^9/^2Help^9]: ^1'); onek(c,'Q!1234567BCEIP[]FJL?'^M);
            nl;
            case c of
              '!':begin
                    repeat
                      writetop('Protocol Types');
                      writebox('[^21^9] ^1Protocol Active   :^2'+syn(xbactive in xbstat));
                      writebox('[^22^9] ^1Is Batch Protocol :^2'+syn(xbisbatch in xbstat));
                      writebox('[^23^9] ^1Is Resume Protocol:^2'+syn(xbisresume in xbstat));
                      writebottom;
                      nl;
                      prt('^5^1Select ^9[^21^9-^23^9, ^2Q^9/^2Quit^9]: ^1'); onek(c,'Q123'^M);
                      nl;
                      if (c in ['1'..'3']) then begin
                        changed:=TRUE;
                        case c of
                          '1':if (xbactive in xbstat) then
                                xbstat:=xbstat-[xbactive]
                              else xbstat:=xbstat+[xbactive];
                          '2':if (xbisbatch in xbstat) then
                                xbstat:=xbstat-[xbisbatch]
                              else xbstat:=xbstat+[xbisbatch];
                          '3':if (xbisresume in xbstat) then
                                xbstat:=xbstat-[xbisresume]
                              else xbstat:=xbstat+[xbisresume];
                        end;
                      end;
                    until ((not (c in ['1'..'3'])) or (hangup));
                    c:=#0;
                  end;
              '1':begin
                    prt('New Command Keys: '); mpl(14); input(s,14);
                    if (s<>'') then begin
                      if (s<>ckeys) then changed:=TRUE;
                      ckeys:=s;
                    end;
                    nl;
                    print('New Description -');
                    prt(':'); cl(1); inputwc(s,40);
                    if (s<>'') then begin
                      if (s<>descr) then changed:=TRUE;
                      descr:=s;
                    end;
                  end;
              '2':begin
                    prt('New ACS: '); mpl(20);
                    inputwn(acs,20,changed);
                  end;
              '3':begin
                    print('New Temp. Log -');
                    prt(':'); inputwn(templog,25,changed);
                  end;
              '4':case udq of
                    1:begin
                        print('New Permanent Upload Log -');
                        prt(':'); inputwn(uloadlog,25,changed);
                      end;
                    2:begin
                        print('New Permanent Download Log -');
                        prt(':'); inputwn(dloadlog,25,changed);
                      end;
                  end;
              '5':begin
                    s:=#0#0#0; j:=udq;
                    prt('^5^1Type ^9[^2A^9/^2Ascii^9, ^2C^9/^2Command^9, ^2E^9/^2External^9, ^2O^9/^2Off^9]: ^1');
                    onek(c,^M'ACEO'); nl;
                    case c of
                      'A':s:='ASCII';
                      'C':begin
                            prt('^5^1Command Type ^9[^2B^9/^2Batch^9, ^2N^9/^2Next^9, ^2Q^9/^2Quit^9]: ^1');
                            onek(c,'BNQ'^M);
                            case c of
                              'B':s:='BATCH';
                              'N':s:='NEXT';
                              'Q':s:='QUIT';
                            end;
                          end;
                      'E':begin
                            if (j=1) then print('New Upload Command Line -')
                              else print('New Download Command Line -');
														prt(':'); inputwn1(s,78,'E',changed);
                          end;
                      'O':if pynq('Set To Null String [Y/N]: ') then s:='';
                    end;
                    if (s<>#0#0#0) then begin
                      changed:=TRUE;
                      case j of
                        1:ulcmd:=s;
                        2:dlcmd:=s;
                      end;
                    end;
                    c:=#0;
                  end;
              '6':begin
                    if (xbxferokcode in xbstat) then
                      xbstat:=xbstat-[xbxferokcode]
                      else xbstat:=xbstat+[xbxferokcode];
                    changed:=TRUE;
                  end;
              '7':begin
                    case udq of
                      1:begin
                          print('New Upload Codes -'); nl;
                          for i:=1 to 6 do begin
                            prt('^5^1Code #'+cstr(i)+' ^9[^2"'+ulcode[i]+'"^9]: ^1');
                            inputwn(ulcode[i],6,changed);
                          end;
                        end;
                      2:begin
                          print('New Download Codes -'); nl;
                          for i:=1 to 6 do begin
                            prt('^5^1Code #'+cstr(i)+' ^9[^2"'+dlcode[i]+'"^9]: ^1');
                            inputwn(dlcode[i],6,changed);
                          end;
                        end;
                    end;
                  end;
              'B':begin
                    BiDirect:=not BiDirect;
                    changed:=TRUE;
                  end;

              'C':begin
                    prt('New Max. DOS Chrs In Command Line: '); inu(i);
                    if (not badini) then begin
                      if (i<>maxchrs) then changed:=TRUE;
                      maxchrs:=i;
                    end;
                  end;
              'E':begin
                    print('New Environment Setup Command Line -');
                    prt(':'); inputwn(envcmd,60,changed);
                  end;
              'I':begin
                    print('New Batch File List -');
                    prt(':'); inputwn(dlflist,25,changed);
                  end;
              'P':begin
                    prt('New "Filename" Log Position ['+cstr(logpf)+']: ');
                    inu(i);
                    if (not badini) then begin
                      if (i<>logpf) then changed:=TRUE;
                      logpf:=i;
                    end;
                    prt('New "Status" Log Position ['+cstr(logps)+']: ');
                    inu(i);
                    if (not badini) then begin
                      if (i<>logpf) then changed:=TRUE;
                      logps:=i;
                    end;
                  end;
              '[':if (ii>0) then dec(ii) else c:=' ';
              ']':if (ii<filesize(xf)-1) then inc(ii) else c:=' ';
              'F':if (ii<>0) then ii:=0 else c:=' ';
              'J':begin
                    prt('Jump To Entry: ');
                    input(s,3);
                    if ((value(s)>=0) and (value(s)<=filesize(xf)-1)) then
                      ii:=value(s) else c:=' ';
                  end;
              'L':if (ii=filesize(xf)-1) then c:=' ' else ii:=filesize(xf)-1;
              '?':ee_help;
            end;
          until (pos(c,'Q[]FJL')<>0) or (hangup);
        if (changed) then begin
          seek(xf,xloaded); write(xf,protocol);
          changed:=FALSE;
        end;
      end;
    end;
  end;

  { Reposition a protocol entry. }
  procedure xep;
  var i,j,k:integer;
  begin
    prt('^5^1Move Which Protocol ^9[^20^9-^2'+cstr(filesize(xf)-1)+'^9]: ^1'); inu(i);
    if ((not badini) and (i>=0) and (i<=filesize(xf)-1)) then begin
      prt('^5^1Move Before Which Protocol ^9[^20^9-^2'+cstr(filesize(xf))+'^9]: ^1'); inu(j);
      if ((not badini) and (j>=0) and (j<=filesize(xf)) and
          (j<>i) and (j<>i+1)) then begin
        xei(j);
        if (j>i) then k:=i else k:=i+1;
        seek(xf,k); read(xf,protocol);
        seek(xf,j); write(xf,protocol);
        if (j>i) then xed(i) else xed(i+1);
      end;
    end;
  end;

  { Format a protocol selection key. }
  function nar(c:char):char;
  begin
    if c='@' then nar:=' ' else nar:=c;
  end;

begin
  reset(xf); xloaded:=-1; c:=#0;
  repeat
    if (c<>'?') then
    begin
      cls; abort:=FALSE;
      printacr(#3#5+'  # '+sepr9+#3#5+'ACS       '+sepr9+#3#5+'Description',abort,next);
      printacr(#3#9+' ÄÄÄ:ÄÄÄÄÄÄÄÄÄÄ:ÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ',abort,next);
      ii:=0;
      seek(xf,0);
      while (ii<=filesize(xf)-1) and (not abort) do begin
        read(xf,protocol);
        with protocol do begin
          printacr(aonoff((xbactive in xbstat),#3#8+'+',#3#8+'-')+
                   #3#5+mn(ii,3)+' '+#3#2+mln(acs,10)+' '+
                   #3#1+descr,abort,next);
          inc(ii);
        end;
      end;
    end;
    nl;
    prt('^5^1Protocol Editor ^9[^2?^9/^2Help^9]: ^1');
    onek(c,'QDIEP?'^M);
    case c of
      '?':begin
            nl;
            sprint('        ^5^9ÕÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍ¸');
            sprint('        ^5^9³ ^2Protocol Commands ^9³Û');
            sprint('        ^5^9ÔÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍ¾Û');
            sprint('        ^5^9  ßßßßßßßßßßßßßßßßßßßß'); nl;
            sprint('^5^9[^2D^9]^1 Delete Protocol     ^9[^2I^9]^1 Insert Protocol');
            sprint('^9[^2E^9]^1 Edit A Protocol     ^9[^2P^9]^1 Position Protocol');
            sprint('^9[^2CR^9]^1 ReDisplay Screen   ^9[^2Q^9]^1 Quit');
            nl;
          end;
      'D':begin
            prt('^5^1Protocol To Delete ^9[^20^9-^2'+cstr(filesize(xf)-1)+'^9]: ^1'); inu(ii);
            if (ii>=0) and (ii<=filesize(xf)-1) then begin
              seek(xf,ii); read(xf,protocol);
              nl; sprint('^1Protocol: ^5'+protocol.descr);
              if pynq('Delete This Protocol [Y/N]: ') then
              begin
                sysoplog('* Deleted Protocol: '+protocol.descr); xed(ii);
              end;
            end;
          end;
      'I':begin
            prt('^5^1Protocol To Insert Before ^9[^20^9-^2'+cstr(filesize(xf))+'^9]: ^1'); inu(ii);
            if (ii>=0) and (ii<=filesize(xf)) then
            begin
              xei(ii); sysoplog('* Inserted New Protocol');
            end;
          end;
      'E':xem;
      'P':xep;
    end;
  until ((c='Q') or (hangup));
  close(xf);
end;

end.
