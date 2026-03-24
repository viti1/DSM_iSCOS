figsFolder = '.\Graphs\forPaper\2\';
%% 
 load(".\Graphs\long_TwoTau_dt1us_Nt1600\Id0.1_N410 05-Aug-2025 14-38-07.mat");
 
%load(".\Graphs\long_TwoTau_dt1us_Nt1600\Id0.01_N410 05-Aug-2025 16-48-59.mat");
%%
fig_expT = figure('Name',['CNR vs ExpTime ;  N=' num2str(Nconfig) ],'units','normalized','Position',[0.0832    0.0826    0.66    0.7701]);
rhoStr = '$ \langle I_{ref}\rangle / \langle I_{samp}\rangle $';

%% Read Noise 2.5e 50x50 Id=0.1
ax(1) = subplot(2,2,1);
rn_ind = 1;
pixels_ind = 3;
expT_idx = [1:4,8,9,size(Kf2_tau2,5)];
% fig_expT2 = figure('Name',['CNR vs ExpTime ;  ReadNoise=' num2str(readNoise(rn_ind)) 'e N=' num2str(Nconfig) ' Id=' num2str(Id)...
%     ' Npixels=' num2str(nPixelsArr(pixels_ind)) 'x' num2str(nPixelsArr(pixels_ind)) ],'units','normalized','Position',[0.0473    0.3236    0.3148    0.3271]);
for k = expT_idx
    plot(rho_arr,mean(Kf2_tau2(:,:,rn_ind,pixels_ind,k)-Kf2_tau1(:,:,rn_ind,pixels_ind,k),1)./std(Kf2_tau2(:,:,rn_ind,pixels_ind,k),0,1),'.-','DisplayName',[' expT=' num2str(timesToSave(k)*0.001) 'ms']);  hold on;
end
% ylabel(sprintf('<K_f^2(\\tau=%g\\mus) - K_f^2(\\tau=%g\\mus)> / std(K_f^2(\\tau=%g\\mus)))',tau1,tau2,tau1));
ylabel('CNR');
xlabel(rhoStr,'Interpreter','latex');

parmStr= sprintf('ReadNoise=%ge  Flux=%g[ph/sp/\\mus]  Npix=%dx%d',readNoise(rn_ind),Id,nPixelsArr(pixels_ind),nPixelsArr(pixels_ind));
title(['CNR: ' parmStr]);
grid on
set(gca,'YMinorGrid','on','XMinorGrid','on')
lgnd=legend();
% lgnd.Position([]);
ylims1 = ylim; xlims1 = xlim;
ylim([0 8])
% txtObj =  text(xlims(2)*1.1,ylims(2)*0.2,sprintf('readNoise=%ge\nId=%g[ph/sp/\\mus]\nNpixels=%dx%d\nNiterations=%d',readNoise(rn_ind),Id,nPixelsArr(pixels_ind),nPixelsArr(pixels_ind),Nconfig),'EdgeColor', 'black');

%% read Noise = 50e 50x50 pixels Id=0.1
ax(2) = subplot(2,2,2);
rn_ind = 4;
pixels_ind = 3;
for k = expT_idx
    plot(rho_arr,mean(Kf2_tau2(:,:,rn_ind,pixels_ind,k)-Kf2_tau1(:,:,rn_ind,pixels_ind,k),1)./std(Kf2_tau2(:,:,rn_ind,pixels_ind,k),0,1),'.-','DisplayName',[' expT=' num2str(timesToSave(k)*0.001) 'ms']);  hold on;
end
% ylabel(sprintf('<K_f^2(\\tau=%g\\mus) - K_f^2(\\tau=%g\\mus)> / std(K_f^2(\\tau=%g\\mus)))',tau1,tau2,tau1));
ylabel('CNR');
xlabel(rhoStr,'Interpreter','latex');

parmStr= sprintf('ReadNoise=%ge Flux=%g[ph/sp/\\mus] Npix=%dx%d',readNoise(rn_ind),Id,nPixelsArr(pixels_ind),nPixelsArr(pixels_ind));
title(['CNR: ' parmStr]);
grid on
set(gca,'YMinorGrid','on','XMinorGrid','on')
% ylims2 = ylim; xlims2 = xlim;
% ylims_tot = [0 max(ylims1(2),ylims2(2))];
% ylim(ylims_tot);
% set(ax(1),'YLim',[0 8]);
ylim([0 8])
% txtObj =  text(xlims(2)*1.1,ylims(2)*0.2,sprintf('readNoise=%ge\nId=%g[ph/sp/\\mus]\nNpixels=%dx%d\nNiterations=%d',readNoise(rn_ind),Id,nPixelsArr(pixels_ind),nPixelsArr(pixels_ind),Nconfig),'EdgeColor', 'black');

% parmStr= sprintf('RN%ge_Id%g_Npix%g_N%d',readNoise(rn_ind),Id,nPixelsArr(pixels_ind),Nconfig);


%% Read Noise 2.5e 10x10 Id=0.1
ax(3) = subplot(2,2,3);
rn_ind = 1;
pixels_ind = 1;

for k = expT_idx
    plot(rho_arr,mean(Kf2_tau2(:,:,rn_ind,pixels_ind,k)-Kf2_tau1(:,:,rn_ind,pixels_ind,k),1)./std(Kf2_tau2(:,:,rn_ind,pixels_ind,k),0,1),'.-','DisplayName',[' expT=' num2str(timesToSave(k)*0.001) 'ms']);  hold on;
end
ylabel('CNR');
xlabel(rhoStr,'Interpreter','latex');

parmStr= sprintf('ReadNoise=%ge  Flux=%g[ph/sp/\\mus]  Npix=%dx%d',readNoise(rn_ind),Id,nPixelsArr(pixels_ind),nPixelsArr(pixels_ind));
title(['CNR: ' parmStr]);
grid on
set(gca,'YMinorGrid','on','XMinorGrid','on')
ylims = ylim; xlims = xlim;
ylims(1) = 0;
ylim(ylims);
% txtObj =  text(xlims(2)*1.1,ylims(2)*0.2,sprintf('readNoise=%ge\nId=%g[ph/sp/\\mus]\nNpixels=%dx%d\nNiterations=%d',readNoise(rn_ind),Id,nPixelsArr(pixels_ind),nPixelsArr(pixels_ind),Nconfig),'EdgeColor', 'black');

%%  Id = 0.01 
load(".\Graphs\long_TwoTau_dt1us_Nt1600\Id0.01_N410 05-Aug-2025 16-48-59.mat");
ax(4) = subplot(2,2,4);
rn_ind = 1;
pixels_ind = numel(nPixelsArr);

for k = expT_idx
    lines(k) = plot(rho_arr,mean(Kf2_tau2(:,:,rn_ind,pixels_ind,k)-Kf2_tau1(:,:,rn_ind,pixels_ind,k),1)./std(Kf2_tau2(:,:,rn_ind,pixels_ind,k),0,1),'.-','DisplayName',[' expT=' num2str(timesToSave(k)*0.001) 'ms']);  hold on; %#ok<SAGROW>
end
% delete(lines(1)); % the 0.5ms exposure time is too small for the flux
ylabel('CNR');
xlabel(rhoStr,'Interpreter','latex');

parmStr= sprintf('ReadNoise=%ge  Flux=%g[ph/sp/\\mus]  Npix=%dx%d',readNoise(rn_ind),Id,nPixelsArr(pixels_ind),nPixelsArr(pixels_ind));
title(['CNR: ' parmStr]);
grid on
set(gca,'YMinorGrid','on','XMinorGrid','on')
ylims = ylim; xlims = xlim;
ylims(1) = 0;
ylim(ylims);

%% set axis locations
axSize = [0.4 0.35];
axX = [0.065 0.56];
axY = [0.55 0.1];
lgnd.Position = [0.1808    0.9483    0.6072    0.0225];
lgnd.Orientation = 'horizontal';
ax(1).Position = [axX(1),axY(1), axSize ];
ax(2).Position = [axX(2),axY(1), axSize ];
ax(3).Position = [axX(1),axY(2), axSize ];
ax(4).Position = [axX(2),axY(2), axSize ];
%%
figure(fig_expT);
labels = {'(a)', '(b)', '(c)', '(d)'};
for i = 1:4
    text(ax(i),-0.1, 1.05, labels{i}, 'Units', 'normalized', ...
         'FontSize', 14, 'FontWeight', 'bold', ...
         'HorizontalAlignment', 'center');
end
%%
% parmStr= sprintf('RN%ge_Id%g_Npix%g_N%d',readNoise(rn_ind),Id,nPixelsArr(pixels_ind),Nconfig);
savefig(fig_expT,[figsFolder '\CNRvsExpT ' date '.fig']);
print(fig_expT,[figsFolder '\CNRvsExpT'  '.svg'],'-dsvg', '-vector');
