{ÖÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ·
 º ú                        Revelation BBS Systems                          ú º
 º                          ÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍ                            º
 º                                                                            º
 º FileName   : TOPTEN.PAS                                                    º
 º Description: Top Ten Listings                                              º
 º Version    : v0.1000                                                       º
 º                                                                            º
 º ú                                                                        ú º
 ÓÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ½}
{$R-,S-,I-,F+,G+,V-,B-,N-,L+,O+ }

unit topten;

interface


Procedure TopTenn(eatshit:byte);
Procedure TopTen1(Which,HowMany:Byte);

implementation

uses crt,dos,common,tmpcom,myio;


{ Compute the ranking ratio. }
function ratio(x1,x2:longint):integer;
var x3:integer;
    y3:real;
Begin
	if x1<1 then x1:=1;
	if x2<1 then x2:=1;
  y3:=(int(x1)/int(x2))*100;
	x3:=trunc(y3);
	ratio:=x3;
end;

{ Display caller rankings. }
procedure TopTenn(eatshit:byte);
type HighestPCR=record
       Name:astr;  { Display name }
       PCR:longint;  { Ranking ratio }
     end;
     Tp=Array[1..10] of HighestPCR;
Var done,thiscom,foundfile:boolean;  { Loop exit flag, Thiscom flag, Match located }
    TMPrec:userrec;  { Caller account }
    Uploaders,LameUploaders,Downloaders,LameDownloaders,Posters,GoodUls,
    BadUls,GoodDls,BadDls,LamePosters,GoodPosts,BadPosts,GoodCalls,
    BadCalls:Tp;  { Excluded calls }
    X1:Integer;
    menufile:string;  { Menu filename }
    input:astr;  { Input buffer }
    dummy:char;
    uf:file of userrec;  { File of caller accounts }

  { Initialize ranking data. }
  Procedure InitIt(where:byte);
  Var Cnt:integer;  { Number of entries }

    { Sort entries by rank. }
    Procedure SortIt(Var ArofIt:Tp; Tempo:LongInt; UpOrDown:Boolean);
    Var Cnt,I:integer;  { Number of entries }
        quick:integer;  { Short ranking display }
    Begin
      If where=0 then quick:=10 Else Quick:=5;
      Done:=False;
      For Cnt:=1 to quick Do Begin
        If UpOrDown then Begin
          If not Done and (Tempo>ArofIt[Cnt].Pcr) then Begin
            If Cnt<quick then
              For I:=quick-1 downto Cnt do ArofIt[I+1]:=ArofIt[I];
            ArofIt[Cnt].Name:=TmpRec.name;
            ArofIt[Cnt].PCR:=Tempo;
            Done:=True;
          End;
        End Else If Not Done and (Tempo<ArofIt[Cnt].PCR) then Begin
          If Cnt>1 then
            For I:=quick-1 downto cnt do ArofIt[I+1]:=ArofIt[I];
          ArofIt[Cnt].Name:=TmpRec.NAME;
          ArofIt[Cnt].PCR:=Tempo;
          Done:=True;
        End;
      End;
    End;

    begin  {INITIT}
      {$I-} reset(uf); {$I+}
      if ioresult=0 then begin
        if (pos('Y',allcaps(getmsg('TTCLEAR','')))>0) then Cls;
        If eatshit=0 then prfmsg('TTCALCST','');
        If eatshit=1 then prfmsg('TTHLPOST','');
        If eatshit=2 then prfmsg('TTHLFILE','');
        for cnt:=1 to 10 do begin
          Posters[cnt].pcr:=0;
          posters[cnt].name:='';
          lamePosters[cnt].pcr:=maxint;
          lameposters[cnt].name:='';
          GoodPosts[Cnt].Name:='';
          GoodPosts[Cnt].PCR:=0;
          BadPosts[Cnt].Name:='';
          BadPosts[Cnt].Pcr:=MaxInt;
          GoodCalls[Cnt].Name:='';
          GoodCalls[Cnt].Pcr:=0;
          BadCalls[Cnt].Name:='';
          BadCalls[Cnt].Pcr:=MaxInt;
          Downloaders[cnt].pcr:=0;
          downloaders[cnt].name:='';
          lamedownloaders[cnt].pcr:=maxint;
          lamedownloaders[cnt].name:='';
          uploaders[cnt].pcr:=0;
          uploaders[cnt].name:='';
          lameuploaders[cnt].pcr:=maxint;
          lameuploaders[cnt].name:='';
          GoodUls[Cnt].Name:='';
          GoodUls[Cnt].PCR:=0;
          BadUls[Cnt].Name:='';
          BadUls[Cnt].PCR:=MaxInt;
          GoodDls[Cnt].Name:='';
          GoodDls[Cnt].PCR:=0;
          BadDls[Cnt].Name:='';
          BadDls[Cnt].PCR:=MaxInt;
        end;
        cnt:=2;
        while not eof(uf) do begin
          if cnt > 1 then seek(uf,cnt-1);
          read(uf,TmpRec);
          If where=0 then Begin
            if tmprec.loggedon>1 then begin
              Sortit(Posters,ratio(tmprec.msgpost,tmprec.loggedon),True);
              SortIt(LamePosters,ratio(tmprec.msgpost,tmprec.loggedon),False);
              SortIt(Uploaders,tmprec.uk,True);
              SortIt(LameUploaders,tmprec.uk,False);
              SortIt(Downloaders,tmprec.dk,True);
              SortIt(LameDownloaders,tmprec.dk,False);
              SortIt(GoodUls,tmprec.uploads,True);
              SortIt(BadUls,tmprec.uploads,False);
              SortIt(GoodDls,tmprec.downloads,True);
              SortIt(BadDls,tmprec.downloads,False);
              SortIt(GoodPosts,TmpRec.msgpost,True);
              SortIt(BadPosts,TmpRec.msgpost,False);
            End;
            SortIt(GoodCalls,TmpRec.loggedon,True);
            SortIt(BadCalls,TmpRec.loggedon,False);
          End Else If Where=1 then Begin
            if tmprec.loggedon>1 then Begin
              SortIt(GoodPosts,TmpRec.msgpost,True);
              SortIt(BadPosts,TmpRec.msgpost,False);
            End;
          End Else If Where=2 then Begin
            if tmprec.loggedon>1 then Begin
              SortIt(Uploaders,tmprec.uk,True);
              SortIt(Downloaders,tmprec.dk,True);
            End;
          End;
          inc(cnt);
        End;
      End;
    End;

     { Display the ranked results. }
     Procedure ShowSomething(TempOr:Tp; ToSay:astr; SayK:Byte);
     Var Cnt,Ctr:integer;  { Number of entries, Entry counter }
         Out:astr;
     Begin
       If (pos('Y',allcaps(getmsg('TTCLEAR2','')))>0) then cls;
       prfmsg('TTTOSAY',tosay);
       For Cnt:=1 to 10 Do Begin
         varstr:=cstr(cnt)+'~'+TempOr[Cnt].Name+'~'+cstr(tempor[cnt].pcr);
         if sayk=1 then varstr:=varstr+'%';
         if sayk=2 then varstr:=varstr+'K';
         prfmsg('TTSHOWME',varstr);
       end;
       prfmsg('TTPAK','');
       dummy:=gimmekey(thiscom);
     End;

     { Display the top five entries. }
     Procedure REVWAY(TempOr:Tp; Tosay:astr; SayK:Byte; Whatit:astr); (* The Only Way *)
     Var number,ctr:byte;     (* This Procedure Is The Quick Top-Fives *)
         out:astr;            (* We Have Shitty Proc Names/Var Names. Sorry *)
     Begin
       prfmsg('TTTOSAY2',tosay);
       For Number:=1 To 5 Do Begin
         varstr:=cstr(number)+'~'+tempor[number].name+'~'+cstr(tempor[number].pcr);
         if sayk=1 then varstr:=varstr+'%';
         if sayk=2 then varstr:=varstr+'K';
         varstr:=varstr+'~'+whatit;
         prfmsg('TTSHOWM2',varstr);
       End;
     End;

Begin
  assign(uf,systat.systempath+'USER.LST');
  reset(uf);
  If eatshit=0 then Begin
    InitIt(0);
    Repeat
      if (pos('Y',allcaps(getmsg('TTMNUCLR','')))>0) then cls;
      foundfile:=False;

      MenuFile:='TOP10MNU';
      MenuFile:=GetTextFileName(MenuFile);
      If MenuFile='' then FoundFile:=FALSE Else FoundFile:=TRUE;

      If FoundFile Then PrintF(MenuFile) Else prfmsg('TTMENU','');
      prfmsg('TTPROMPT','');
      inputl(input,4);
      If Input='' then Input:='0';
      X1:=Value(Input);
      Case X1 of
        1:ShowSomething(GoodUls,getmsg('TTBANN1',''),0);
        2:ShowSomething(BadUls,getmsg('TTBANN2',''),0);
        3:ShowSomething(GoodDls,getmsg('TTBANN3',''),0);
        4:ShowSomething(BadDls,getmsg('TTBANN4',''),0);
        5:ShowSomething(Posters,getmsg('TTBANN5',''),1);
        6:ShowSomething(LamePosters,getmsg('TTBANN6',''),1);
        7:ShowSomething(Uploaders,getmsg('TTBANN7',''),2);
        8:ShowSomething(LameUploaders,getmsg('TTBANN8',''),2);
        9:ShowSomething(Downloaders,getmsg('TTBANN9',''),2);
        10:ShowSomething(LameDownloaders,getmsg('TTBANN10',''),2);
        11:ShowSomething(GoodPosts,getmsg('TTBANN11',''),0);
        12:ShowSomething(BadPosts,getmsg('TTBANN12',''),0);
        13:ShowSomething(GoodCalls,getmsg('TTBANN13',''),0);
        14:ShowSomething(BadCalls,getmsg('TTBANN14',''),0);
        15:Begin
             ShowSomething(GoodUls,getmsg('TTBANN1',''),0);
             ShowSomething(BadUls,getmsg('TTBANN2',''),0);
             ShowSomething(GoodDls,getmsg('TTBANN3',''),0);
             ShowSomething(BadDls,getmsg('TTBANN4',''),0);
             ShowSomething(Posters,getmsg('TTBANN5',''),1);
             ShowSomething(LamePosters,getmsg('TTBANN6',''),1);
             ShowSomething(Uploaders,getmsg('TTBANN7',''),2);
             ShowSomething(LameUploaders,getmsg('TTBANN8',''),2);
             ShowSomething(Downloaders,getmsg('TTBANN9',''),2);
             ShowSomething(LameDownloaders,getmsg('TTBANN10',''),2);
             ShowSomething(GoodPosts,getmsg('TTBANN11',''),0);
             ShowSomething(BadPosts,getmsg('TTBANN12',''),0);
             ShowSomething(GoodCalls,getmsg('TTBANN13',''),0);
             ShowSomething(BadCalls,getmsg('TTBANN14',''),0);
          End;
      End;
    Until HANGUP or (X1=0);
  End else If eatshit=1 then begin
    Initit(1);
    revway(GoodPosts,getmsg('TTRBAN1',''),0,getmsg('TTRTYP1',''));
    revway(BadPosts,getmsg('TTRBAN2',''),0,getmsg('TTRTYP2',''));
    prfmsg('TTPAK','');
    dummy:=gimmekey(thiscom);
  End else If eatshit=2 then Begin
    Initit(2);
    revway(Uploaders,getmsg('TTRBAN3',''),2,getmsg('TTRTYP3',''));
    revway(Downloaders,getmsg('TTRBAN4',''),2,getmsg('TTRTYP4',''));
    prfmsg('TTPAK','');
    dummy:=gimmekey(thiscom);
  end;
  close(uf);
end;

{ Generate the caller leaderboard. }
procedure TopTen1(Which,HowMany:Byte);
type HighestPCR=record
       Name:astr;  { Display name }
       PCR:longint;  { Ranking ratio }
     end;
     Tp=Array[1..10] of HighestPCR;

Var done,thiscom:boolean;  { Loop exit flag, Thiscom flag }
    TMPrec:userrec;  { Caller account }
    Uploaders,LameUploaders,Downloaders,LameDownloaders,Posters,GoodUls,
    BadUls,GoodDls,BadDls,LamePosters,GoodPosts,BadPosts,GoodCalls,
    BadCalls:Tp;  { Excluded calls }
    dummy:char;
    uf:file of userrec;  { File of caller accounts }

  { Initialize ranking data. }
  Procedure InitIt;
  Var Cnt:integer;  { Number of entries }

    { Sort entries by rank. }
    Procedure SortIt(Var ArofIt:Tp; Tempo:LongInt; UpOrDown:Boolean);
    Var Cnt,I:integer;  { Number of entries }

    Begin
      Done:=FALSE;
      For Cnt:=1 to HowMany Do Begin
        If UpOrDown then Begin
          If NOT Done And (Tempo>ArofIt[Cnt].Pcr) Then Begin
            If (Cnt<HowMany) then For I:=HowMany-1 DownTo Cnt Do ArofIt[I+1]:=ArofIt[I];
            ArofIt[Cnt].Name:=TmpRec.name;
            ArofIt[Cnt].PCR:=Tempo;
            Done:=True;
          End;
        End Else If Not Done and (Tempo<ArofIt[Cnt].PCR) then Begin
          If (Cnt>1) Then For I:=HowMany-1 downto cnt do ArofIt[I+1]:=ArofIt[I];
          ArofIt[Cnt].Name:=TmpRec.NAME;
          ArofIt[Cnt].PCR:=Tempo;
          Done:=TRUE;
        End;
      End;
    End;

  Begin  {INITIT}
    {$I-} reset(uf); {$I+}
    if ioresult=0 then begin
     {Cls;}
      for cnt:=1 to 10 do begin
        Posters[cnt].pcr:=0;
        posters[cnt].name:='';
        lamePosters[cnt].pcr:=maxint;
        lameposters[cnt].name:='';
        GoodPosts[Cnt].Name:='';
        GoodPosts[Cnt].PCR:=0;
        BadPosts[Cnt].Name:='';
        BadPosts[Cnt].Pcr:=MaxInt;
        GoodCalls[Cnt].Name:='';
        GoodCalls[Cnt].Pcr:=0;
        BadCalls[Cnt].Name:='';
        BadCalls[Cnt].Pcr:=MaxInt;
        Downloaders[cnt].pcr:=0;
        downloaders[cnt].name:='';
        lamedownloaders[cnt].pcr:=maxint;
        lamedownloaders[cnt].name:='';
        uploaders[cnt].pcr:=0;
        uploaders[cnt].name:='';
        lameuploaders[cnt].pcr:=maxint;
        lameuploaders[cnt].name:='';
        GoodUls[Cnt].Name:='';
        GoodUls[Cnt].PCR:=0;
        BadUls[Cnt].Name:='';
        BadUls[Cnt].PCR:=MaxInt;
        GoodDls[Cnt].Name:='';
        GoodDls[Cnt].PCR:=0;
        BadDls[Cnt].Name:='';
        BadDls[Cnt].PCR:=MaxInt;
      end;
      cnt:=2;
      while not eof(uf) do begin
        if cnt > 1 then seek(uf,cnt-1);
        read(uf,TmpRec);
        if tmprec.loggedon>1 then begin
          Sortit(Posters,ratio(tmprec.msgpost,tmprec.loggedon),True);
          SortIt(LamePosters,ratio(tmprec.msgpost,tmprec.loggedon),False);
          SortIt(Uploaders,tmprec.uk,True);
          SortIt(LameUploaders,tmprec.uk,False);
          SortIt(Downloaders,tmprec.dk,True);
          SortIt(LameDownloaders,tmprec.dk,False);
          SortIt(GoodUls,tmprec.uploads,True);
          SortIt(BadUls,tmprec.uploads,False);
          SortIt(GoodDls,tmprec.downloads,True);
          SortIt(BadDls,tmprec.downloads,False);
          SortIt(GoodPosts,TmpRec.msgpost,True);
          SortIt(BadPosts,TmpRec.msgpost,False);
        End;
        SortIt(GoodCalls,TmpRec.loggedon,True);
        SortIt(BadCalls,TmpRec.loggedon,False);
        inc(cnt);
      End;
    End;
  End;

   { Display the ranked results. }
   Procedure ShowSomething(TempOr:Tp; ToSay:astr; SayK:Byte);
   Var Cnt,Ctr:integer;  { Number of entries, Entry counter }
       Out:astr;

   Begin
     {cls;} nl;
     sprint(ToSay); nl;
     For Cnt:=1 to HowMany Do Begin
       varstr:=cstr(cnt)+'~'+tempor[cnt].name+'~'+cstr(tempor[cnt].pcr);
       if sayk=1 then varstr:=varstr+'%';
       if sayk=2 then varstr:=varstr+'K';
       prfmsg('TTSHOWM3',varstr);
     end;
     prfmsg('TTPAK','');
     dummy:=gimmekey(thiscom);
   End;

Begin
  assign(uf,systat.systempath+'USER.LST');
  reset(uf);
  If ((HowMany > 10) or (HowMany < 1)) Then HowMany:=10;
  InitIt;
  if (pos('Y',allcaps(getmsg('TTCLEAR3','')))>0) then cls;
  Case Which of
    1:ShowSomething(GoodUls,getmsg('TTVBAN1',cstr(howmany)),0);
    2:ShowSomething(BadUls,getmsg('TTVBAN2',cstr(howmany)),0);
    3:ShowSomething(GoodDls,getmsg('TTVBAN3',cstr(howmany)),0);
    4:ShowSomething(BadDls,getmsg('TTVBAN4',cstr(howmany)),0);
    5:ShowSomething(Posters,getmsg('TTVBAN5',cstr(howmany)),1);
    6:ShowSomething(LamePosters,getmsg('TTVBAN6',cstr(howmany)),1);
    7:ShowSomething(Uploaders,getmsg('TTVBAN7',cstr(howmany)),2);
    8:ShowSomething(LameUploaders,getmsg('TTVBAN8',cstr(howmany)),2);
    9:ShowSomething(Downloaders,getmsg('TTVBAN9',cstr(howmany)),2);
    10:ShowSomething(LameDownloaders,getmsg('TTVBAN10',cstr(howmany)),2);
    11:ShowSomething(GoodPosts,getmsg('TTVBAN11',cstr(howmany)),0);
    12:ShowSomething(BadPosts,getmsg('TTVBAN12',cstr(howmany)),0);
    13:ShowSomething(GoodCalls,getmsg('TTVBAN13',cstr(howmany)),0);
    14:ShowSomething(BadCalls,getmsg('TTVBAN14',cstr(howmany)),0);
    15:Begin
         ShowSomething(GoodUls,getmsg('TTVBAN1',cstr(howmany)),0);
         ShowSomething(BadUls,getmsg('TTVBAN2',cstr(howmany)),0);
         ShowSomething(GoodDls,getmsg('TTVBAN3',cstr(howmany)),0);
         ShowSomething(BadDls,getmsg('TTVBAN4',cstr(howmany)),0);
         ShowSomething(Posters,getmsg('TTVBAN5',cstr(howmany)),1);
         ShowSomething(LamePosters,getmsg('TTVBAN6',cstr(howmany)),1);
         ShowSomething(Uploaders,getmsg('TTVBAN7',cstr(howmany)),2);
         ShowSomething(LameUploaders,getmsg('TTVBAN8',cstr(howmany)),2);
         ShowSomething(Downloaders,getmsg('TTVBAN9',cstr(howmany)),2);
         ShowSomething(LameDownloaders,getmsg('TTVBAN10',cstr(howmany)),2);
         ShowSomething(GoodPosts,getmsg('TTVBAN11',cstr(howmany)),0);
         ShowSomething(BadPosts,getmsg('TTVBAN12',cstr(howmany)),0);
         ShowSomething(GoodCalls,getmsg('TTVBAN13',cstr(howmany)),0);
         ShowSomething(BadCalls,getmsg('TTVBAN14',cstr(howmany)),0);
      End;
  End;
  close(uf);
End;

end.
