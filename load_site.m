function w = load_site(city,zone)
%LOAD_SITE  Hourly 2023 weather (NASA POWER) and day-ahead price (SMARD.de, EUR/MWh).
f = fullfile(fileparts(mfilename('fullpath')),'data'); n = 0; id = fopen(fullfile(f,[city '.csv'])); while ~strncmp(fgetl(id),'-END HEADER-',12), n = n+1; end, fclose(id);
t = readtable(fullfile(f,[city '.csv']),'HeaderLines',n+1); w.T = t.T2M; G = t.ALLSKY_SFC_SW_DWN; w.pv = max(0,G/1000.*(1-0.0037*(w.T+0.025*G-25))*0.9);
v = t.WS50M*(100/50)^0.14; w.wind = 0.92*max(0,min(1,(v.^3-27)/(11.5^3-27))).*(v<25);       % generic 100 m turbine, 8 % losses
q = readtable(fullfile(f,'prices_2023.csv')); w.price = q.(zone); w.city = city;
end
