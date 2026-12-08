function b=objectblk(Ko,To,yo,vo)
 b=CLSS('define');A=[0 1;-1/To^2 -0.6/To];B=[0;Ko/To^2];C=eye(2,2);D=zeros(2,1);
 b.model.rpar=[A(:);B(:);C(:);D(:)];b.model.state=[yo;vo];b.model.out=2;
 b.graphics.exprs=['[0 1;-1/To^2 -2*d/To]';'[0;Ko/To^2]';'eye(2,2)';'zeros(2,1)';'[yo;vo]'];
 b=pos(b,[280 485],[150 65],'W object: y and v');
 b.graphics.style='CLR;fillColor=white;gradientColor=none;rounded=0;displayedLabel=$\frac{num(s)}{den(s)}$';
endfunction
// Laboratory 5, variant 5. Standard executable Xcos blocks.
function b=pos(b,xy,sz,label)
 b.graphics.orig=xy; b.graphics.sz=sz; b.graphics.id=label;
endfunction
function b=gain(v,ex,xy,lab,flip)
 b=GAINBLK_f('define'); b.model.rpar=v; b.graphics.exprs=ex;
 b=pos(b,xy,[65 45],lab); if ~flip then b.graphics.style="";end
 b.graphics.style=b.graphics.style+'GAINBLK_f;fillColor=white;gradientColor=none;rounded=0;strokeWidth=1;displayedLabel='+string(v);if ~flip then b.graphics.style=b.graphics.style+';rotation=180';end
endfunction
function b=integ(v,ex,xy,lab)
 b=INTEGRAL_m('define'); b.model.state=v; b.graphics.exprs(1)=ex;
 b=pos(b,xy,[58 58],lab);
 b.graphics.style='blockWithLabel;fillColor=white;gradientColor=none;rounded=0;displayedLabel=$\frac{1}{s}$';
endfunction
function b=sumblk(signs,xy,lab)
 b=SUMMATION('define'); n=size(signs,'*');
 b.model.in=ones(n,1); b.model.in2=ones(n,1); b.model.intyp=1;
 b.model.out=1;b.model.out2=1;b.model.outtyp=1;b.model.ipar=signs;
 b.graphics.pin=zeros(n,1); b.graphics.exprs=['1';sci2exp(signs);'0'];
 b=pos(b,xy,[46 46],lab);
 b.graphics.style='blockWithLabel;shape=ellipse;perimeter=ellipsePerimeter;fillColor=white;gradientColor=none;rounded=0;displayedLabel='+strcat(string(signs)',' ');
 if n==3 then b.graphics.style=strsubst(b.graphics.style,'1 -1 -1','+ − −');else b.graphics.style=strsubst(b.graphics.style,'1 -1','+ −');b.graphics.style=strsubst(b.graphics.style,'1 1','+ +');end
endfunction
function b=tfblk(num,den,en,ed,xy,lab,y0,v0)
 b=CLR('define'); H=cont_frm(num,den); [A,B,C,D]=H(2:5);
 b.model.rpar=[A(:);B(:);C(:);D(:)]; b.model.state=zeros(size(A,1),1);
 if size(A,1)==2 then b.model.state=[C;C*A]\[y0;v0];end
 b.model.dep_ut=[or(D<>0) %t]; b.graphics.exprs=[en;ed];
 b=pos(b,xy,[150 65],lab);
 b.graphics.style='CLR;fillColor=white;gradientColor=none;rounded=0;displayedLabel=$\frac{'+'num(s)'+'}{'+'den(s)'+'}$';
endfunction
function [s,id]=add(s,b)
 id=length(s.objs)+1;s.objs(id)=b;
endfunction
function s=wire(s,a,ap,b,bp,event)
 k=length(s.objs)+1; aa=s.objs(a);bb=s.objs(b);
 if event then aa.graphics.peout(ap)=k;bb.graphics.pein(bp)=k;ct=[5 -1];
 else aa.graphics.pout(ap)=k;bb.graphics.pin(bp)=k;ct=[1 1];end
 // Link vertices follow block edges. Extra bends keep feedback outside blocks.
 xa=aa.graphics.orig(1)+aa.graphics.sz(1); ya=aa.graphics.orig(2)+aa.graphics.sz(2)/2;
 xb=bb.graphics.orig(1);yb=bb.graphics.orig(2)+bb.graphics.sz(2)*(1-bp/(size(bb.graphics.pin,'*')+1));
 if strindex(aa.graphics.style,"rotation=180")<>[] then xa=aa.graphics.orig(1);end
 if strindex(bb.graphics.style,"rotation=180")<>[] then xb=bb.graphics.orig(1)+bb.graphics.sz(1);end
 if event then ya=aa.graphics.orig(2);yb=bb.graphics.orig(2)+bb.graphics.sz(2);end
 if xa<=xb then xx=[xa;(xa+xb)/2;(xa+xb)/2;xb];yy=[ya;ya;yb;yb];
 else bend=min(ya,yb)-65;xx=[xa;xa+18;xa+18;xb-18;xb-18;xb];yy=[ya;ya;bend;bend;yb;yb];end
 s.objs(a)=aa;s.objs(b)=bb;
 s.objs(k)=scicos_link(xx=xx,yy=yy,ct=ct,from=[a ap 0],to=[b bp 1]);
endfunction
function s=fan(s,a,ap,dests,event)
 n=size(dests,1);
 if n>2 then
 if event then b=CLKSPLIT_f('define');else b=SPLIT_f('define');end;src=s.objs(a);b.graphics.orig=src.graphics.orig+[40 -40];b.graphics.sz=[1 1];[s,k]=add(s,b);s=wire(s,a,ap,k,1,event);s=wire(s,k,1,dests(1,1),dests(1,2),event);s=fan(s,k,2,dests(2:$, :),event);return;end
 if n==1 then s=wire(s,a,ap,dests(1,1),dests(1,2),event);return;end
 if event then b=CLKSPLIT_f('define');else b=SPLIT_f('define');end
 src=s.objs(a); b.graphics.orig=src.graphics.orig+[src.graphics.sz(1)+25 src.graphics.sz(2)/2];b.graphics.sz=[1 1];
 if event then b.graphics.peout=zeros(n,1);else b.model.out=-ones(n,1);b.graphics.pout=zeros(n,1);end
 [s,k]=add(s,b);s=wire(s,a,ap,k,1,event);
 for j=1:n,s=wire(s,k,j,dests(j,1),dests(j,2),event);end
endfunction
function s=make_model(kind,Ko,To,amp,yo,vo,yh,vh,kfac)
 K=3;T=2;d=.3;Kz=kfac;alpha=16;
 tau2=1/(3*alpha-2*d/T);Kc=(T^2*tau2*alpha^3-1)/K;
 tau1=(3*T^2*tau2*alpha^2-2*d*T-tau2)/(K*Kc);
 s=scicos_diagram();s.props.title='LAB5 variant 5 '+kind;s.props.tf=30;s.props.tol=[1e-8;1e-9;1e-10;30;0;1;0];
 s.props.context=['K=3;T=2;d=0.3;';'Ko='+string(Ko)+';To='+string(To)+';amp='+string(amp)+';';'yo='+string(yo)+';vo='+string(vo)+';yh='+string(yh)+';vh='+string(vh)+';';'Kz='+string(Kz)+';Kc='+string(Kc)+';tau1='+string(tau1)+';tau2='+string(tau2)+';'];
 b=STEP_FUNCTION('define');b.model.rpar.objs(1).model.rpar=[0;amp];b.model.rpar.objs(1).model.firing=0;b.model.rpar.objs(1).graphics.exprs=['0';'0';'amp'];[s,src]=add(s,pos(b,[35 490],[55 55],'Input'));
 [s,obj]=add(s,objectblk(Ko,To,yo,vo));
 [s,acc]=add(s,sumblk([1;-1;-1],[295 230],'acceleration'));
 [s,g0]=add(s,gain(K/T^2,'K/T^2',[170 230],'K/T^2',%t));
 [s,i1]=add(s,integ(vh,'vh',[410 225],'vhat'));
 [s,i2]=add(s,integ(yh,'yh',[565 225],'yhat'));
 [s,g1]=add(s,gain(2*d/T,'2*d/T',[405 125],'2d/T',%f));
 [s,g2]=add(s,gain(1/T^2,'1/T^2',[405 35],'1/T^2',%f));
 [s,err]=add(s,sumblk([1;-1],[720 380],'delta = y - yhat'));
 if kind<>'parallel' then
 [s,plus]=add(s,sumblk([1;1],[80 310],'u + correction'));
 if kind=='constant' then [s,corr]=add(s,gain(Kz,'Kz',[380 380],'L = Kz',%f));
 else [s,corr]=add(s,tfblk(Kc*(tau1*%s+1),tau2*%s+1,'Kc*(tau1*s+1)','tau2*s+1',[375 365],'L(s)',0,0));s.objs(corr).graphics.style=s.objs(corr).graphics.style+";rotation=180";end
 s=wire(s,corr,1,plus,2,%f);s=wire(s,plus,1,g0,1,%f);
 s=fan(s,src,1,[obj 1;plus 1],%f);
 else s=fan(s,src,1,[obj 1;g0 1],%f);end
 s=wire(s,g0,1,acc,1,%f);s=wire(s,g1,1,acc,2,%f);s=wire(s,g2,1,acc,3,%f);s=wire(s,acc,1,i1,1,%f);s=fan(s,i1,1,[i2 1;g1 1],%f);
 // Three independent working scopes, as in the supplied report.
 for j=1:3
 b=CSCOPE('define');b.graphics.style='CSCOPE;image=file:///'+labroot+'icons/scope.png;fillColor=white;gradientColor=none;rounded=0';b.model.rpar=[0;-5;10;30];b.graphics.exprs(5:7)=['-5';'10';'30'];b.model.ipar(1)=100+j;
 [s,sc(j)]=add(s,pos(b,[900 580-j*145],[65 58],['y';'delta';'yhat'](j)));
 end
 b=MUX('define');b.model.in=ones(5,1);b.graphics.pin=zeros(5,1);b.model.out=5;b.graphics.exprs='5';[s,mux]=add(s,pos(b,[1050 260],[25 240],'record y yhat e v vhat'));
 b=TOWS_c('define');b.model.ipar=[4000;5;ascii('TRACE')'];b.graphics.exprs=['4000';'TRACE';'0'];[s,rec]=add(s,pos(b,[1170 340],[95 50],'TRACE'));
 b=DEMUX('define');b.model.in=2;b.model.out=[1;1];b.graphics.exprs='[1;1]';[s,der]=add(s,pos(b,[520 485],[20 70],'y and v'));s=wire(s,obj,1,der,1,%f);
 s=fan(s,der,1,[err 1;sc(1) 1;mux 1],%f);
 s=fan(s,i2,1,[g2 1;err 2;sc(3) 1;mux 2],%f);
 if kind=='parallel' then dest=[sc(2) 1;mux 3];else dest=[sc(2) 1;mux 3;corr 1];end
 s=fan(s,err,1,dest,%f);s=wire(s,der,2,mux,4,%f);
 // Append another branch to the existing velocity net.
 // velocity already connected to split: extend that split rather than reconnecting output.
 ln=s.objs(i1).graphics.pout(1);split=s.objs(ln).to(1);bb=s.objs(split);bb.model.out($+1)=-1;bb.graphics.pout($+1)=0;s.objs(split)=bb;s=wire(s,split,3,mux,5,%f);
 s=wire(s,mux,1,rec,1,%f);
 b=CLOCK_c('define');b.model.rpar.objs(2).model.rpar=[.01;0];b.model.rpar.objs(2).model.firing=0;b.model.rpar.objs(2).graphics.exprs=['0.01';'0'];[s,clk]=add(s,pos(b,[1130 620],[60 40],'sample 0.01 s'));
 s=fan(s,clk,1,[sc(1) 1;sc(2) 1;sc(3) 1;rec 1],%t);
 for jj=1:length(s.objs)
 if typeof(s.objs(jj))=='Block' then
 b=s.objs(jj);b.graphics.orig(2)=700-b.graphics.orig(2)-b.graphics.sz(2);s.objs(jj)=b;
 elseif typeof(s.objs(jj))=='Link' then
 b=s.objs(jj);b.yy=700-b.yy;s.objs(jj)=b;end;end
endfunction






// Keep the report-style scope icon when Xcos reevaluates block parameters.
funcprot(0);
lab5_scope_source=mgetl(SCI+'/modules/scicos_blocks/macros/Sinks/CSCOPE.sci');
lab5_scope_source=strsubst(lab5_scope_source,'=CSCOPE(', '=LAB5_SCOPE_BASE(');
execstr(lab5_scope_source);
function [x,y,typ]=CSCOPE(job,arg1,arg2)
 rhs=argn(2);
 if rhs==1 then [x,y,typ]=LAB5_SCOPE_BASE(job);
 elseif rhs==2 then [x,y,typ]=LAB5_SCOPE_BASE(job,arg1);
 else [x,y,typ]=LAB5_SCOPE_BASE(job,arg1,arg2);end
 x.gui='CSCOPE';
 x.graphics.style='CSCOPE;image=file:///'+labroot+'icons/scope.png;fillColor=white;gradientColor=none;rounded=0';
endfunction
funcprot(1);
