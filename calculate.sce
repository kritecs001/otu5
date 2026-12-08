// Independent synthesis of the dynamic correction, variant 5.
K=3;T=2;d=.3;tp=.5;alpha=16;
tau2=1/(3*alpha-2*d/T);
Kc=(T^2*tau2*alpha^3-1)/K;
tau1=(3*T^2*tau2*alpha^2-2*d*T-tau2)/(K*Kc);
s=poly(0,'s');W=syslin('c',K/(T^2*s^2+2*d*T*s+1));
L=syslin('c',Kc*(tau1*s+1)/(tau2*s+1));
D=(T^2*s^2+2*d*T*s+1)*(tau2*s+1)+K*Kc*(tau1*s+1);
disp(W,'W');disp(L,'L');disp(coeff(D),'coefficients');
disp(exp(-alpha*tp)*(1+alpha*tp+(1-alpha*tau2)*(alpha*tp)^2/2),'residual at 0.5 s');
