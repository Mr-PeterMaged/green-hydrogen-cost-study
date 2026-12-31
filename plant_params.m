function p = plant_params()
%PLANT_PARAMS  1 tonne of hydrogen a day, all hours. Costs are assumed values in EUR.
p.D = 1000/24;                                                            % kg/h to the customer
crf = @(n) 0.07/(1-1.07^-n);                                              % 7 % interest
p.name = {'Solar','Wind','Battery','Electrolyser','Tank','Grid connection'};
p.capex = [650 1300 250 1400 500 0]; p.life = [25 25 12 15 25 25]; p.om = [0.015 0.025 0.01 0.03 0.01 0];      % per kW, kW, kWh, kW, kg, kW
p.cost = p.capex.*(arrayfun(crf,p.life)+p.om)+[0 0 0 0 0 60];             % EUR per unit and year; connection fee EUR/kW a year
p.fee = 25; p.water = 20/1000*3;                                          % grid fee EUR/MWh; 20 litres per kg at 3 EUR/m^3
p.keep = 0.65; p.eb = 0.95; p.cr = 0.5;                                                  % value of stored hydrogen (operate_plant.m); battery one-way efficiency; power per kWh
c.i0 = 1e-3; c.alpha = 0.5; c.R = 0.15; c.Rt = 1300; c.F = 96485; c.Mh = 2.016e-3; c.ix = 0.01; c.ir = 1.5; c.bop = 0.04; c.conv = 0.97; c.Vtn = 1.481; c.T = 70; c.p = 30; p.c = c;
i = linspace(0.01,c.ir,400); V = cell_voltage(c,i,c.T,c.p); P = i.*V/(c.ir*V(end)); h = (i-c.ix)*3600*c.Mh/(2*c.F)./(c.ir*V(end)/1000)*c.conv*(1-c.bop);   % kg/h per kW of rated AC power
k = [50 170 330]; s = (h(k+1)-h(k-1))./(P(k+1)-P(k-1)); p.a = s; p.b = h(k)-s.*P(k); p.curve = [P;h];       % h <= a*P+b*rated: tangents of a concave curve
end
