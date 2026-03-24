figsFolder = '.\Graphs\forPaper\1\';
%% 
load(".\Graphs\TwoTau_dt1us_Nt3000_Npixels100\N240 two flux.mat");
%% Fonts 
fluxFontSize = 10;
lineWidth = 1;
axFontSize = 13;
rhoStr = '$ \langle I_{ref}\rangle / \langle I_{samp}\rangle $';

%% CNR High Flux
pixels_ind = numel(nPixelsArr);
expT_ind = numel(timesToSave);
flux_ind = 2;

fig_RN = figure('Name',['CNR vs Read Noise ;  N=' num2str(Nconfig) ...
    ' Npixels=' num2str(nPixelsArr(pixels_ind)) 'x' num2str(nPixelsArr(pixels_ind)) ],'units','normalized','Position',[0.2099    1.3398    0.8781    0.9278]);
ax(1) = subplot(2,2,1);
for k = 1:numel(readNoise)
    plot(rho_arr,mean(Kf2_tau2(:,:,k,pixels_ind,expT_ind,flux_ind)-Kf2_tau1(:,:,k,pixels_ind,expT_ind,flux_ind),1)./std(Kf2_tau2(:,:,k,pixels_ind,expT_ind,flux_ind),0,1),'.-','DisplayName',[' R.N. = ' num2str(readNoise(k)) 'e']);  hold on;
end
ylabel('CNR');
xlabel(rhoStr,'Interpreter','latex');
title(['High Photon Flux (' num2str(Id) '[ph/sp/\mus])'],'Interpreter','tex');
grid on
set(gca,'YMinorGrid','on','XMinorGrid','on','FontSize',axFontSize);
ylims = ylim; xlims = xlim;
ylims(1) = 0;
ylim(ylims);
lgnd = legend();
set(lgnd,'Orientation','horizontal','FontSize',13);
set(lgnd,'Position',[0.246344984723094,0.957959314499835,0.46797153024911,0.035928143712575]);
% lgnd.Position = [0.1808    0.9483    0.6072    0.0225];
% lgnd.Orientation = 'horizontal';
txtObjFlux(1) =  text(xlims(2)*0.72,ylims(2)*0.1,sprintf('Flux=%g[ph/sp/\\mus]',Id),'EdgeColor', 'black','FontSize',fluxFontSize);
txtObj =  text(xlims(2)*1.025,-ylims(2)*0.1,sprintf('Exp.Time=%gms\nNpixels=%dx%d\nNiter=%d',timesToSave(expT_ind,flux_ind)/1000,nPixelsArr(pixels_ind),nPixelsArr(pixels_ind),Nconfig),'EdgeColor', 'black','FontSize',12);

% txtObj =  text(xlims(2)*1.1,ylims(2)*0.5,sprintf('Exp.Time=%g[e]\nFlux=%g[ph/sp/\\mus]\nNpixels=%dx%d\nNiterations=%d',timesToSave(expT_ind),Id,nPixelsArr(pixels_ind),nPixelsArr(pixels_ind),Nconfig),'EdgeColor', 'black');

%% CNR High Flux - No Noise
ax(3) = subplot(2,2,3);
plot(rho_arr,mean(K2noNoise_tau2(:,:,pixels_ind,expT_ind,flux_ind)-K2noNoise_tau1(:,:,pixels_ind,expT_ind,flux_ind),1)./std(K2noNoise_tau1(:,:,pixels_ind,expT_ind,flux_ind),0,1),'.-','DisplayName','K^2 No Noise');
ylabel('CNR');
title('CNR No Noise: High Photon Flux');
set(gca,'XGrid','on','YGrid','on','YMinorGrid','on','XMinorGrid','on','FontSize',axFontSize)
xlabel(rhoStr,'Interpreter','latex');
ylim([0 45])
ylims = ylim; xlims = xlim;
txtObjFlux(2) =  text(xlims(2)*0.72,ylims(1)+diff(ylims)*0.12,sprintf('Flux=%g[ph/sp/\\mus]',fluxArr(flux_ind)),'EdgeColor', 'black','FontSize',fluxFontSize);


%% CNR Low Flux
flux_ind = 1;
ax(2) = subplot(2,2,2);
for k = 1:numel(readNoise)
    plot(rho_arr,mean(Kf2_tau2(:,:,k,pixels_ind,expT_ind,flux_ind)-Kf2_tau1(:,:,k,pixels_ind,expT_ind,flux_ind),1)./std(Kf2_tau2(:,:,k,pixels_ind,expT_ind,flux_ind),0,1),'.-','DisplayName',[' R.N.=' num2str(timesToSave(k)*0.001) 'ms']);  hold on;
end
ylabel('CNR');
xlabel(rhoStr,'Interpreter','latex');
title(['Low Photon Flux (' num2str(Id) '[ph/sp/\mus])'],'Interpreter','tex');
set(gca,'XGrid','on','YGrid','on','YMinorGrid','on','XMinorGrid','on','FontSize',axFontSize)
ylims = ylim; xlims = xlim;
ylims(1) = 0;
ylim(ylims);
txtObjFlux(3) =  text(xlims(2)*0.72,ylims(2)*0.1,sprintf('Flux=%g[ph/sp/\\mus]',Id),'EdgeColor', 'black','FontSize',fluxFontSize);

%% CNR Low Flux - No Noise
ax(4) = subplot(2,2,4);
plot(rho_arr,mean(K2noNoise_tau2(:,:,pixels_ind,expT_ind,flux_ind)-K2noNoise_tau1(:,:,pixels_ind,expT_ind,flux_ind),1)./std(K2noNoise_tau1(:,:,pixels_ind,expT_ind,flux_ind),0,1),'.-','DisplayName','K^2 No Noise');
ylabel('CNR');
title('CNR No Noise: Low Photon Flux');
% set(gca,'YMinorGrid','on')
set(gca,'XGrid','on','YGrid','on','YMinorGrid','on','XMinorGrid','on','FontSize',axFontSize)
xlabel(rhoStr,'Interpreter','latex');
ylim([0 45])
ylims = ylim; xlims = xlim;
txtObjFlux(4) =  text(xlims(2)*0.72,ylims(1)+diff(ylims)*0.12,sprintf('Flux=%g[ph/sp/\\mus]',Id),'EdgeColor', 'black','FontSize',fluxFontSize);

%% set axis locations
% axSize = [0.38 0.35];
% axX = [0.065 0.56];
% axY = [0.55 0.1];
axSize = [0.3561    0.3426];
axX = [0.065 0.5044];
axY = [0.5584 0.0833];
ax(1).Position = [axX(1),axY(1), axSize ];
ax(2).Position = [axX(2),axY(1), axSize ];
ax(3).Position = [axX(1),axY(2), axSize ];
ax(4).Position = [axX(2),axY(2), axSize ];

lgnd.Position = [0.3345    0.7059    0.0951    0.0892];
% lgnd.Orientation = 'horizontal';
%%
labels = {'(a)', '(b)', '(c)', '(d)'};
for i = 1:4
    text(ax(i),-0.1, 1.05, labels{i}, 'Units', 'normalized', ...
         'FontSize', 14, 'FontWeight', 'bold', ...
         'HorizontalAlignment', 'center');
    set(ax(i),'FontSize',axFontSize)
end

%%  inset
insetShift = [0.1929    0.1595];
insetSize = [0.1561    0.1621];
inset_ax(3) = axes('Position', [( ax(3).Position(1:2) + insetShift) insetSize],'Tag','Inset NoNoise HighFlux');
High = load(".\Graphs\TwoTau_dt1us_Nt3000_Npixels100\Id0.1_N240 21-Aug-2025.mat");
plot(rho_arr,mean(High.K2noNoise_tau2(:,:,pixels_ind,expT_ind,flux_ind)-High.K2noNoise_tau1(:,:,pixels_ind,expT_ind,flux_ind),1)./std(High.K2noNoise_tau1(:,:,pixels_ind,expT_ind,flux_ind),0,1),'k.-'); hold on;


inset_ax(4) = axes('Position', [( ax(4).Position(1:2) + insetShift) insetSize],'Tag','Inset NoNoise LowFlux');
Low = load(".\Graphs\TwoTau_dt1us_Nt3000_Npixels100\Id0.01_N240 21-Aug-2025.mat");
plot(rho_arr,mean(Low.K2noNoise_tau2(:,:,pixels_ind,expT_ind,flux_ind)-Low.K2noNoise_tau1(:,:,pixels_ind,expT_ind,flux_ind),1)./std(Low.K2noNoise_tau1(:,:,pixels_ind,expT_ind,flux_ind),0,1),'k.-');

for i=3:4
    inset_ax(i).Position = [ ( ax(i).Position(1:2) + insetShift) insetSize ];
    axes(inset_ax(i))
    ylabel('CNR');
    xlabel(rhoStr,'Interpreter','latex');
    xlim([0 4])
    ylim([0 45])
    grid on
    set(inset_ax(i),'XMinorGrid','on');
    set(inset_ax(i),'FontSize',11);
end
%%
% savefig(fig_RN,[figsFolder '\CNRvsRN ' date '.fig']);
% print(fig_RN,[figsFolder '\CNRvsRN ' date '.svg'],'-dsvg', '-vector');