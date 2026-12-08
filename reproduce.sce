mode(-1);labroot=strsubst(get_absolute_file_path('reproduce.sce'),'\','/');loadXcosLibs();exec(labroot+'model_lib.sci',-1);
// Modelica is not used in these signal diagrams. Avoid the installed 2027 Modelica path initialization crash.
funcprot(0);function [p,d]=getModelicaPath();p=[];d=TMPDIR;endfunction;funcprot(1);
kindnames=['parallel';'constant';'dynamic'];
cases=['zero';'initial_A';'initial_B';'step_2';'step_half';'T_double';'T_half';'K_double';'K_half'];
pars=[3 2 1 0 0 0 0 1;3 2 1 1 -.5 0 0 1;3 2 1 0 0 1 .5 1;3 2 2 0 0 0 0 1;3 2 .5 0 0 0 0 1;3 4 1 1 -.5 0 0 1;3 1 1 1 -.5 0 0 1;6 2 1 1 -.5 0 0 1;1.5 2 1 1 -.5 0 0 1];
for ki=1:3
 kind=kindnames(ki);
 for ci=1:9
 q=pars(ci,:);scs_m=make_model(kind,q(1),q(2),q(3),q(4),q(5),q(6),q(7),q(8));
 name=kind+'_'+cases(ci);
 xcosDiagramToScilab(labroot+'models/'+name+'.zcos',scs_m);
 if ci==1 then xcosDiagramToScilab(labroot+'0'+string(ki)+'_'+kind+'.zcos',scs_m);end
 for j=1:length(scs_m.objs),if typeof(scs_m.objs(j))=='Block' then if scs_m.objs(j).gui=='CSCOPE' then scs_m.objs(j).model.sim=list('trash',4);end;end;end
 [Info,status]=xcos_simulate(scs_m,4);
 if ~status then error(name+' FAILED');end
 csvWrite([TRACE.time TRACE.values],labroot+'results/'+name+'.csv');mprintf('PASS %s\n',name);
 end
end
for f=[.5 2]
 for ic=[0 1]
 scs_m=make_model('constant',3,2,1,ic,-.5*ic,0,0,f);name='constant_L'+string(f)+'_IC'+string(ic);
 xcosDiagramToScilab(labroot+'models/'+name+'.zcos',scs_m);
 for j=1:length(scs_m.objs),if typeof(scs_m.objs(j))=='Block' then if scs_m.objs(j).gui=='CSCOPE' then scs_m.objs(j).model.sim=list('trash',4);end;end;end
 [Info,status]=xcos_simulate(scs_m,4);if ~status then error(name+' FAILED');end
 csvWrite([TRACE.time TRACE.values],labroot+'results/'+name+'.csv');mprintf('PASS %s\n',name);
 end
end
mprintf("All 31 simulations completed.\n");
