function run_study()
%RUN_STUDY  Cheapest plant at seven sites, four ways to run it. About 10 min.
if isempty(gcp('nocreate')), parpool(2); end                     % each problem needs about 1 GB
S = sites(); n = size(S,1); p = plant_params(); K = {'Grid only, constant','Grid only, flexible','Solar, wind and grid','Off-grid'}; J = 4*n; Q = cell(J,1);
o = {struct('free',logical([0 0 0 1 0 1])),struct('free',logical([0 0 0 1 1 1])),struct(),struct('grid',false)};
parfor j = 1:J, i = ceil(j/4); k = j-4*(i-1); w = coarsen(load_site(S{i,:}),2); r = optimise_plant(p,w,o{k}); Q{j} = [r.lcoh r.gridkwh r.kwhkg r.load r.used r.size r.part]; end %#ok<PFBNS>
R = permute(reshape(vertcat(Q{:}),4,n,[]),[2 1 3]); save results/study.mat R K S
fprintf('%-13s %-22s EUR/kg grid kWh/kg  max grid CO2  load used  solar MW wind MW batt MWh ely MW tank t grid MW\n','','');
for i = 1:n, for k = 1:4, q = squeeze(R(i,k,:))'; fprintf('%-13s %-22s %5.2f  %6.1f  %10.3f  %5.2f %5.2f  %7.1f %7.1f %7.1f %7.1f %7.1f %7.1f\n',S{i,1},K{k},q(1:2),3.38/max(q(2),1e-3),q(4:5),q(6:11)/1000); end, end
f = figure('Visible','off','Position',[0 0 1200 420]); subplot(1,2,1); bar(R(:,:,1)); set(gca,'XTickLabel',S(:,1),'XTickLabelRotation',30); ylabel('Hydrogen cost (EUR per kg)'); legend(K,'Location','southwest'); grid on;
subplot(1,2,2); bar(squeeze(R(:,3,12:19)),'stacked'); set(gca,'XTickLabel',S(:,1),'XTickLabelRotation',30); ylabel('EUR per kg'); title('Solar, wind and grid: where the money goes'); legend([p.name {'Electricity bought','Water'}],'Location','eastoutside'); grid on; print(f,'-dpng','-r130','results/study.png');
end
