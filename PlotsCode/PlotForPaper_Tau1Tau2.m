figsFolder = '.\Graphs\forPaper\2\';
%% 
load(".\Graphs\TwoTau_dt1us_Nt3000_Npixels100\Id0.1_N240 21-Aug-2025.mat");
pixels_ind = numel(nPixelsArr);
expT_ind = numel(timesToSave);

rhoStr = '$ \langle I_{ref}\rangle / \langle I_{samp}\rangle $';

%% Fig 1: Tau1 & Tau2 mean and STD vs Read Noise
% =========================
figTau = figure('Name',['Tau1 and Tau2 ;  N=' num2str(Nconfig) ...
    ' Npixels=' num2str(nPixelsArr(pixels_ind)) 'x' num2str(nPixelsArr(pixels_ind)) ],'units','normalized',...
    'Position',[0.1200    0.0826    0.5991    0.7701]);

insetShift = [0.129    0.1295];
insetSize = [0.21    0.1554];

% Tau1
ax(1) = subplot(2,2,1);
for k = 1:numel(readNoise)
    plot(rho_arr,mean(Kf2_tau1(:,:,k,pixels_ind,expT_ind),1),'.-','DisplayName',[' R.N. = ' num2str(readNoise(k)) 'e']);  hold on;
end

ylabel(sprintf('<K_f^2(\\tau=%g\\mus)>',tau1));
xlabel(rhoStr,'Interpreter','latex');

title(['MEAN K_f^2 for \tau_1= ' num2str(tau1) '\mus']);
grid on
set(gca,'YMinorGrid','on','XMinorGrid','on')
ylims_tua1 = ylim; xlims = xlim;
% ylims_tau1(1) = 0;
% ylim(ylims_tau1);
lgnd = legend();
lgnd.Orientation = 'horizontal';
lgnd.Position = [0.3323    0.9530    0.3782    0.0300];
% txtObj =  text(xlims(2)*1.025,-ylims_tau1(2)*0.1,sprintf('Flux=%g[ph/sp/\\mus]\nExp.Time=%gms\nNpixels=%dx%d\nNiterations=%d',Id,timesToSave(expT_ind)/1000,nPixelsArr(pixels_ind),nPixelsArr(pixels_ind),Nconfig),'EdgeColor', 'black');

inset_ax(1) = axes('Position', [0.2579    0.7095    insetSize]);
for k = 1:numel(readNoise)
    plot(rho_arr,mean(Kf2_tau1(:,:,k,pixels_ind,expT_ind),1),'.-','DisplayName',[' R.N. = ' num2str(readNoise(k)) 'e']);  hold on;
end
xlim([0 10])
ylabel(sprintf('<K_f^2(\\tau_1)>'));
xlabel(rhoStr,'Interpreter','latex');

grid on

% Tau2
ax(2) = subplot(2,2,2);
for k = 1:numel(readNoise)
    plot(rho_arr,mean(Kf2_tau2(:,:,k,pixels_ind,expT_ind),1),'.-','DisplayName',[' R.N. = ' num2str(readNoise(k)) 'e']);  hold on;
end

ylabel(sprintf('<K_f^2(\\tau=%g\\mus)>',tau2));
xlabel('reference to sample arm ratio');
title(['MEAN K_f^2 for \tau_2= ' num2str(tau2) '\mus']);
grid on
set(gca,'YMinorGrid','on','XMinorGrid','on')
set(ax(1),'YLim',get(ax(2),'YLim'));
% lgnd = legend();

inset_ax(2) = axes('Position', [0.2579    0.7095    insetSize]);
ylim_tau2 = ylim; ylim_tau2(1) = 0;

for k = 1:numel(readNoise)
    plot(rho_arr,mean(Kf2_tau2(:,:,k,pixels_ind,expT_ind),1),'.-','DisplayName',[' R.N. = ' num2str(readNoise(k)) 'e']);  hold on;
end
xlim([0 10])
ylabel(sprintf('<K_f^2(\\tau_2)>'));
xlabel('reference to sample arm ratio');
grid on

% set YLim to be the same for all K^2 graphs
set(inset_ax(1),'YLim',ylim_tau2);
set(inset_ax(2),'YLim',ylim_tau2);
set(ax(1),'YLim',ylim_tau2);
set(ax(2),'YLim',ylim_tau2);

% Std Tau1
ax(3) = subplot(2,2,3);
for k = 1:numel(readNoise)
    plot(rho_arr,std(Kf2_tau1(:,:,k,pixels_ind,expT_ind),0,1),'.-','DisplayName',[' R.N. = ' num2str(readNoise(k)) 'e']);  hold on;
end

ylabel(sprintf('std(K_f^2(\\tau=%g\\mus))',tau1));
xlabel('reference to sample arm ratio');
title(['STD K_f^2 for \tau_1= ' num2str(tau1) '\mus']);
grid on
set(gca,'YMinorGrid','on','XMinorGrid','on')
% set(ax(1),'YLim',get(ax(2),'YLim'));

inset_ax(3) = axes('Position', [0.2579    0.7095    insetSize]);
for k = 1:numel(readNoise)
    plot(rho_arr,std(Kf2_tau1(:,:,k,pixels_ind,expT_ind),0,1),'.-','DisplayName',[' R.N. = ' num2str(readNoise(k)) 'e']);  hold on;
end
ylabel(sprintf('std(K_f^2(\tau_1))'));
xlabel(rhoStr,'Interpreter','latex');

xlim([0 10])
grid on

% Std Tau2
ax(4) = subplot(2,2,4);
for k = 1:numel(readNoise)
    plot(rho_arr,std(Kf2_tau2(:,:,k,pixels_ind,expT_ind),0,1),'.-','DisplayName',[' R.N. = ' num2str(readNoise(k)) 'e']);  hold on;
end

ylabel(sprintf('std(K_f^2(\\tau=%g\\mus))',tau2));
xlabel(rhoStr,'Interpreter','latex');

title(['STD K_f^2 for \tau_2= ' num2str(tau2) '\mus']);
grid on
set(gca,'YMinorGrid','on','XMinorGrid','on')
set(ax(4),'YLim',get(ax(3),'YLim'));
xlims = xlim; ylims=ylim;

inset_ax(4) = axes('Position', [0.2579    0.7095    insetSize]);
for k = 1:numel(readNoise)
    plot(rho_arr,std(Kf2_tau2(:,:,k,pixels_ind,expT_ind),0,1),'.-','DisplayName',[' R.N. = ' num2str(readNoise(k)) 'e']);  hold on;
end
ylabel(sprintf('std(K_f^2(\tau_2))'));
xlabel(rhoStr,'Interpreter','latex');

xlim([0 10])
grid on

txtObj =  text(xlims(2)*0.75,-ylims(2)*0.12,sprintf('Flux=%g[ph/sp/\\mus] ; Exp.Time=%gms ; Npixels=%dx%d ; Niterations=%d',Id,timesToSave(expT_ind)/1000,nPixelsArr(pixels_ind),nPixelsArr(pixels_ind),Nconfig),'EdgeColor', 'black');

% set axis locations
axSize = [0.389 0.35];
axX = [0.0776 0.56];
axY = [0.55 0.0782];

ax(1).Position = [axX(1),axY(1), axSize ];
ax(2).Position = [axX(2),axY(1), axSize ];
ax(3).Position = [axX(1),axY(2), axSize ];
ax(4).Position = [axX(2),axY(2), axSize ];

for i=1:4
%     inset_ax(i).Position = [ ( ax(i).Position(1:2) + insetShift) insetSize ];
    inset_ax(i).Position(1:2) = ( ax(i).Position(1:2) + insetShift) ;
end

% Labels
labels = {'(a)', '(b)', '(c)', '(d)'};
for i = 1:4
    text(ax(i),-0.1, 1.05, labels{i}, 'Units', 'normalized', ...
         'FontSize', 14, 'FontWeight', 'bold', ...
         'HorizontalAlignment', 'center');
    set(ax(i),'FontSize',12)
end

% Save
% savefig(figTau,[figsFolder '\K2_Tau1Tau2_v1 ' date '.fig']);
% saveas(figTau,[figsFolder '\K2_Tau1Tau2_v1 ' date '.svg']);

%% Fig2 K2 Tau1 & Tau2 on the same graph for specific RN, mean and STD
% =============================
rn_ind = 3;

figTau2 = figure('Name',['Tau1 and Tau2 ;  N=' num2str(Nconfig) ...
    ' Npixels=' num2str(nPixelsArr(pixels_ind)) 'x' num2str(nPixelsArr(pixels_ind)) ],'units','normalized',...
    'Position',[0.12   0.375    0.66    0.4701]);
insetShift = [0.1758    0.4092];
insetSize = [0.1887    0.3554];
axSize = [0.3846    0.8057];
%~~~ Tau1
ax(5) = subplot(1,2,1);  
ax(5).Position = [0.0579    0.1193  axSize  ];
plot(rho_arr,mean(Kf2_tau1(:,:,rn_ind,pixels_ind,expT_ind),1),'.-','color','b','DisplayName',[' \tau_c = ' num2str(tau1) '\mus']);  hold on;
plot(rho_arr,mean(Kf2_tau2(:,:,rn_ind,pixels_ind,expT_ind),1),'.-','color',[1 0.4510 0],'DisplayName',[' \tau_c = ' num2str(tau2) '\mus']);  hold on;
  
ylabel('<K_f^2>');
xlabel('reference to sample arm ratio');
title('MEAN of K_f^2');
grid on
set(gca,'YMinorGrid','on','XMinorGrid','on')
ylims = ylim; xlims = xlim;
% ylims_tau1(1) = 0;
% ylim(ylims_tau1);
lgnd1 = legend();
lgnd1.Location = 'northwest';

% lgnd.Position = [0.1767    0.8146    0.0821    0.0763];
% txtObj =  text(xlims(2)*0.75,-ylims(2)*0.12,sprintf('ReadNoise=%de ; Flux=%g[ph/sp/\\mus] ; Exp.Time=%gms ; Npixels=%dx%d ; Niterations=%d',readNoise(rn_ind),Id,timesToSave(expT_ind)/1000,nPixelsArr(pixels_ind),nPixelsArr(pixels_ind),Nconfig),'EdgeColor', 'black');

inset_ax(5) = axes('Position',[(ax(5).Position(1:2)+insetShift)    insetSize]);
for k = 1:numel(readNoise)
    plot(rho_arr,mean(Kf2_tau1(:,:,rn_ind,pixels_ind,expT_ind),1),'.-','color','b','DisplayName',[' \tau_c = ' num2str(tau1) '\mus']);  hold on;
    plot(rho_arr,mean(Kf2_tau2(:,:,rn_ind,pixels_ind,expT_ind),1),'.-','color',[1 0.4510 0],'DisplayName',[' \tau_c = ' num2str(tau1) '\mus']);  hold on;
end
xlim([0 10])
ylabel('<K_f^2>');
xlabel(rhoStr,'Interpreter','latex');

grid on


% ~~~ Std ~~~
ax(6) = subplot(1,2,2);
ax(6).Position = [0.5062    0.1193  axSize  ];

plot(rho_arr,std(Kf2_tau1(:,:,rn_ind,pixels_ind,expT_ind),0,1),'.-','color','b','DisplayName',[' \tau_c = ' num2str(tau1) '\mus']);  hold on;
plot(rho_arr,std(Kf2_tau2(:,:,rn_ind,pixels_ind,expT_ind),0,1),'.-','color',[1 0.4510 0],'DisplayName',[' \tau_c = ' num2str(tau2) '\mus']);  

ylabel('std(K_f^2)');
xlabel(rhoStr,'Interpreter','latex');

title(['STD of K_f^2']);
grid on
set(gca,'YMinorGrid','on','XMinorGrid','on')
lgnd2 = legend();
lgnd2.Location = 'northwest';
% lgnd.Position = [0.1767    0.8146    0.0821    0.0763];

xlims = xlim; ylims=ylim;
txtObj =  text(xlims(2)*1.0255,ylims(2)*0.88,sprintf(' ReadNoise=%de\n Flux=%g[ph/sp/\\mus]\n Exp.Time=%gms\n Npixels=%dx%d\n Niterations=%d',readNoise(rn_ind),Id,timesToSave(expT_ind)/1000,nPixelsArr(pixels_ind),nPixelsArr(pixels_ind),Nconfig),'EdgeColor', 'black');

inset_ax(6) = axes('Position', [ (ax(6).Position(1:2)+insetShift)    insetSize]);
for k = 1:numel(readNoise)
    plot(rho_arr,std(Kf2_tau1(:,:,rn_ind,pixels_ind,expT_ind),0,1),'.-','color','b','DisplayName',[' \tau_c = ' num2str(tau1) '\mus']);  hold on;
    plot(rho_arr,std(Kf2_tau2(:,:,rn_ind,pixels_ind,expT_ind),0,1),'.-','color',[1 0.4510 0],'DisplayName',[' \tau_c = ' num2str(tau2) '\mus']);  
end
ylabel('std(K_f^2)');
xlabel(rhoStr,'Interpreter','latex');

xlim([0 10])
grid on


% ~~~ Labels
labels = {'(a)', '(b)'};
for i = 1:numel(labels)
    text(ax(i+4),-0.1, 1.05, labels{i}, 'Units', 'normalized', ...
         'FontSize', 14, 'FontWeight', 'bold', ...
         'HorizontalAlignment', 'center');
    set(ax(i+4),'FontSize',12)
end
%
savefig(figTau2,[figsFolder '\K2_Tau1Tau2_v2 ' date '.fig']);
saveas(figTau2,[figsFolder '\K2_Tau1Tau2_v2'  '.svg']);
 
%% Fig 3 SNR
% % =============================
% pixels_ind = numel(nPixelsArr);
% expT_ind = numel(timesToSave);
% rn_ind = 3;
% clear ax inset_ax
% figSNR = figure('Name',['SNR Tau1 and Tau2 ;  N=' num2str(Nconfig) ...
%     ' Npixels=' num2str(nPixelsArr(pixels_ind)) 'x' num2str(nPixelsArr(pixels_ind)) ],'units','normalized',...
%     'Position',[0.12   0.375    0.36    0.4701]);
% insetShift = [0.4815    0.0950];
% insetSize = [0.3396    0.3535];
% axSize = [0.3846    0.8057];
% 
% %~~~
% ax(7) = subplot(1,1,1);  
% ax(7).Position  = [0.0907    0.1100    0.8572    0.8150]; 
% 
% plot(rho_arr,mean(Kf2_tau1(:,:,rn_ind,pixels_ind,expT_ind),1)./std(Kf2_tau1(:,:,rn_ind,pixels_ind,expT_ind),0,1),'.-','color','b','DisplayName',[' \tau_c = ' num2str(tau1) '\mus']);  hold on;
% plot(rho_arr,mean(Kf2_tau2(:,:,rn_ind,pixels_ind,expT_ind),1)./std(Kf2_tau2(:,:,rn_ind,pixels_ind,expT_ind),0,1),'.-','color',[1 0.4510 0],'DisplayName',[' \tau_c = ' num2str(tau2) '\mus']);  hold on;
%   
% ylabel('SNR');
% xlabel('reference to sample arm ratio');
% title('SNR of K_f^2');
% grid on
% set(gca,'YMinorGrid','on','XMinorGrid','on')
% ylims = ylim; xlims = xlim; 
% 
% lgnd3 = legend();
% lgnd3.Location = 'southwest';
% lgnd3.Position = [0.1696    0.3812    0.1451    0.0851];
% 
% txtObj =  text(xlims(2)*0.0912,ylims(1) + diff(ylims)*0.1859,sprintf(' ReadNoise=%de\n Flux=%g[ph/sp/\\mus]\n Exp.Time=%gms\n Npixels=%dx%d\n Niterations=%d',readNoise(rn_ind),Id,timesToSave(expT_ind)/1000,nPixelsArr(pixels_ind),nPixelsArr(pixels_ind),Nconfig),'EdgeColor', 'black');
% 
% inset_ax(7) = axes('Position',[(ax(7).Position(1:2)+insetShift)    insetSize]);
% for k = 1:numel(readNoise)
%     plot(rho_arr,mean(Kf2_tau1(:,:,rn_ind,pixels_ind,expT_ind),1)./std(Kf2_tau1(:,:,rn_ind,pixels_ind,expT_ind),0,1),'.-','color','b','DisplayName',[' \tau_c = ' num2str(tau1) '\mus']);  hold on;
%     plot(rho_arr,mean(Kf2_tau2(:,:,rn_ind,pixels_ind,expT_ind),1)./std(Kf2_tau2(:,:,rn_ind,pixels_ind,expT_ind),0,1),'.-','color',[1 0.4510 0],'DisplayName',[' \tau_c = ' num2str(tau1) '\mus']);  hold on;
% end
% xlim([0 10])
% ylabel('SNR');
% xlabel('reference to sample arm ratio');
% grid on
% 
% % set YLim to be the same for all SNR graphs
% set(inset_ax(7),'YLim',get(ax(7),'YLim'));
% 
% savefig(figTau2,[figsFolder '\SNR_Tau1Tau2_ ' date '.fig']);
% saveas(figTau2,[figsFolder '\SNR_Tau1Tau2_v2 '  '.svg']);

%% Fig 4 Kf Diff
% =============================
pixels_ind = numel(nPixelsArr);
expT_ind = numel(timesToSave);
rn_ind = 3;
clear ax inset_ax
figK2Diff= figure('Name',['Kf2 Tau1 and Tau2 ;  N=' num2str(Nconfig) ...
    ' Npixels=' num2str(nPixelsArr(pixels_ind)) 'x' num2str(nPixelsArr(pixels_ind)) ],'units','normalized',...
    'Position',[0.12   0.375    0.7    0.4701]);
% inset size for 1 graph
% insetShift = [0.4815    0.0950];
% insetSize = [0.3396    0.3535];
% axSize = [0.3846    0.8057];

insetShift = [0.1495    0.3102];
insetSize = [0.1868    0.3915];
axSize = [0.3546    0.76];
axX = 0.03 + [0.0579 0.5062];   
axY = 0.1193;
% ~~~  K2 ~~~~~~~~~~~~~~~~~~~~~~~~~~~~
ax(8) = subplot(1,2,1);  
ax(8).Position = [axX(1)  axY  axSize  ];
plot(rho_arr,mean(Kf2_tau1(:,:,rn_ind,pixels_ind,expT_ind),1),'.-','color','b','DisplayName',[' \tau_c = ' num2str(tau1) '\mus']);  hold on;
plot(rho_arr,mean(Kf2_tau2(:,:,rn_ind,pixels_ind,expT_ind),1),'.-','color',[1 0.4510 0],'DisplayName',[' \tau_c = ' num2str(tau2) '\mus']);  hold on;
  
ylabel('<K_f^2(\tau_c)>');
xlabel('reference to sample arm ratio');
title('Simulation MEAN of K_f^2');
grid on
set(gca,'YMinorGrid','on','XMinorGrid','on')
ylims = ylim; xlims = xlim;
% ylims_tau1(1) = 0;
% ylim(ylims_tau1);
lgnd1 = legend();
lgnd1.Location = 'northwest';

% lgnd.Position = [0.1767    0.8146    0.0821    0.0763];
% txtObj =  text(xlims(2)*0.75,-ylims(2)*0.12,sprintf('ReadNoise=%de ; Flux=%g[ph/sp/\\mus] ; Exp.Time=%gms ; Npixels=%dx%d ; Niterations=%d',readNoise(rn_ind),Id,timesToSave(expT_ind)/1000,nPixelsArr(pixels_ind),nPixelsArr(pixels_ind),Nconfig),'EdgeColor', 'black');

inset_ax(8) = axes('Position',[(ax(8).Position(1:2)+insetShift)    insetSize]);
plot(rho_arr,mean(Kf2_tau1(:,:,rn_ind,pixels_ind,expT_ind),1),'.-','color','b','DisplayName',[' \tau_c = ' num2str(tau1) '\mus']);  hold on;
plot(rho_arr,mean(Kf2_tau2(:,:,rn_ind,pixels_ind,expT_ind),1),'.-','color',[1 0.4510 0],'DisplayName',[' \tau_c = ' num2str(tau1) '\mus']);  hold on;

xlim([0 10])
ylabel('<K_f^2(\tau_c)>');
xlabel('reference to sample arm ratio');
grid on

% ~~~  K2 diff ~~~~~~~~~~~~~~~~~~~~~~~
ax(9) = subplot(1,2,2);  
ax(9).Position  =[axX(2)  axY  axSize  ];

plot(rho_arr,mean(Kf2_tau2(:,:,rn_ind,pixels_ind,expT_ind)-Kf2_tau1(:,:,rn_ind,pixels_ind,expT_ind),1),'.-m');
  
ylabel('<K_f^2(\tau_{c2}) - K_f^2(\tau_{c1})>');
xlabel('reference to sample arm ratio');
title('Simulation Diff of K_f^2');
grid on
set(gca,'YMinorGrid','on','XMinorGrid','on')
ylims = ylim; xlims = xlim; 

txtObj =  text(xlims(2)*  1.0417,ylims(1) + diff(ylims)*0.8997, ...
    sprintf(' ReadNoise=%de\n Flux=%g[ph/sp/\\mus]\n Exp.Time=%gms\n Npixels=%dx%d\n Niterations=%d',readNoise(rn_ind),Id,timesToSave(expT_ind)/1000,nPixelsArr(pixels_ind),nPixelsArr(pixels_ind),Nconfig),...
    'EdgeColor', 'black','FontSize',12);

inset_ax(9) = axes('Position',[(ax(9).Position(1:2)+insetShift)    insetSize]);
plot(rho_arr,mean(Kf2_tau2(:,:,rn_ind,pixels_ind,expT_ind) - Kf2_tau1(:,:,rn_ind,pixels_ind,expT_ind) ,1),'.-','color','m');  hold on;
xlim([0 10])
ylabel('Diff K_f^2');
xlabel('reference to sample arm ratio');
grid on

% set YLim to be the same for all SNR graphs
set(inset_ax(8),'YLim',get(ax(8),'YLim'));

set(inset_ax(8),'FontSize',12);
set(inset_ax(9),'FontSize',12);
set(ax(8),'FontSize',15);
set(ax(9),'FontSize',15);

for i=8:9; set(ax(i),'Xlim',[0 100]); end
set(ax(8),'Ylim',[0 9e-3]); 
set(inset_ax(8),'Ylim',[0 9e-3]); 
set(ax(9),'Ylim',[0 4.5e-3]); 
set(inset_ax(9),'Ylim',[0 4.5e-3]); 
xlims = get(ax(9),'XLim'); ylims = get(ax(9),'YLim');
txtObj.Position(1:2) = [ xlims(2) * 1.05,  ylims(2)* 0.8];

savefig(figK2Diff,[figsFolder '\Diff_Tau1Tau2_ ' date '.fig']);
print(figK2Diff,[figsFolder '\Diff_Tau1Tau2_v2 '  '.svg'], '-dsvg', '-vector');
% =============================
