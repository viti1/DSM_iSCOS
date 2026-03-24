clear
figsFolder = '.\Graphs\forPaper\1\';
%% 
Flux1 = 0.1;
Flux2 = 0.01;
dataFile = ['.\Graphs\TwoTau_dt1us_Nt3000_Npixels100_\ThI_round_flux' num2str(Flux1) '_N240.mat'];
load(dataFile);
 
rhoStr = '$ \langle I_{ref}\rangle / \langle I_{samp}\rangle $';


%% CNR High Flux
expT_ind = numel(timesToSave);
rn_ind = 3;

fig_nPix = figure('Name',['CNR vs Number of pixels ;  N=' num2str(Nconfig)],'units','normalized','Position',[0.12   0.345    0.66    0.4701]);
ax(1) = subplot(1,2,1);
for pixels_ind = 1:numel(nPixelsArr)
    plot(rho_arr,mean(Kf2_tau2(:,:,rn_ind,pixels_ind,expT_ind,flux_ind)-Kf2_tau1(:,:,rn_ind,pixels_ind,expT_ind,flux_ind),1)./std(Kf2_tau2(:,:,rn_ind,pixels_ind,expT_ind,flux_ind),0,1),'.-','DisplayName',sprintf('nPixels=%dx%d',nPixelsArr(pixels_ind), nPixelsArr(pixels_ind)));  hold on;
end
ylabel('CNR');
xlabel(rhoStr,'Interpreter','latex');
% title(['CNR: High Photon Flux']);
title(sprintf('CNR: High Photon Flux (%g[ph/sp/\\mus])',Id));
grid on
set(gca,'YMinorGrid','on','XMinorGrid','on')
ylims = ylim; xlims = xlim;
ylims(1) = 0;
ylim(ylims);
% lgnd = legend();
% lgnd.Position = [0.1808    0.9483    0.6072    0.0225];
% lgnd.Orientation = 'horizontal';
% txtObj1 =  text(xlims(2)*0.72,ylims(2)*0.1,sprintf('Flux=%g[ph/sp/\\mus]',Id),'EdgeColor', 'black');
txtObj =  text(xlims(2)*1.06,-ylims(2)*0.05,sprintf('Exp.Time=%gms\nReadNoise=%ge\nNpixels=%dx%d\nNiterations=%d',timesToSave(expT_ind)/1000,readNoise(rn_ind),nPixelsArr(pixels_ind),nPixelsArr(pixels_ind),Nconfig),'EdgeColor', 'black');

% txtObj =  text(xlims(2)*1.1,ylims(2)*0.5,sprintf('Exp.Time=%g[e]\nFlux=%g[ph/sp/\\mus]\nNpixels=%dx%d\nNiter=%d',timesToSave(expT_ind),Id,nPixelsArr(pixels_ind),nPixelsArr(pixels_ind),Nconfig),'EdgeColor', 'black');


%% 
load(strrep(dataFile,['flux' num2str(Flux1)] , ['flux' num2str(Flux2)]));
 
%% CNR High Flux
flux_ind = 2;
ax(2) = subplot(1,2,2);
for pixels_ind = 1:numel(nPixelsArr)
    plot(rho_arr,mean(Kf2_tau2(:,:,rn_ind,pixels_ind,expT_ind,flux_ind)-Kf2_tau1(:,:,rn_ind,pixels_ind,expT_ind,flux_ind),1)./std(Kf2_tau2(:,:,rn_ind,pixels_ind,expT_ind,flux_ind),0,1),'.-','DisplayName',sprintf('nPixels=%dx%d',nPixelsArr(pixels_ind), nPixelsArr(pixels_ind)));  hold on;
end
ylabel('CNR');
xlabel(rhoStr,'Interpreter','latex');
title(sprintf('CNR: Low Photon Flux (%g[ph/sp/\\mus])',fluxArr(flux_ind)));
set(gca,'XGrid','on','YGrid','on','YMinorGrid','on','XMinorGrid','on')
ylims = ylim; xlims = xlim;
ylims(1) = 0;
ylim(ylims);
% txtObj1 =  text(xlims(2)*0.72,ylims(2)*0.1,sprintf('Flux=%g[ph/sp/\\mus]',Id),'EdgeColor', 'black');
lgnd = legend();
lgnd.Position

%% set axis locations
% axSize = [0.38 0.35];
% axX = [0.065 0.56];
% axY = ax(1).Position(2);
% 
% ax(1).Position = [axX(1),axY(1), axSize ];
% ax(2).Position = [axX(2),axY(1), axSize ];
% % ax(3).Position = [axX(1),axY(2), axSize ];
% % ax(4).Position = [axX(2),axY(2), axSize ];
% 
% lgnd.Position = [0.3345    0.7059    0.0951    0.0892];
% lgnd.Orientation = 'horizontal';
ax(1).Position = [0.0708    0.1431    0.3409    0.7819];
ax(2).Position(1) = [0.6157    0.1431    0.3431    0.7819];
lgnd.Position = [0.426,0.538,0.12,0.19];
txtObj.Position = [221,22.56,0];
%%
% ax(3) = [0 45];
% ax(4) = [0 45];
labels = {'(a)', '(b)'}; %, '(c)', '(d)'};
for i = 1:numel(ax)
    text(ax(i),-0.1, 1.05, labels{i}, 'Units', 'normalized', ...
         'FontSize', 14, 'FontWeight', 'bold', ...
         'HorizontalAlignment', 'center');
    set(ax(i),'FontSize',12)
end
%% 
%%
% parmStr= sprintf('RN%ge_Id%g_Npix%g_N%d',readNoise(rn_ind),Id,nPixelsArr(pixels_ind),Nconfig);
% savefig(fig_nPix,[figsFolder '\CNRvsNpix ' date '.fig']);
% saveas(fig_nPix,[figsFolder '\CNRvsNpix ' date '.svg']);