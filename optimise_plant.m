function r = optimise_plant(p,w,o)
%OPTIMISE_PLANT  One linear program for sizes and hourly operation.
% o.fix: 1 x 6 fixed sizes (NaN = free); o.grid = false: off-grid; o.free: which sizes may be used.
% Hourly variables: u renewables used, g grid, e electrolyser, c/d battery in/out, h hydrogen, s battery kWh, m tank kg.
if ~isfield(o,'alg'), o.alg = 'interior-point'; end, if ~isfield(o,'fix'), o.fix = nan(1,6); end, if ~isfield(o,'grid'), o.grid = true; end, if ~isfield(o,'free'), o.free = true(1,6); end
N = numel(w.pv); H = 8760/N; I = speye(N); O = sparse(N,N); e1 = ones(N,1); S = spdiags([-e1 e1],[-1 0],N,N); S(1,N) = -1; z = sparse(N,6); col = @(k,v) sparse(1:N,k,v,N,6); K = numel(p.a);
%         u  g  e  c  d  h  s  m  sizes
Aeq = [   I  I -I -I  I  O  O  O  z
          O  O  O -p.eb*H*I  H*I/p.eb  O  S  O  z
          O  O  O  O  O -H*I  O  S  z]; beq = [zeros(2*N,1);-p.D*H*e1];
A = [     I  O  O  O  O  O  O  O  col(1,-w.pv)+col(2,-w.wind)
          O  I  O  O  O  O  O  O  col(6,-e1)
          O  O  I  O  O  O  O  O  col(4,-e1)
          O  O  O  I  I  O  O  O  col(3,-p.cr*e1)
          O  O  O  O  O  O  I  O  col(3,-e1)
          O  O  O  O  O  O  O  I  col(5,-e1)
          kron(-p.a(:),[O O I]) sparse(K*N,2*N) repmat(I,K,1) sparse(K*N,2*N) sparse(1:K*N,4,-kron(p.b(:),e1),K*N,6)]; b = zeros(size(A,1),1);
f = [zeros(N,1);(w.price+p.fee)/1000*H;zeros(6*N,1);p.cost']; lb = zeros(8*N+6,1); ub = inf(8*N+6,1); if ~o.grid, ub(N+1:2*N) = 0; end
q = 8*N+(1:6); ub(q(~o.free)) = 0; k = ~isnan(o.fix); lb(q(k)) = o.fix(k); ub(q(k)) = o.fix(k);
[x,~,flag] = linprog(f/1000,A,b,Aeq,beq,lb,ub,optimoptions('linprog','Algorithm',o.alg,'Display','off','MaxIterations',500)); r.flag = flag; if flag<1, r.lcoh = NaN; r.size = nan(1,6); return, end
X = reshape(x(1:8*N),N,8); n = {'u','g','e','c','d','h','s','m'}; for j = 1:8, r.(n{j}) = X(:,j); end, r.size = x(q)'; kg = p.D*8760;
r.part = [r.size.*p.cost, H*sum(r.g.*(w.price+p.fee))/1000, p.water*kg]/kg; r.lcoh = sum(r.part); r.gridkwh = H*sum(r.g)/kg; r.used = sum(r.u)/max(1e-9,r.size(1)*sum(w.pv)+r.size(2)*sum(w.wind)); r.kwhkg = sum(r.e)/sum(r.h); r.load = mean(r.e)/max(r.size(4),1e-9);
r.gap = max(abs([Aeq*x-beq;max(0,A*x-b)]));
end
