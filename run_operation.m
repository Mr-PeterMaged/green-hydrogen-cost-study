function q = run_operation()
%RUN_OPERATION  Berlin: perfect foresight against a daily plan and a simple rule, same plant.
p = plant_params(); w = load_site('Berlin','Germany'); r = optimise_plant(p,coarsen(w,2),struct()); z = r.size; z(3) = 0; a = operate_plant(p,w,z,'plan'); b = operate_plant(p,w,z,'rule'); c = operate_plant(p,w,z,'forecast'); a0 = a; a = c; save results/operation.mat z a b w; a = a0;
q = [r.lcoh r.part(7) 0;c.lcoh c.energy c.short;a.lcoh a.energy a.short;b.lcoh b.energy b.short]; n = {'Perfect foresight','Daily plan, good weather forecast','Daily plan, weather as yesterday','Simple rule'}; for i = 1:4, fprintf('%-34s %.2f EUR/kg, electricity %.2f, missed %.2f%%\n',n{i},q(i,1:2),100*q(i,3)); end, fprintf('sizes %s, tank drift %.4f %.4f\n',mat2str(round(z)),a.drift,b.drift);
end
