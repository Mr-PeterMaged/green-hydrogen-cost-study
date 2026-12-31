function run_sensitivity()
%RUN_SENSITIVITY  Berlin, plant with solar, wind and grid: each input 30 % down and up. About 3 min.
if isempty(gcp('nocreate')), parpool(2); end
p = plant_params(); w = coarsen(load_site('Berlin','Germany'),3); n = {'Solar cost','Wind cost','Electrolyser cost','Tank cost','Electricity price','Grid fees','Wind speed yield'}; m = numel(n); Y = zeros(2*m+1,1);
parfor j = 1:2*m+1
    q = p; v = w; k = ceil(j/2); f = 1+0.3*(1-2*mod(j,2)); if j<=2*m
        switch k, case 1, q.cost(1) = q.cost(1)*f; case 2, q.cost(2) = q.cost(2)*f; case 3, q.cost(4) = q.cost(4)*f; case 4, q.cost(5) = q.cost(5)*f; case 5, v.price = v.price*f; case 6, q.fee = q.fee*f; q.cost(6) = q.cost(6)*f; case 7, v.wind = min(1,v.wind*f); end, end
    r = optimise_plant(q,v,struct()); Y(j) = r.lcoh;
end
Z = reshape(Y(1:2*m),2,m)'-Y(end); fprintf('Base %.2f EUR/kg\n',Y(end)); for k = 1:m, fprintf('%-20s %+.2f %+.2f\n',n{k},Z(k,:)); end
[~,i] = sort(max(abs(Z),[],2)); f = figure('Visible','off','Position',[0 0 800 380]); barh(Z(i,1),'FaceColor',[.2 .5 .8]); hold on; barh(Z(i,2),'FaceColor',[.9 .5 .2]); set(gca,'YTick',1:m,'YTickLabel',n(i)); grid on; xlabel(sprintf('Change in hydrogen cost from %.2f EUR/kg',Y(end))); legend('30% lower','30% higher','Location','southeast'); print(f,'-dpng','-r130','results/sensitivity.png');
end
