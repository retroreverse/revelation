{ÖÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ·
 º ú                        Revelation BBS Systems                          ú º
 º                          ÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍ                            º
 º                                                                            º
 º FileName   : ANEWS.PAS                                                     º
 º Description: AstuteNews - Forum Type SysOp News                            º
 º Version    : 0.1000                                                        º
 º                                                                            º
 º ú                                                                        ú º
 ÓÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ½}
{ NOTE CREATE A FUNCTION TO CLEAR ANEWS AND RESET USER POINTERS                }
{$O+}
unit anews;

interface
  procedure astutenews;
  procedure astuteedit;

implementation

uses
 dos,crt,common;

const
  endmark='úENDNEWSú';

Type
  newsrec = record
    fromwhom:string[36];
    date:string[8];
    subject:string[40];
  end;

Var
  DataFile,TextFile:String;

Procedure ReadNews;
Var
  Infix:File Of Newsrec;
  InTxt:Text;
  News :Newsrec;
  I, Current:Integer;
  ReadString:String[80];
  TempStr:String[100];

  Procedure FindNews(NewsNum:Integer);
  Var Ctr:Integer; Line:String;
  Begin
    ctr:=1;
    while ctr<>newsnum do begin
      line:='';
      while (line<>endmark) and (not eof(intxt)) do
        readln(intxt,line);
      inc(ctr);
    end;
  End;

  Procedure ShowNews;
  Var Page,Lines:Integer; Line:String;
  Begin
    Page:=1; Lines:=0; Line:='';
    While (Line<>ENDMARK) and (not eof(intxt)) Do Begin
      ReadLn(InTxt,Line); varstr:=line;
      if line<>ENDMARK then prfmsg('ANOUTLINE',varstr);
      inc(lines);
      if (lines=25) or ((lines=23) and (page=1)) then begin
        inc(page);
        lines:=1;
        pausescr;
      end;
    end;
    nl;
  End;

Begin
  {$I-}
  assign(infix,datafile);
  reset(infix);
  {$I+}
  if IOResult=0 then begin
    if (thisuser.newsread>filesize(infix)+1) or (thisuser.newsread < 1) then
      thisuser.newsread:=1;
    if thisuser.newsread>1 then seek(infix,thisuser.newsread-1);

    assign(Intxt,textfile);
    while not eof(infix) do begin
      read(infix,news);
      cls;
      varstr:=news.date+tilde+news.fromwhom+tilde+news.subject;
      prfmsg('ANHEADER',varstr);
      {$I-}
      reset(intxt);
      {$I+}
      if IOResult<>0 then
        prfmsg('ANNOTEXT','')
      else begin
        if thisuser.newsread>1 then findnews(thisuser.newsread);
        shownews;
        close(intxt);
        inc(thisuser.newsread);
        pausescr;
      end;
    end;
    close(infix);
  end;
end;

Procedure AddNews;
type
  smartptr=^smarts;
  smarts=record
    info:string;
    next:smartptr;
  end;

Var
  Infix:File Of Newsrec;
  InTxt:Text;
  News :Newsrec;
  Title:String;
  Abort,Next:Boolean;
  I,J,FPos:Integer;
  list,pt,p:smartptr;
  C:Char;

Begin
  Abort:=FALSE; I:=0;
  {$I-}
  assign(Infix,datafile);
  reset(Infix);
  {$I+}
  if IOResult<>0 then begin
    Assign(Infix,datafile);
    ReWrite(Infix);
  end;{ else seek(InFix,filesize(InFix)); }
  close(infix);
  fillchar(News,sizeof(News),#00);

  News.FromWhom:=Caps(ThisUser.Name);
  News.Date:=date;
  prfmsg('ANSUBPMT','');
  mpl(40); cl(8); inputwc(Title,40);
  News.Subject:=Title;

  prfmsg('ANGOAHEAD','');
  {$B-}
  repeat
    cl(2);
    inc(i);
    if i=1 then begin
      new(list);
      list^.next:=nil;
      inputwc(list^.info,79);
      pt:=list;
    end else begin
      new(p);
      p^.next:=nil;
      inputwc(p^.info,79);
      pt^.next:=p;
      pt:=p;
    end;
  until ((pt^.info='.') or (i=200) or (hangup));
  j:=i;
  nl;
  if (j<>0) then begin
    repeat
      abort:=FALSE;
      pt:=list;
      i:=1;
      prfmsg('ANTOPBAR','');
      while (i<>j) and (pt<>nil) do begin
        varstr:=pt^.info;
        prfmsg('ANCTEXT',varstr);
        pt:=pt^.next;
        inc(i);
      end;
      prfmsg('ANBOTBAR','');
      prfmsg('ANISITOK','');
      onekcr:=FALSE; onekda:=FALSE; onek(c,'NYR '^M);
      case c of
        'R':prfmsg('ANRELIST','');
        'N':prfmsg('ANNO','');
      else
            prfmsg('ANYES','');
      end;
    until (c<>'R') or (hangup);
    if (c<>'N') then begin
      reset(infix);
      seek(InFix,filesize(InFix));
      Write(InFix,News);
      FPos:=FilePos(InFix);
      Close(InFix);
      {$I-}
      assign(Intxt,textfile);
      reset(intxt);
      {$I+}
      if IOResult<>0 then rewrite(intxt) else begin
        assign(intxt,textfile);
        append(intxt);
      end;
      pt:=list;
      i:=1;
      while (i<>j) and (pt<>nil) do begin
        writeln(intxt,pt^.info);
        pt:=pt^.next;
        inc(i);
      end;
      writeln(InTxt,'úENDNEWSú');
      close(intxt);
      pt:=list;
      while pt<>nil do begin
        p:=pt;
        pt:=pt^.next;
        dispose(p);
      end;
      prfmsg('ANSAVED','');
      sysoplog('ş Added AstuteNews.');
    end else prfmsg('ANABORT','');
  end else prfmsg('ANABORT','');
  {$B+}
end;

procedure astutenews;
begin
  datafile:=systat.systempath+'anews.dat';
  textfile:=systat.systempath+'anews.txt';
  nl;
  readnews;
end;

procedure astuteedit;
begin
  datafile:=systat.systempath+'anews.dat';
  textfile:=systat.systempath+'anews.txt';
  if mso then addnews;
end;

end.
