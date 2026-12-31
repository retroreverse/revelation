{ÖÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ·
 º ú                        Revelation BBS Systems                          ú º
 º                          ÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍ                            º
 º                                                                            º
 º FileName   : NEWVOTE.PAS                                                   º
 º Description: New User Voting                                               º
 º Version    : v0.1000                                                       º
 º                                                                            º
 º ú                                                                        ú º
 ÓÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ½}
{$A+,B+,E+,F+,G+,I+,L+,N-,O+,R-,S+,V-}

unit newvote;

interface
uses
  crt,dos,common,overlay;

procedure nuvote;
procedure newuserquest(readorwrite:byte; thename:astr; fname:string);
procedure initnuvotes(view:boolean);
procedure addvote(Descript:astr; fname:astr);

implementation
uses miscx,sysop3,uedit, CfgLists;

type coment=record
       who:string[36];  { Voter name }
       txt:astr;  { Ballot text }
     end;

var uf:file of userrec;  { File of caller accounts }

{ Display applicant information. }
procedure userstuff(x: boolean; vd:nvote; var didwedoshit:boolean);
var
  user: userrec;  { Caller account }
  userfil: file of userrec;  { File of caller accounts }

begin
  assign(userfil,systat.systempath+'user.lst');
  {$I-} reset(userfil); {$I+}
  seek(userfil,vd.whonum);
  read(userfil,user);
  seek(userfil,vd.whonum);
  didwedoshit:=true;
  if (x=true) then autoval(user,vd.whonum)
    else deletee(user,vd.whonum);
  write(userfil,user);
  close(userfil);
end;

{ Initialize new user ballots. }
procedure initnuvotes(view:boolean);
var vdata:file of nvote;  { File of nvote records }
    cv:integer;  { Loop index }
    vd:nvote;  { Vote data }
    Abort,Next,FoundFile:Boolean;  { Cancellation requested, Skip to the next entry, Match located }
    InF:Text;  { Stream for NUVFile }
    NUVFile,Temp,Work:String;  { Result of GetTextFileName, Result of temp }

begin
  assign(vdata,systat.systempath+'nuv.dat');
  {$I-} reset(vdata); {$I+}
  if (ioresult<>0) then begin
    rewrite(vdata);
    vd.who:='<< No User >>'; vd.whonum:=0; vd.numa:=0;
    vd.numno:=0; vd.numyes:=0; vd.descript:=''; vd.fname:='';
    for cv:=0 to numvoteqs-1 do write(vdata,vd);
  end;
  reset(vdata);
  if view then begin

    If ThisUser.AreaListNumber>0 then begin
      NUVFile:=Systat.TextPath+'NUVLST'+cstr(ThisUser.AreaListNumber);
      NUVFile:=GetTextFileName(NUVFile);
      If NUVFile='' then FoundFile:=FALSE Else FoundFile:=TRUE;
    End Else FoundFile:=FALSE;

    Abort:=FALSE;
    Next:=FALSE;

    If FoundFile then begin
      Assign(InF,NUVFile);
      Reset(InF);
    end;

    CfgListTOP(FoundFile,InF,6);
    if FoundFile Then ReadLn(InF,Temp);

    while not eof(vdata) do begin
      read(vdata,vd);
      if not FoundFile then begin
        varstr:=vd.who+'~'+cstr(vd.numyes)+'~'+cstr(vd.numno)+'~'+cstr(vd.numa);
        prfmsg('NVSTO1',varstr);
        if systat.usevalups=1 then begin
          varstr:=vd.fname+'~'+vd.descript;
          prfmsg('NVSTO2',varstr);
        end;
      end else begin
        work:=temp;
        ReplaceCode('WA',vd.who,40,Work);
        ReplaceCode('WB',cstr(vd.whonum),4,Work);
        ReplaceCode('WY',cstr(vd.numyes),2,Work);
        ReplaceCode('WN',cstr(vd.numno),2,Work);
        ReplaceCode('WT',cstr(vd.numa),3,Work);
        if systat.usevalups=1 then ReplaceCode('WF',vd.fname,12,Work);
        if systat.usevalups=1 then ReplaceCode('WD',vd.descript,40,Work);
        PrintAcr(Work,Abort,Next);
      end;

    end;

    CfgListBOT(FoundFile, InF, 6);
    if FoundFile then close(Inf);
  end;
  close(vdata);
end;

{*********************Begin Questionaire****************************}
{ Collect the applicant questionnaire. }
procedure newuserquest(readorwrite:byte; thename:astr; fname:string);
type
  questptr=^qnode;
  infoo = record
    placex:byte;  { Display coordinates }
    placey:byte;  { Display coordinates }
    amount:byte;  { Vote count }
  end;

  qnode = record
    info:infoo;  { Entry details }
    next:questptr;  { Skip to the next entry }
  end;

var
  infofile:text;  { Working text stream }
  answerfile:text;  { Working text stream }
  qlist:questptr;  { Question list }
  base:char;  { Message base name }
  c:char;

  { Read the questionnaire. }
  procedure ReadQuestionaire;
  var
    temper,temp:string;  { Saved ch1 }
    b,i,amount,j:byte;  { Vote count }
    ch,ch1,ch2:char;  { Input character }
    printit,charin:boolean;  { Display this entry, Key pressed }
  begin
    assign(infofile,systat.textpath+fname+'.INF');
    reset(infofile);
    {Sets up the info file for reading}

    assign(answerfile,systat.textpath+fname+'.ASW');
    {$I-} append(answerfile); {$I+}
    if ioresult <> 0 then rewrite(answerfile);
    writeln(answerfile,'NAME: '+thename); {THISUSER.NAME}
    {Sets up the asw file for writeing}

    cls;  {clear both my screen and the users in reality}
    while (not eof(infofile)) and (not hangup) do begin
      while (not eoln(infofile)) and (not hangup) do begin
	checkhangup;
	printit:=false;
	read(infofile,ch);
	if ch='&' then begin
	  read(infofile,ch1);
	  read(infofile,ch2);
	  temper:='';
	  temp:='';
	  if (ch1 in ['0'..'9']) then begin
	    temper:=ch1;
	    if (ch2 in ['0'..'9']) then temper:=temper+ch2;
	    amount:=value(temper);
	    i:=1;
	    j:=1;
	    charin:=false;
	    c:=' ';
(*          while c<>#13{(i<=amount)} do begin
	      getkey(c);
	      case c of
		#8 : begin
		       If i>1 then begin
			 fastwrite(c);
			 fastwrite(' ');
			 fastwrite(c);
			 dec(i);
			 j:=I;
		       end;
		     end;
		{#13 : begin
			j:=i;
			i:=amount+1;
		      end; }
		else begin
		  If (I<=amount) and (c<>#13) then begin
		    charin:=true;
		    temp[i]:=c;
		    fastwrite(temp[i]);
		    inc(i);
		    j:=i;
		  end;
		end;
	      end;
	      if i>amount then fastwrite(^G);
	    end;
	    if charin then
	      temp[0]:=chr(j-1); *)
	    inputmain(temp,amount,'L');
	    writeln(answerfile,temp);

	    { move infofile to the end of the inputted text }
	    for b:=1 to length(temp) do read(infofile,c);

	    { output user-supplied characters to end of field }
	    for b:=length(temp) to amount do begin
	      read(infofile,c);
	      fastwrite(c);
	    end;

(*	    if j>4 then begin

	      for b:=1 to j-4 do
		read(infofile,c);

	    {length <= 4}
	    end else begin
	      read(infofile,c);
	      for i:=j to 4 do
		fastwrite(c);
	    end;
*)

	    {Get us to the right place in the infofile}
	  end else fastwrite(ch+ch1+ch2);   {Not something to read in}

	end else printit:=true;
	if printit then fastwrite(ch);
      end;
      readln(infofile);
      nl;
    end;
    writeln(answerfile,'');
    close(answerfile);
    close(infofile);
  end;

  { Locate the applicant name. }
  procedure skiptothename(username:string);
  var
    temper:string;  { Temper text }
    found:boolean;  { Match located }
  begin
    found:=false;
    while not found and not eof(answerfile) do begin
      readln(answerfile,temper);
      if pos(username,temper) > 0 then found:=true;
    end;
  end;

  { Load questionnaire answers. }
  procedure ReadAnswers;
  var
    temp:string;
    amount:byte;  { Vote count }
    i,b:byte;
    ch,ch1,ch2:char;  { Input character }
    printit:boolean;  { Display this entry }
  begin
    assign(infofile,systat.textpath+fname+'.INF');
    reset(infofile);
    {Sets up the info file for reading}

    assign(answerfile,systat.textpath+fname+'.ASW');
    {$I-} reset(answerfile); {$I+}
    if ioresult=0 then begin
      skiptothename(thename); {Skip to the name in the ASW file}
      cls;  {clear both my screen and the users in reality}
      while not eof(infofile) do begin
	while not eoln(infofile) do begin
	  printit:=false;
	  read(infofile,ch);
	  if ch='&' then begin
	    read(infofile,ch1);
	    read(infofile,ch2);
	    if (ch1 in ['0'..'9']) then begin
	      temp:=ch1;
	      if (ch2 in ['0'..'9']) then temp:=temp+ch2;
	      amount:=value(temp);
	      readln(answerfile,temp);
	      fastwrite(temp);

	      { move infofile to the end of the inputted text }
	      for b:=1 to length(temp) do read(infofile,c);

	      { output user-supplied characters to end of field }
	      for b:=length(temp) to amount do begin
          read(infofile,c);
          fastwrite(c);
	      end;
	      {Get us to the right place in the infofile}
	    end else fastwrite(ch+ch1+ch2);
	  end else printit:=true;   {Not something to read in}
	  if printit then fastwrite(ch);
	end;
	readln(infofile);
	nl;
      end;
    end;
    close(answerfile);
    close(infofile);
  end;

begin
  if (readorwrite=1) and (exist(systat.textpath+fname+'.INF')) then ReadQuestionaire;
  if (readorwrite=0) and (exist(systat.textpath+fname+'.ASW')) then begin
    ReadAnswers;
    fastwrite('[25;1H');
  end;
end;
{********************End Of Questionaire Bullshit*************************}


{ Process one application vote. }
function nuvote1x(answeringall:boolean; qnum:integer; var vd:nvote;
                                            var didwedoshit:boolean):boolean;
var a,s,pva:astr;
    i,tv:integer;
    c:char;
    abort,next,changed,doneyet,b:boolean;  { Cancellation requested, Skip to the next entry, Unsaved edits, Processing complete }
    comment: coment;  { Additional information }
    comm: file of coment;  { File of coment records }


  { Display ballot totals. }
  procedure showvotes;
  begin
    prfmsg('NVVOW',vd.who);
    if pynq(getmsg('NVVINFQ',caps(vd.who))) then begin
      newuserquest(0,vd.who,'infofrm1');
      pausescr;
    end;
  end;

begin
  changed:=FALSE;
  doneyet:=(thisuser.nuv[qnum]<>0);
  showvotes;
  prfmsg('NVASV','');
  if (not (rvoting in thisuser.ac)) and (not hangup) then begin
    b:=false;
    a:='coment'+cstr(qnum)+'.dat';
    assign(comm,systat.systempath+a);
    {$I-} reset(comm); {$I+}
    if (ioresult=0) then begin
      b:=pynq(getmsg('NVVCOMQ',''));
      prfmsg('NVVCOMZ','');
      if (b) then begin
        while (not eof(comm)) do begin
          read(comm,comment);
          prfmsg('NVVCOMT',comment.who+'~'+comment.txt);
        end;
      end;
      close(comm);
    end;
    if (vd.fname<>'') then begin
      prfmsg('NVVFILA','');
      b:=pynq(getmsg('NVVFILQ',''));
      prfmsg('NVVFILB','');
      if b then prfmsg('NVVFILT',vd.fname+'~'+vd.descript);
    end;
    b:=TRUE; (* Not false! *)  (* No kidding! grin -rick *)
    if (b) then begin
      prfmsg('NVB4V','');
      case thisuser.nuv[qnum] of
        0:s:=getmsg('NVVTST1','');
        1:s:=getmsg('NVVTST2','');
        2:s:=getmsg('NVVTST3','');
      end;
      if (doneyet) then prfmsg('NVCURVT',s);
      s:='';
      prfmsg('NVVPT','');
      onek(s[1],'ANY');
      if (s[1]='Y') then s[1]:='1' else if (s[1]='N') then s[1]:='2'
        else if (s[1]='A') then s[1]:='0';
      s[0]:=#1; i:=value(s);
      case i of
        0:prfmsg('NVVCNFA','');
        1:prfmsg('NVVCNFY','');
        2:prfmsg('NVVCNFN','');
      end;
      if (s<>'') and (i>=0) then begin
        if (thisuser.nuv[qnum]=0) and (i>0) then inc(vd.numa);
        if (thisuser.nuv[qnum]<>0) then
          case thisuser.nuv[qnum] of
            1:dec(vd.numyes);
            2:dec(vd.numno);
          end;
        thisuser.nuv[qnum]:=i;
        if (i<>0) then
          case I of
            1:inc(vd.numyes);
            2:inc(vd.numno);
          end;
        changed:=TRUE;
        nl;
        if (i > 0) then b:=pynq(getmsg('NVADDCQ','')) else b:=false;
        if (b) then begin
          fillchar(comment,sizeof(comment),#00);
          prfmsg('NVENTCOM','');
          inputl(comment.txt,75);
          comment.who:=thisuser.name;
          a:=cstr(qnum);
          assign(comm,systat.systempath+'coment'+a+'.dat');
          {$I-}
          reset(comm);
          if IOresult=0 then seek(comm,filesize(comm))
            else rewrite(comm);
          {$I+}
          write(comm,comment);
          close(comm);
          sysoplog('Added a New User Voting Comment:');
          sysoplog(comment.txt);
	end;

        if (vd.numyes>=systat.yesvotes) then begin
          prfmsg('NVAUTOV','');
          userstuff(true,vd,didwedoshit);
          changed:=false;
        end;
        if (vd.numno>=systat.novotes) then begin
          prfmsg('NVAUTOD','');
          userstuff(false,vd,didwedoshit);
          changed:=false;
        end;
      end;
    end;
  end;
  nuvote1x:=changed;
end;

{ Vote on new callers. }
procedure nuvote;
var vdata:file of nvote;  { File of nvote records }
    vd:nvote;  { Vote data }
    i,j,int2,vna:integer;  { Secondary count }
    s,i1,ij:astr;
    abort,next,done,lq,waschanged,skip,didwedoshit:boolean;  { Loop control, cancellation and selection state }

  { Read the selected vote. }
  procedure getvote(qnum:integer);
  begin
    {$I-}
    seek(vdata,qnum-1);
    if IORESULT<>0 then begin
      reset(vdata);
      seek(vdata,qnum-1);
    end;
    read(vdata,vd); {$I+}
  end;

  { Process one ballot. }
  procedure vote1(answeringall:boolean; qnum:integer);
  begin
    getvote(qnum);
    if (nuvote1x(answeringall,qnum,vd,didwedoshit)) then begin
     {$I-} seek(vdata,qnum-1);
      if IOResult=0 then begin
        write(vdata,vd);
        waschanged:=TRUE;
      end;  {$I+}
    end;
  end;

begin
  didwedoshit:=false;
  s:=''; done:=FALSE; lq:=TRUE; waschanged:=FALSE; skip:=TRUE;
  assign(vdata,systat.systempath+'nuv.dat');
  {$I-} reset(vdata); {$I+}
  if (ioresult<>0) then prfmsg('NVNONEW','')
  else begin
    sysoplog('ş Entered New User Voting Section');
    repeat
      done:=FALSE;
      ij:='Q?';
      abort:=FALSE;
      if (lq) then prfmsg('NVCURNEW','');
      int2:=0;
      for i:=1 to numvoteqs do begin
        getvote(i);
        if (lq) and (not abort) and (vd.whonum<>0) then begin
          inc(int2);
          if (thisuser.nuv[i]=0) then varstr:='New' else varstr:='   ';
          varstr:=varstr+'~'+cstr(i)+'~'+vd.who;
          if vd.who<>'<< No User >>' then prfmsg('NVCURQL',varstr);
          ij:=ij+cstr(i);
        end;
      end;
      lq:=FALSE;
      if (int2=0) then begin
        prfmsg('NVNONEW2','');
        done:=TRUE;
      end else begin
        prfmsg('NVSELUP','');
        input(s,2);
        i:=value(s);
        if (s='A') then begin
          j:=0;
          i:=1;
          skip:=pynq(getmsg('NVSKIPAQ',''));
          while ((i<=numvoteqs) and (not hangup)) do begin
            getvote(i);
            if (((thisuser.nuv[i]=0) or (not skip)) and (vd.whonum<>0)) then vote1(TRUE,i);
            inc(i);
          end;
          prfmsg('NVTHANKS','');
        end;
        if ((s='Q') or (s='')) then done:=TRUE;
        if ((s='L') or (s='?')) then lq:=TRUE;
        if (i>=1) and (i<=numvoteqs) then vote1(FALSE,i);
      end;
    until (done) or (hangup);
    if not didwedoshit then {$I-}  close(vdata);  {$I+}
    if (waschanged) then prfmsg('NVWASCH','');
  end;
end;

{ Add a ballot. }
procedure addvote(Descript:astr; fname:astr);
var vdata:file of nvote;  { File of nvote records }
    cv,ii:integer;  { Loop index }
    vd:nvote;  { Vote data }
    x:boolean;
    u1:userrec;  { Caller account }
    uf:file of userrec;  { File of caller accounts }
begin
  assign(vdata,systat.systempath+'nuv.dat');
  {$I-} reset(vdata); {$I+}
  if ioresult<>0 then begin
    initnuvotes(false);
{    rewrite(vdata);
    vd.who:='<< No User >>'; vd.numa:=0; vd.whonum:=0;
    vd.numyes:=0;vd.numno:=0;vd.descript:=descript;vd.fname:=fname;
    for cv:=0 to numvoteqs-1 do write(vdata,vd);}
  end;
  ii:=0;
  x:=false;
  reset(vdata);
  repeat
    read(vdata,vd);
    if (ii<=20) then begin
      inc(ii);
      if (vd.who='<< No User >>') then begin
        x:=true;
        vd.who:=thisuser.name;
        vd.whonum:=usernum;
        vd.numyes:=0;
        vd.numno:=0;
        vd.numa:=0;
        vd.descript:=descript;
        vd.fname:=fname;
        seek(vdata,ii-1);
        write(vdata,vd);
      end
    end else x:=true;
  until x;
  close(vdata);
  assign(uf,systat.systempath+'USER.LST');
  reset(uf);
  for cv:=1 to filesize(uf)-1 do begin
    seek(uf,cv); read(uf,u1);
    u1.nuv[ii]:=0;
    seek(uf,cv); write(uf,u1);
  end;
  close(uf);
  thisuser.nuv[ii]:=0;
end;

{ Review submitted ballots. }
procedure viewvotes;

begin
(*
  assign(vdata,systat.systempath+'nuv.dat');
  {$I-} reset(vdata); {$I+}
  if ioresult<>0 then begin
    rewrite(vdata);
    vd.who:='<< No User >>'; vd.whonum:=0; vd.numa:=0;
    vd.numno:=0; vd.numyes:=0; vd.descript:=''; vd.fname:='';
    for cv:=0 to numvoteqs-1 do write(vdata,vd);
  end;
  reset(vdata);
  while not eof(vdata) do begin
    read(vdata,vd);

  end;
  pausescr;
  close(vdata);
*)
end;

{ No action required for this format. }
procedure editvotes;

begin
end;

end.
