function run_tests()
%RUN_TESTS  Stack physics, optimiser against hand solutions, and Simscape. About 2 min.
p = plant_params(); P = p.curve(1,:); h = max(0,min(p.a.*P'+p.b,[],2))'; k = P>0.15; report('planning curve against stack model',100*max(abs(h(k)./p.curve(2,k)-1)),2.5,'%');
w = struct('pv',zeros(8760,1),'wind',zeros(8760,1),'price',60*ones(8760,1)); o = struct('free',logical([0 0 0 1 0 1])); r = optimise_plant(p,w,o);
f = @(E) (E*p.cost(4)+e_need(p,E)*(p.cost(6)+8.76*(60+p.fee)))/(p.D*8760)+p.water; E0 = p.D/min(p.a+p.b); [~,v] = fminbnd(f,E0,3*E0,optimset('TolX',1e-3)); report('flat price: optimiser vs one-variable search',abs(r.lcoh-v),1e-3,'EUR/kg');
W = coarsen(load_site('Berlin','Germany'),6); a = optimise_plant(p,W,struct()); report('constraints met',a.gap,1e-3,''); b = optimise_plant(p,W,struct('free',logical([1 0 1 1 1 1]))); report('removing wind never helps',a.lcoh-b.lcoh,1e-4,'EUR/kg'); H = 6*sum(a.h); report('hydrogen balance',100*abs(H/(p.D*8760)-1),0.01,'%');
x = verify_simscape(28); report('Simscape hydrogen in 4 weeks',abs(x.h2),3,'%'); report('Simscape total cost in 4 weeks',abs(x.cost),0.5,'%'); fprintf('     cost of hydrogen: Simscape %.2f, planning model %.2f EUR/kg\n',x.lcoh);
end
function e = e_need(p,E), e = max((p.D-p.b*E)./p.a); end
function report(n,v,lim,u), s = {'FAIL','PASS'}; fprintf('%s %s: %.3g %s (limit %g)\n',s{(v<=lim)+1},n,v,u,lim); assert(v<=lim,'%s',n); end
