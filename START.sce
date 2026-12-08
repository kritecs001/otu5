// Run this file once after unpacking the entire archive.
mode(-1);
labroot=strsubst(get_absolute_file_path('START.sce'),'\','/');
loadXcosLibs();exec(labroot+'model_lib.sci',-1);
// Workaround for Modelica initialization in the installed Scilab 2027 build.
// These diagrams use signal blocks only, so no Modelica library is needed.
if getos()=='Windows' & strindex(getversion(),'2027.0.0')<>[] then
 funcprot(0);
 function [p,d]=getModelicaPath();p=[];d=TMPDIR;endfunction
 funcprot(1);
end
function lab5_open(kind,experiment)
 if argn(2)<2 then experiment='zero';end
 if experiment=='zero' then
  names=['parallel';'constant';'dynamic'];n=find(names==kind);
  filename=labroot+'0'+string(n)+'_'+kind+'.zcos';
 else filename=labroot+'models/'+kind+'_'+experiment+'.zcos';end
 xcos(filename);
endfunction
// Refresh icon paths to support moving the unpacked folder.
files=ls(labroot+'*.zcos');more=ls(labroot+'models/*.zcos');files=[files;more];
for f=files'
 scs_m=xcosDiagramToScilab(f);
 for k=1:length(scs_m.objs)
  if typeof(scs_m.objs(k))=='Block' then
   if scs_m.objs(k).gui=='CSCOPE' then
    scs_m.objs(k).graphics.style='CSCOPE;image=file:///'+labroot+'icons/scope.png;fillColor=white;gradientColor=none;rounded=0';
   end
  end
 end
 xcosDiagramToScilab(f,scs_m);
end
mprintf('LAB5 variant 5 loaded.\n');
mprintf('lab5_open(''parallel''); lab5_open(''constant''); lab5_open(''dynamic'');\n');
lab5_open('parallel');lab5_open('constant');lab5_open('dynamic');
