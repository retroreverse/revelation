{ÖÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ·
 º ú                        Revelation BBS Systems                          ú º
 º                          ÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍ                            º
 º                                                                            º
 º FileName   : EMULATE.PAS                                                   º
 º Description: The OS/E System Is Based Mainly On The WriteOSE Procedure     º
 º Version    : v0.1000                                                       º
 º                                                                            º
 º ú                                                                        ú º
 ÓÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ½}
{$A+,B+,E+,F+,I+,L+,N-,O+,R-,S+,V-}
Unit Emulate;

Interface

Uses Dos,Crt,Overlay,Common;

Procedure WriteOSE(Command:integer);

implementation

{ Write emulated terminal output. }
Procedure WriteOSE(Command:integer); (* WE MIGHT WANT TO CONVERT THIS TO CASE *)
Var                                  (* INSTEAD OF IF THEN ELSE ELSE ELSE...  *)
  e:byte;
  TempPassword:string[20];  { Saved systat.system1pw }

Begin
  e:=menur.emulation;

  If Command=5 then begin      {Carriage Returns}
    If (menur.emulation>=20) and (menur.emulation<=29) then
      prfmsg('OSECRA','')
    Else If (not (not (onekey in thisuser.ac) or (menur.inputstyle=1))) and (menur.emulation=0)
      then prfmsg('OSECRB','');
  End

  Else If Command=15 then begin      {Matrix - E-Mail Check}
    varstr:=cstr(thisuser.incomingmail);
    case e of
      1:prfmsg('OSEMAILA',varstr);
      2:prfmsg('OSEMAILB',varstr);
      5:prfmsg('OSEMAILC',varstr);
      20..29:prfmsg('OSEMAILD',varstr);
      else prfmsg('OSEMAILO',varstr);
    end;
  End

  Else If Command=16 then begin      {Matrix - Login Password}
    case e of
      2:begin
          prfmsg('OSELOGAA',''); delay(1500); prfmsg('OSELOGAB','');
        end;
      5:begin
          prfmsg('OSELOGBA',''); delay(1750); prfmsg('OSELOGBB','');
        end;
      else prfmsg('OSELOGO','');
    end;
  End

  Else If Command=17 then begin         {Matrix - Dupe Account detected}
    case e of
      2:begin
          prfmsg('OSEDUPAA',''); delay(750); prfmsg('OSEDUPAB','');
        end;
      5:begin
          prfmsg('OSEDUPBA',''); delay(750); prfmsg('OSEDUPBB','');
        end;
      else prfmsg('OSEDUPO','');
    end;
  End

  Else If Command=18 then begin          {Matrix - Valid Account}
    validlogin:=TRUE;
    case currentsystem of
      1:temppassword:=systat.system1pw;
      2:temppassword:=systat.system2pw;
      3:temppassword:=systat.system3pw;
      else temppassword:='';
    end;
    varstr:=temppassword;
    case e of
      2:begin
          prfmsg('OSEVALAA','');
          if temppassword<>'' then prfmsg('OSEVALAB',varstr);
        end;
      5:begin
          prfmsg('OSEVALBA','');
          if temppassword<>'' then prfmsg('OSEVALBB',varstr);
        end;
      else begin
        prfmsg('OSEVALOA','');
        if temppassword<>'' then prfmsg('OSEVALOB',varstr);
        prfmsg('OSEVALOC','');
        validlogin:=pynq(getmsg('OSELOGNW',''));
      end;
    end;
  End

  Else If Command=19 then begin          {Matrix - UnValid Account}
    case e of
      2:prfmsg('OSEUNVA','');
      5:begin prfmsg('OSEUNVBA',''); delay(500); prfmsg('OSEUNVBB',''); end;
      else prfmsg('OSEUNVO','');
    end;
  End

  Else If Command=20 then begin          {Matrix - InValid Account}
    case e of
      2:prfmsg('OSEINVA','');
      5:prfmsg('OSEINVB','');
      else prfmsg('OSEINVO','');
    end;
  End

  Else If Command=30 then begin       {Matrix - NewUser Application}
    case e of
      2:prfmsg('OSENUPA','');
      5:prfmsg('OSENUPB','');
      else prfmsg('OSENUPO','');
    end;
  End

  Else If Command=35 then begin
    case e of
      2:prfmsg('OSEACTA','');
      5:prfmsg('OSEACTB','');
      else prfmsg('OSEACTO','');
    end;
  End

  Else If Command=36 then begin       {Matrix - User Password Entry}
    case e of
      2:prfmsg('OSEAPWA','');
      5:prfmsg('OSEAPWB','');
      else prfmsg('OSEAPWO','');
    end;
  End

  Else If Command=37 then begin       {Matrix - User Phone Entry}
     case e of
       2:prfmsg('OSELFDA','');
       5:prfmsg('OSELFDB','');
       else prfmsg('OSELFDO','');
     end;
  End

   (* unauthorized due to crap in forum.. add it *)

  Else If Command=39 then begin       {Matrix - System [SysOp] Pw Entry}
    case e of
      2:prfmsg('OSESSPA','');
      5:prfmsg('OSESSPB','');
      else prfmsg('OSESSPO','');
    end;
  End

  Else If Command=40 then begin       {Matrix - Invalid Matrix Password}
    case e of
      2:prfmsg('OSEIMPA','');
      5:prfmsg('OSEIMPB','');
      else prfmsg('OSEIMPO','');
    end;
  End

  Else begin varstr:=cstr(command); prfmsg('OSEERROR',varstr); end;

End;

End.
