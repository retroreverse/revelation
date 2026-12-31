{ÖÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ·
 º ú                        Revelation BBS Systems                          ú º
 º                          ÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍ                            º
 º                                                                            º
 º FileName   : REGCODE.PAS                                                   º
 º Description: Returns Registration Code                                     º
 º Version    : v0.1000                                                       º
 º                                                                            º
 º ú                                                                        ú º
 ÓÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ½}

{ Locate registration information. }
Function FindRegCode(BoardName : String;
                     SysOpName : String;
                     Nodes     : Integer) : String;

Var Work   : String;  { Result of AllCaps }
    Code   : String;  { Result code }
    b      : Byte;
    i      : Integer;

Begin
 Code := '';
 Work := AllCaps(BoardName +' '+ SysOpName);  {* Case Insensitive *}

 For b := 1 To Length(Work) Do
 Begin
  Code := Code + cstr( Ord(Work[b]) * (Nodes+1) * 7); (* Added times 7 *)
  Code := Code + cstr( Ord(Work[b]) );
 End;

 Work := '';

 i := Length(Code) Div 10;  {* 10 = Length of Software RegCode Field *}
 b := i;

 While b <= Length(Code) Do Begin
  Work := Work + Code[b];
  Inc(b, i);
 End;

 While Length(Work) < 10 Do Work := Work + cstr( Value(Work) * (Nodes+1) );
 If Length(Work) > 10 Then Work[0]:=Chr(10);

 FindRegCode := Work;
End;
