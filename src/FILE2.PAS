{ File copying and relocation. }
{$A+,B+,E+,F+,I+,L+,N-,O+,R-,S+,V-}
unit file2;

interface

uses
  crt, dos, overlay,
  execbat, file0,
  common;

procedure copyfile(var ok,nospace:boolean; showprog:boolean;
                   srcname,destname:astr);
procedure movefile(var ok,nospace:boolean; showprog:boolean;
                   srcname,destname:astr);

implementation

{ Copy the selected file. }
procedure copyfile(var ok,nospace:boolean; showprog:boolean;
									 srcname,destname:astr);
var buffer:array[1..16384] of byte;  { I/O buffer }
		fs,dfs:longint;
		nrec,i:integer;  { Destination record }
		src,dest:file;  { Working binary file, Destination address }

	{ Process the file date. }
	procedure dodate;
	var r:registers;  { DOS or BIOS register block }
			od,ot,ha:integer;
	begin
		srcname:=srcname+#0;
		destname:=destname+#0;
		with r do begin
			ax:=$3d00; ds:=seg(srcname[1]); dx:=ofs(srcname[1]); msdos(dos.registers(r));
			ha:=ax; bx:=ha; ax:=$5700; msdos(dos.registers(r));
			od:=dx; ot:=cx; bx:=ha; ax:=$3e00; msdos(dos.registers(r));
			ax:=$3d02; ds:=seg(destname[1]); dx:=ofs(destname[1]); msdos(dos.registers(r));
			ha:=ax; bx:=ha; ax:=$5701; cx:=ot; dx:=od; msdos(dos.registers(r));
			ax:=$3e00; bx:=ha; msdos(dos.registers(r));
		end;
	end;

begin
	ok:=TRUE; nospace:=FALSE;
	assign(src,srcname);
	{$I-} reset(src,1); {$I+}
	if (ioresult<>0) then begin ok:=FALSE; exit; end;
	dfs:=freek(exdrv(destname));
	fs:=trunc(filesize(src)/1024.0)+1;
	if (fs>=dfs) then begin
		if (filerec(src).mode<>fmclosed) then close(src);
		nospace:=TRUE; ok:=FALSE;
		exit;
	end else begin
		assign(dest,destname);
		{$I-} rewrite(dest,1); {$I+}
		if (ioresult<>0) then begin ok:=FALSE; exit; end;

		if (showprog) then SetGraph( Round( (FileSize(src)/16384) ) );
		repeat
			blockread(src,buffer,16384,nrec);
			blockwrite(dest,buffer,nrec);
			if (showprog) then IncrementGraph;
		until (nrec<16384);
		if (showprog) then
		begin
			FillGraph;
		end;

		if (filerec(dest).mode<>fmclosed) then close(dest);
		if (filerec(src).mode<>fmclosed) then close(src);
		dodate;
	end;
end;

{ Replace all matching substrings. }
function substall(src,old,new:astr):astr;
var p:integer;
begin
	p:=1;
	while p>0 do begin
		p:=pos(old,src);
		if p>0 then begin
      insert(new,src,p+length(old));
      delete(src,p,length(old));
    end;
  end;
  substall:=src;
end;

{ Move a listing line. }
procedure movline(var src:astr; s1,s2:astr);
begin
  src:=substall(src,'@F',s1);
  src:=substall(src,'@I',s2);
end;

{ Relocate the selected file. }
procedure movefile(var ok,nospace:boolean; showprog:boolean;
                   srcname,destname:astr);
var dfs,dft:integer;  { Result of freek }
    f:file;  { Stream for srcname }
		s,s1,s2,s3,opath:astr;  { Original directory }
begin
  ok:=TRUE; nospace:=FALSE;

  getdir(0,opath);
	assign(f,srcname); {$I-} reset(f,1); {$I+}
	dft:=trunc(filesize(f)/1024.0)+1;
	if (filerec(f).mode<>fmclosed) then close(f);
	if upcase(destname[1])=upcase(srcname[1]) then begin
		{AAAHHH The FAT Move}
		SetGraph(1);
		rename(f,destname);
		FillGraph;
	end else begin
		{Do a NORMAL file move}
		dfs:=freek(exdrv(destname));
		copyfile(ok,nospace,showprog,srcname,destname);
		if ((ok) and (not nospace)) then begin
			{$I-} erase(f); {$I+}
		end;
	end;
	chdir(opath);
end;

end.
