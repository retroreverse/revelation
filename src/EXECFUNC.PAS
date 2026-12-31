{ÖÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ·
 º ú                        Revelation BBS Systems                          ú º
 º                          ÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍ                            º
 º                                                                            º
 º FileName   : EXECFUNC.PAS                                                  º
 º Description: Needs SPAWN.ASM - Memory Swapping Exec Function               º
 º Version    : n/a [Revelation v0.85]                                        º
 º                                                                            º
 º ú                                                                        ú º
 ÓÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ½}
Unit ExecFunc;
{
   EXEC function with memory swap.
   Needs Assembler file 'spawn.asm'.

Public domain software by

        Thomas Wagner
        Ferrari electronic GmbH
        Beusselstrasse 27
        D-1000 Berlin 21
        West Germany

        BIXname: twagner
}

Interface

Uses
  Dos;

const

{ Return codes (only upper byte significant) }

   RC_PREPERR   = $0100;
   RC_NOFILE    = $0200;
   RC_EXECERR   = $0300;
   RC_ENVERR    = $0400;
   RC_SWAPERR   = $0500;

{ Swap method and option flags }

   USE_EMS      = $01;
   USE_XMS      = $02;
   USE_FILE     = $04;
   EMS_FIRST    = $00;
   XMS_FIRST    = $10;
   HIDE_FILE    = $40;

   USE_ALL      = USE_EMS or USE_XMS or USE_FILE;


type
    filename = pathstr;
    string128 = string [128];


function do_exec (xfn: filename; pars: string128; spawn: integer;
                  needed: word; newenv: boolean): integer;

   {
      The EXEC function.

      Parameters:

         xfn      is a string containing the name of the file
                  to be executed. If the string is empty,
                  the COMSPEC environment variable is used to
                  load a copy of COMMAND.COM or its equivalent.
                  If the filename does not include a path, the
                  current PATH is searched after the default.
                  If the filename does not include an extension,
                  the path is scanned for a COM or EXE file in
                  that order.

         pars     The program parameters.

         spawn    If 0, the function will terminate after the 
                  EXECed program returns, the function will not return.

                  NOTE: If the program file is not found, the function 
                        will always return with the appropriate error 
                        code, even if 'spawn' is 0.

                  If non-0, the function will return after executing the
                  program. If necessary (see the "needed" parameter),
                  memory will be swapped out before executing the program.
                  For swapping, spawn must contain a combination of the 
                  following flags:

                     USE_EMS  ($01)  - allow EMS swap
                     USE_XMS  ($02)  - allow XMS swap
                     USE_FILE ($04)  - allow File swap

                  The order of trying the different swap methods can be
                  controlled with one of the flags

                     EMS_FIRST ($00) - EMS, XMS, File (default)
                     XMS_FIRST ($10) - XMS, EMS, File

                  If swapping is to File, the attribute of the swap file
                  can be set to "hidden", so users are not irritated by
                  strange files appearing out of nowhere with the flag

                     HIDE_FILE ($40) - create swap file as hidden


         needed   The memory needed for the program in paragraphs (16 Bytes).
                  If not enough memory is free, the program will 
                  be swapped out.
                  Use 0 to never swap, $ffff to always swap. 
                  If 'spawn' is 0, this parameter is irrelevant.

         newenv   If this parameter is FALSE, the environment
                  of the spawned program is a copy of the parent's
                  environment. If it is TRUE, a new environment
                  is created which includes the modifications from
                  previous 'putenv' calls.

      Return value:

         $0000..00FF: The EXECed Program's return code
         $0101:       Error preparing for swap: no space for swapping
         $0102:       Error preparing for swap: program too low in memory
         $0200:       Program file not found
         $03xx:       DOS-error-code xx calling EXEC
         $0400:       Error allocating environment buffer
         $0500:       Swapping requested, but prep_swap has not 
                       been called or returned an error.
         $0501:       MCBs don't match expected setup
         $0502:       Error while swapping out
   }


procedure putenv (envvar: string);
{  Adds a string to the environment. Note that the change to the 
   environment is valid for an exec'ed process only, and only if you
   set the 'newenv' parameter in do_exec to TRUE. }


function envcount: integer;
function envstr (index: integer): string;
function getenv (envvar: string): string;

{ Replacement functions for the environment handling functions in the
  DOS unit. All three functions work exactly like their DOS-unit 
  counterparts, except that they recognize the changes to the child
  environment produced by 'putenv'. }



{===========================================================================}

Implementation

const
   swap_filename = '$$AAAAAA.AAA';

   { internal flags for prep_swap }

   CREAT_TEMP      = $0080;
   DONT_SWAP_ENV   = $4000;

type
   stringptr = ^string;
   stringarray = array [0..10000] of stringptr;
   stringarrptr = ^stringarray;
   bytearray = array [0..30000] of byte;
   bytearrayptr = ^bytearray;

var
   envptr: stringarrptr;   { Pointer to the changed environment }
   envcnt: integer;        { Count of environment strings }


{$L spawnp}
function do_spawn (swapping: integer;
                   var xeqfn; var cmdtail; envlen: word;
                   var env): integer; external;

function prep_swap (method: integer; var swapfn): integer; external;

{ Environment routines }

{ Count environment entries. }
function envcount: integer;

   { Returns count of strings in environment. }

   var
      cnt: integer;  { Number of entries }
   begin
   if envptr = nil { If not yet changed }
      then envcount := dos.envcount
      else envcount := envcnt;
   end;


{ Read an environment entry. }
function envstr (index: integer): string;

   { Returns environment string 'index' }

   begin
   if envptr = nil { If not yet changed }
      then envstr := dos.envstr (index)
      else if (index <= 0) or (index >= envcnt)
      then envstr := ''
      else if envptr^ [index - 1] = nil
      then envstr := ''
      else envstr := envptr^ [index - 1]^;
   end;


{ Compare environment variable names. }
function name_eq (var n1, n2: string): boolean;

   { Compares search string 'n1' with environment string 'n2'.
     Case is insignificant. }

   var
      i: integer;
      eq: boolean;  { Comparison matched }
   begin
   i := 1;
   eq := false;
   while (i <= length (n1)) and (i <= length (n2)) and
         (upcase (n1 [i]) = upcase (n2 [i])) do
      i := i + 1;
   name_eq := (i > length (n1)) and (i <= length (n2)) and (n2 [i] = '=');
   end;


{ Search the DOS environment. }
function searchenv (var str: string): integer;

   { Search for environment string, returns index in 'envptr' array.
     Assumes 'envptr' is not NIL. }

   var
      idx: integer;  { Current entry number }
      found: boolean;  { Match located }
   begin
   idx := 0;
   found := false;

   while (idx < envcnt) and not found do
      begin
      if envptr^ [idx] <> nil
         then found := name_eq (str, envptr^ [idx]^);
      idx := idx + 1;
      end;
   if not found
      then searchenv := -1
      else searchenv := idx - 1;
   end;


{ Retrieve an environment value. }
function getenv (envvar: string): string;

   { Returns value of environment string specified by name. }

   var
      strp: stringptr;  { Strp text }
      eq: integer;  { Comparison matched }
   begin
   if envptr = nil { If not yet changed }
      then getenv := dos.getenv (envvar)
      else begin
      eq := searchenv (envvar);
      if eq < 0
         then getenv := ''
         else begin
         strp := envptr^ [eq];
         eq := pos ('=', strp^);
         getenv := copy (strp^, eq + 1, length (strp^) - eq);
         end;
      end;
   end;


{ Locate the environment block. }
procedure init_envptr;

   { Initialise 'envptr' array. Called when 'putenv' is used for the 
     first time. Copies all environment strings into heap storage,
     and builds an array of pointers to this strings. }

   var
      i: integer;
      str: string [255];
   begin
   envcnt := dos.envcount;
   getmem (envptr, envcnt * sizeof (stringptr));
   if envptr = nil
      then exit;
   for i := 0 to envcnt - 1 do
      begin
      str := dos.envstr (i + 1);
      getmem (envptr^ [i], length (str) + 1);
      if envptr^ [i] <> nil
         then envptr^ [i]^ := str;
      end;
   end;


{ Set an environment entry. }
procedure putenv (envvar: string);

   { Adds the string 'envvar' to the environment, or changes the
     environment string if the name is already present. }

   var
      idx, eq: integer;  { Current entry number, Comparison matched }
      help: stringarrptr;  { Dynamic storage }
   begin
   if envptr = nil
      then init_envptr;
   if envptr = nil
      then exit;

   eq := pos ('=', envvar);
   if eq = 0
      then exit;
   for idx := 1 to eq do
      envvar [idx] := upcase (envvar [idx]);

   idx := searchenv (envvar);
   if idx >= 0
      then begin
      freemem (envptr^ [idx], length (envptr^ [idx]^) + 1);

      if eq >= length (envvar)
         then envptr^ [idx] := nil
         else begin
         getmem (envptr^ [idx], length (envvar) + 1);
         if envptr^ [idx] <> nil
            then envptr^ [idx]^ := envvar;
         end;
      end
      else if eq < length (envvar)
      then begin
      getmem (help, (envcnt + 1) * sizeof (stringptr));
      if help = nil
         then exit;
      move (envptr^, help^, envcnt * sizeof (stringptr));
      freemem (envptr, envcnt * sizeof (stringptr));
      envptr := help;
      getmem (envptr^ [envcnt], length (envvar) + 1);
      if envptr^ [envcnt] <> nil
         then envptr^ [envcnt]^ := envvar;
      envcnt := envcnt + 1;
      end;
   end;



{ Routines to search for files }


{ Check whether the file exists. }
function exists (fn: filename): boolean;
   
   { Returns TRUE if a file with name 'fn' exists. }

   var
      s: searchrec;  { DOS directory search result }
   begin
   findfirst (fn, readonly or hidden or sysfile or archive, s);
   exists := doserror = 0;
   end { exists };


{ Try a filename extension. }
function tryext (var fn: filename): boolean;

   { Try '.COM' and '.EXE' on current filename, modify filename if found. }

   var
      found: boolean;  { Match located }
   begin
   found := exists (fn + '.COM');
   if found
      then fn := fn + '.COM'
      else begin
      found := exists (fn + '.EXE');
      if found
         then fn := fn + '.EXE'
      end;
   tryext := found;
   end;



{ Search for the requested file. }
function findfile (var fn: filename): boolean;

   { Try to find the file 'fn' in the current path. Modifies the filename
     accordingly. }

   var
      path: string [255];  { Directory path }
      prfx: filename;  { Argument to exists }
      i, j: integer;
      ext, found: boolean;  { File extension, Match located }
   begin
   if fn = ''
      then fn := getenv ('COMSPEC');

   i := pos ('\', fn);
   j := pos ('.', fn);
   if (j < i) and (j > 0)
      then begin
      j := i;
      while (j <= length (fn)) and (fn [j] <> '.') do
         j := j + 1;
      end;
   if (j > 0) and (j = length (fn))
      then fn [0] := pred (fn [0]);

   ext := (j > 0) and (j < length (fn));

   if (ext)
      then found := exists (fn)
      else found := tryext (fn);

   if not found and (i = 0)
      then begin
      path := getenv ('PATH');
      i := 1;
      while i <= length (path) do
         begin
         j := 0;
         while (path [i] <> ';') and (i <= length (path)) do
            begin
            j := j + 1;
            prfx [j] := path [i];
            i := i + 1;
            end;
         i := i + 1;
         if (j > 0)
            then begin
            j := j + 1;
            prfx [j] := '\';
            prfx [0] := chr (j);
            prfx := prfx + fn;
            if ext
               then found := exists (prfx)
               else found := tryext (prfx);
            if found
               then begin
               fn := prfx;
               i := 999;
               end;
            end;
         end;
      end;
   findfile := found;
   end; { findfile }


{ Locate temporary storage. }
procedure tempdir (var outfn: filename);

   { Set temporary file path.
     Read "TMP/TEMP" environment. If empty or invalid, clear path.
     If TEMP is drive or drive+backslash only, return TEMP.
     Otherwise check if given path is a valid directory.
     If so, add a backslash, else clear path.
   }
   var
      drive: string [2];  { DOS drive designation }
      dir: dirstr;  { Directory path }
      name: namestr;  { Display name }
      ext: extstr;  { File extension }
      f: file;  { Stream for outfn }
      attr: word;  { Display or file attributes }
      regs: registers;  { Interrupt register values }

   begin
   outfn := getenv ('TMP');
   if outfn = ''
      then outfn := getenv ('TEMP');

   if outfn = ''
      then exit;

   if outfn [length (outfn)] in ['\', '/']
      then dec (outfn [0]);

   fsplit (outfn, dir, name, ext);
   drive := '';
   if length (dir) > 1
      then if dir [2] = ':'
         then begin
         drive := dir [1] + ':';
         delete (dir, 1, 2);
         end;

   if drive <> ''
      then begin
      regs.ah := $1c;
      regs.dl := ord (upcase (drive [1])) - ord ('A') + 1;
      msdos (regs);
      if regs.al = $ff
         then begin
         outfn := '';
         exit;
         end;
      end;

   if name = ''
      then begin
      if dir <> ''
         then outfn := ''
         else outfn := drive + '\';
      exit;
      end;

   assign (f, outfn);
   getfattr (f, attr);
   if (doserror <> 0) or
      ((attr and directory) = 0) or 
      ((attr and readonly) <> 0)
      then outfn := ''
      else outfn := outfn + '\';
   end;


{ Launch an external DOS program. }
function do_exec (xfn: filename; pars: string128; spawn: integer;
                  needed: word; newenv: boolean): integer;
   var
      swapfn: filename;  { Name of swap file }
      avail: word;  { Available for chat }
      regs: registers;  { Interrupt register values }
      envlen, einx: word;  { Dynamic storage, Data to copy }
      idx, len, rc: integer;  { Current entry number, Data length, Result of prep_swap }
      envp: bytearrayptr;  { Dynamic storage }
      swapping: integer;  { Result of spawn }
   begin

   { First, check if the file to execute exists. }

   if not findfile (xfn)
      then begin
      do_exec := RC_NOFILE;
      exit;
      end;

   { Now create a copy of the environment if the user wants it, and
     if the environment has been changed. }

   envlen := 0;
   if newenv and (envptr <> nil)
      then begin
      for idx := 0 to envcnt - 1 do
         envlen := envlen + length (envptr^ [idx]^) + 1;
      if envlen > 0
         then begin
         envlen := envlen + 1;
         getmem (envp, envlen);
         if envp = nil
            then begin
            do_exec := RC_ENVERR;
            exit;
            end;
         einx := 0;
         for idx := 0 to envcnt - 1 do
            begin
            len := length (envptr^ [idx]^);
            move (envptr^ [idx]^ [1], envp^ [einx], len);
            envp^ [einx + len] := 0;
            einx := einx + len + 1;
            end;
         envp^ [einx] := 0;
         end;
      end;

   if spawn = 0
      then swapping := -1
      else begin

      { Determine amount of free memory }
      with regs do
         begin
         ax := $4800;
         bx := $ffff;
         msdos (regs);
         avail := regs.bx;
         end;

      { No swapping if available memory > needed }

      if needed < avail
         then swapping := 0
         else begin

         { Swapping necessary, use 'TMP' or 'TEMP' environment variable
           to determine swap file path if defined. }

         swapping := spawn;
         if (spawn and USE_FILE) <> 0
            then begin
            tempdir (swapfn);

            if (dosversion and $ff) >= 3
		then swapping := swapping or CREAT_TEMP
		else begin
	   	swapfn := swapfn + swap_filename;
   	        len := length (swapfn);
         	while exists (swapfn) do
               	   begin
               	if (swapfn [len] >= 'Z')
                   then len := len - 1;
               	if (swapfn [len] = '.')
                   then len := len - 1;
               	swapfn [len] := succ (swapfn [len]);
               	end;
            end;
            swapfn [length (swapfn) + 1] := #0;
            end;
         end;
      end;

   { All set up, ready to go. }

   if swapping > 0
      then begin
      if envlen = 0
         then swapping := swapping or DONT_SWAP_ENV;

      rc := prep_swap (swapping, swapfn);
      if rc < 0
         then begin
         do_exec := RC_PREPERR or -rc;
         exit;
         end;
      end;

   xfn [length (xfn) + 1] := #0;
   pars [length (pars) + 1] := #0;
   swapvectors;
   do_exec := do_spawn (swapping, xfn, pars, envlen, envp^);
   swapvectors;

   { Free the environment buffer if it was allocated. }

   if envlen > 0
      then freemem (envp, envlen);
   end;


{ Initialisation for environment processing }

Begin
envptr := nil;
envcnt := 0;
End.

