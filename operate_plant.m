function r = operate_plant(p,w,z,mode)
%OPERATE_PLANT  Run given sizes z for a year without knowing the future.
% mode 'rule': follow renewables, buy when the tank is low. mode 'plan': every midnight, plan 48 h with
% today's published prices and yesterday's wind and sun as forecast; prices of tomorrow guessed as today's.
% Hydrogen left in the tank is worth p.keep times what it cost to make at last week's prices.
% mode 'forecast': the same plan with an accurate weather forecast for today.
N = numel(w.pv); av = z(1)*w.pv+z(2)*w.wind; E = z(4); M = z(5); m = 0.6*M; m0 = m; r.g = zeros(N,1); r.e = r.g; r.m = r.g; r.short = 0; H = 48; hc = @(e) max(0,min(p.a*e+p.b*E,[],2)); e0 = fzero(@(e) hc(e)-p.D,[0 E]);
if ~strcmp(mode,'rule')
    I = speye(H); O = sparse(H,H); L = tril(ones(H)); K = numel(p.a); q = ones(H,1);                 % x = [u g e h under]; tank = m + L*(h-D)
    A = [I I -I O zeros(H,1)]; Aeq = A; A = [kron(-p.a(:),[O O I]) repmat(I,K,1) zeros(K*H,1); O O O -L -q; O O O L 0*q; sparse(1,3*H) -ones(1,H) -M]; op = optimoptions('linprog','Algorithm','dual-simplex','Display','off');
end
for k = 1:N
    j = mod(k-1,24)+1;
    if ~strcmp(mode,'rule')
        if j==1, t = k:k+23; y = max(k-24,1):max(k-24,1)+23; fc = [av(y);av(y)]; if strcmp(mode,'forecast'), fc = [av(t);av(t)]; end, pr = [w.price(t);w.price(t)]+p.fee; b = [kron(p.b(:)*E,ones(H,1));m-0.1*M-p.D*(1:H)';M-m+p.D*(1:H)';m-p.D*H-0.2*M]; val = p.keep*(mean(w.price(max(1,k-168):k+23))+p.fee)/1000/hc(E)*E;
            x = linprog([zeros(H,1);pr/1000;zeros(H,1);-val*ones(H,1);20*M],A,b,Aeq,zeros(H,1),zeros(4*H+1,1),[fc;z(6)*ones(H,1);E*ones(H,1);inf(H+1,1)],op); if isempty(x), x = [zeros(2*H,1);e0*ones(H,1);zeros(H+1,1)]; end, buy = x(H+1:2*H); end
        e = min([E,av(k)+buy(j)]); 
    else, e = min(E,av(k)); if m<0.35*M, e = max(e,min(E,av(k)+z(6))); end, end
    if m+hc(e)-p.D<0.05*M, e = min(E,av(k)+z(6)); end, g = max(0,e-av(k)); h = hc(e);                 % safety: refill when nearly empty
    if m+h-p.D>M, lo = 0; hi = e; for i = 1:30, c = (lo+hi)/2; if hc(c)>M-m+p.D, hi = c; else, lo = c; end, end, e = lo; g = max(0,e-av(k)); h = hc(e); end
    m = m+h-p.D; if m<0, r.short = r.short-m; m = 0; end, r.g(k) = g; r.e(k) = e; r.m(k) = m;
end
kg = p.D*N; r.energy = sum(r.g.*(w.price+p.fee))/1000/kg; r.lcoh = (z*p.cost')/kg+r.energy+p.water; r.short = r.short/kg; r.drift = (m-m0)/kg; r.gridkwh = sum(r.g)/kg;
end
