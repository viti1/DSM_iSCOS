% function Plot_Theoretical_Value
figsFolder = '.\Graphs\forPaper\1\';

% load(".\Graphs\TwoTau_dt1us_Nt3000_Npixels100\Id0.1_N240 21-Aug-2025.mat");
% load(".\Graphs\TwoTau_dt1us_Nt3000_Npixels100_\ThI_round_flux0.4_N240 14-Mar-2026 20-47-38.mat");
load(".\Graphs\TwoTau_dt1us_Nt3000_Npixels100_\ThI_round_flux0.25_N240 21-Mar-2026 19-45-30.mat");

rn_ind = 1;
pixels_ind = numel(nPixelsArr);
expT_ind = numel(timesToSave);

%% ===============================================================================================
rho_s = 1./(1+rho_arr);
beta_l = 1;
sp = P.sp;
beta = beta_l * sp^2/(1+sp^2); % where βl is the value of β when s/p ≫ 1, which can be less than 1 due to the effect of the laser coherence length and the polarization states

K2_theory = @(x,rho_s,bet)  bet*( rho_s.^2 .* (exp(-2*x) - 1 + 2*x) ./ (2 * x^2) + 4 * rho_s .* (1 - rho_s) .* (exp(-x) - 1 + x) ./ (x.^2)  );
Ksim1 = mean(Kf2_tau1(:,:,rn_ind,pixels_ind,expT_ind),1);
Ksim2 = mean(Kf2_tau2(:,:,rn_ind,pixels_ind,expT_ind),1);
Texp = timesToSave(expT_ind);
Kth1  = K2_theory(Texp/tau1,rho_s,beta);
Kth2  = K2_theory(Texp/tau2,rho_s,beta);

Csp= 0.292;
CKs = 1.45; 
CKr = 1.43;
Nfr = size(Kf2_tau1,1);
Npix = nPixelsArr(pixels_ind);
NOI = Npix^2/(1+Csp*sp^2); 

SampleIDU = P.flux * timesToSave(expT_ind) * P.QE * P.G / (P.sp)^2;
Theory_IDU = SampleIDU*(1+rho_arr) ;

sigmaKs = CKs / Npix * (P.G ./ Theory_IDU)  ;
sigmaKr = CKr / Npix * (readNoise(rn_ind)^2 ./ Theory_IDU.^2) ; 
sigma_Kf_func = @(K2) K2.*sqrt(2*(1+2*K2)/NOI) ;
sigma_Kf2 = sigma_Kf_func(Kth2);
sigma_Kf1 = sigma_Kf_func(Kth1);

NoiseTh1  = sqrt(sigmaKs.^2 + sigmaKr.^2 + sigma_Kf1.^2)  ;
NoiseSim1 = std(Kf2_tau1(:,:,rn_ind,pixels_ind,expT_ind),0,1);
NoiseTh2  = sqrt(sigmaKs.^2 + sigmaKr.^2 + sigma_Kf2.^2)  ;
NoiseSim2 = std(Kf2_tau2(:,:,rn_ind,pixels_ind,expT_ind),0,1);

CNRth  =  ( Kth2-Kth1 ) ./ NoiseTh2 ;
CNRsim =  ( Ksim2-Ksim1 ) ./ NoiseSim2 ;

rhoStr = '$ \langle I_{ref}\rangle / \langle I_{samp}\rangle $';

%% Fig 1
% figure ; 
% subplot(1,2,1);
% tau1 = 10;
% 
% plot(rho_arr ,K2_theory(Texp/tau1,rho_s,beta),'.-' );
% title('Theoretical values of K_f^2');
% ylabel(sprintf('Ks^2'))
% xlabel(rhoStr,'interpreter','latex');
% ylims = ylim; xlims = xlim;
% % text(-1.5,mean(ylims),{['Texp=' num2str(Texp) '\mus']; ['\tau_c=' num2str(tauc) '\mus' ]; ['beta=' num2str(beta)]});
% text(6,mean(ylims),{['Texp=' num2str(Texp) '\mus']; ['beta=' num2str(beta)]});
% hold on;
% tau2 = 20;
% plot(rho_arr ,K2_theory(Texp/tau2,rho_s,beta),'.-' );
% legend('\tau_c=10\mus','\tau_c=20\mus')
% xlim([0 10])
% % ylim([0 1.1])
% grid on
% 
% subplot(1,2,2);
% plot(rho_arr ,K2_theory(Texp/tau2,rho_s,beta)- K2_theory(Texp/tau1,rho_s,beta),'.-','color',[138,43,226]/255 );
% title('Theoretical values of K_f^2 diff');
% xlabel(rhoStr,'interpreter','latex');
% ylabel(sprintf('<Kf^2(\\tau_c=%g\\mus) - Kf^2(\\tau_c=%g\\mus)> )',tau1,tau2));
% xlim([0 10])
% grid on


%% Fig - compare with simulation
figCompareTheory = figure('Name',['Compare theory and  Simulation'], 'units','normalized','Position',[0.12   0.375    0.66    0.4701]);

axSize = [0.3546    0.76];
axX = 0.03 + [0.0579 0.4962];   
axY = 0.1193;
% ~~~  K2 ~~~~~~~~~~~~~~~~~~~~~~~~~~~~
ax11 = subplot(1,2,1);  
% ax11.Position = [axX(1)  axY  axSize  ];

line(1) = plot(rho_arr,mean(Kf2_tau1(:,:,rn_ind,pixels_ind,expT_ind),1),'.-','color','b'         ,'DisplayName',['Simulation  \tau_c = ' num2str(tau1) '\mus ']);  hold on;
line(2) = plot(rho_arr,mean(Kf2_tau2(:,:,rn_ind,pixels_ind,expT_ind),1),'.-','color',[1 0.4510 0],'DisplayName',['Simulation  \tau_c = ' num2str(tau2) '\mus']);  
line(3) = plot(rho_arr ,K2_theory(Texp/tau1,rho_s,beta),'.--b'                    , 'DisplayName',['Theory  \tau_c = ' num2str(tau1) '\mus ']);
line(4) = plot(rho_arr ,K2_theory(Texp/tau2,rho_s,beta),'.--','color',[1 0.4510 0], 'DisplayName',['Theory  \tau_c = ' num2str(tau1) '\mus '] );

ylabel('$\langle K_f^2(\tau_c) \rangle$','interpreter','latex');
xlabel(rhoStr,'interpreter','latex');
title('mean K_f^2 - Simulation vs Theory');
set(gca,'XGrid','on','YGrid','on','YMinorGrid','on','XMinorGrid','on')
lgnd1 = legend();
lgnd1.Location = 'northeast';
xlim([0 20])

set(gca,'FontSize',15);
for i=1:numel(line)
   line(i).LineWidth  = 1.5;
end

%% % ~~~  K2 diff ~~~~~~~~~~~~~~~~~~~~~~~
% ax12 = subplot(1,2,2);  
% ax12.Position  =[axX(2)  axY  axSize  ];
% 
% line(5) = plot(rho_arr,mean(Kf2_tau2(:,:,rn_ind,pixels_ind,expT_ind)-Kf2_tau1(:,:,rn_ind,pixels_ind,expT_ind),1),'.-','color',[138,43,226]/255,'DisplayName',['Simulation']); hold on
% line(6) = plot(rho ,K2_theory(Texp/tau2,rho_s,beta)- K2_theory(Texp/tau1,rho_s,beta),'.--','color',[138,43,226]/255,'DisplayName',['Theory'] );
% 
% for i=1:6
%    line(i).LineWidth  = 1.5;
% end
% 
% lgnd2 = legend();
% lgnd2.Location = 'northeast';
% ylabel('<K_f^2(\tau_{c2}) - K_f^2(\tau_{c1})>');
% xlabel('reference to sample arm ratio');
% title('Diff of K_f^2');
% set(gca,'XGrid','on','YGrid','on','YMinorGrid','on','XMinorGrid','on')
% xlim([0 20])
% ylim([0 4.5e-3])
% 
% txtObj2 = text(xlims(2) * 1.05,  ylims(2)* 0.6 ,mean(ylims),{'Theory Params:'; ['Texp=' num2str(Texp)*1e-3 '\ms']; ['beta=' num2str(beta)]},'EdgeColor', 'black');
% 
% 
% set(ax12,'FontSize',15);

% ~~~~  Save
% savefig(figK2Diff,[figsFolder '\Compare theory_2.fig']);
% saveas(figK2Diff,[figsFolder '\Compare theory_2.svg']);

%% ========= Normalized =========
% normalize_flag = 0;
% 
% 
% % figCompareTheory = figure('Name',['Compare theory and  Simulation'], 'units','normalized','Position',[0.12   0.375    0.66    0.4701]);
% figCompareTheory = figure('Name',['Compare theory and  Simulation'], 'units','normalized','Position',[0.12   0.375    0.36    0.4701]);
% 
% % axSize = [0.3546    0.76]; % two plots
% % axX = 0.03 + [0.0579 0.4962];   
% % axY = 0.1193;
% 
% axSize = [0.6326    0.7600];
% axX = 0.1612;
% axY = 0.1396;
% 
% % ~~~  K2 ~~~~~~~~~~~~~~~~~~~~~~~~~~~~
% ax11 = subplot(1,2,1);  
% ax11.Position = [axX(1)  axY  axSize  ];
% clear line
% 
% if normalize_flag    
%     line(1) = plot(rho_arr,Ksim1./max(Ksim1),'.-','color','b'         ,'DisplayName',['Simulation  \tau_c = ' num2str(tau1) '\mus ']);  hold on;
%     line(2) = plot(rho_arr,Ksim2./max(Ksim2),'.-','color',[1 0.4510 0],'DisplayName',['Simulation  \tau_c = ' num2str(tau2) '\mus']);  
%     line(3) = plot(rho ,Kth1./max(Kth1),'.--b'                    , 'DisplayName',['Theory  \tau_c = ' num2str(tau1) '\mus ']);
%     line(4) = plot(rho ,Kth2./max(Kth2),'.--','color',[1 0.4510 0], 'DisplayName',['Theory  \tau_c = ' num2str(tau2) '\mus '] );
% else
%     line(1) = plot(rho_arr,mean(Kf2_tau1(:,:,rn_ind,pixels_ind,expT_ind),1),'.-','color','b'         ,'DisplayName',['Simulation  \tau_c = ' num2str(tau1) '\mus ']);  hold on;
%     line(2) = plot(rho_arr,mean(Kf2_tau2(:,:,rn_ind,pixels_ind,expT_ind),1),'.-','color',[1 0.4510 0],'DisplayName',['Simulation  \tau_c = ' num2str(tau2) '\mus']);  
%     line(3) = plot(rho ,K2_theory(Texp/tau1,rho_s,beta),'.--b'                    , 'DisplayName',['Theory  \tau_c = ' num2str(tau1) '\mus ']);
%     line(4) = plot(rho ,K2_theory(Texp/tau2,rho_s,beta),'.--','color',[1 0.4510 0], 'DisplayName',['Theory  \tau_c = ' num2str(tau2) '\mus '] );
% end
% ylabel('<K_f^2(\tau_c)>');
% xlabel('reference to sample arm ratio');
% title('K_f^2');
% set(gca,'XGrid','on','YGrid','on','YMinorGrid','on','XMinorGrid','on')
% lgnd1 = legend();
% lgnd1.Location = 'northeast';
% xlim([0 20])
% 
% 
% % % ~~~  K2 diff ~~~~~~~~~~~~~~~~~~~~~~~
% % ax12 = subplot(1,2,2);  
% % ax12.Position  =[axX(2)  axY  axSize  ];
% % 
% % if normalize_flag
% %     line(5) = plot(rho_arr,(Ksim2 - Ksim1)./max(Ksim2 - Ksim1),'.-','color',[138,43,226]/255,'DisplayName',['Simulation']); hold on
% %     line(6) = plot(rho ,(Kth2 - Kth1)./max(Kth2 - Kth1),'.--','color',[138,43,226]/255,'DisplayName',['Theory'] );
% % else
% %     line(5) = plot(rho_arr,(Ksim2 - Ksim1),'.-','color',[138,43,226]/255,'DisplayName',['Simulation']); hold on
% %     line(6) = plot(rho ,(Kth2 - Kth1),'.--','color',[138,43,226]/255,'DisplayName',['Theory'] );    
% % end
% 
% if normalize_flag
%     for i=1:length(line) ; line(i).LineWidth  = 0.5; end
% else
%     for i=1:length(line) ; line(i).LineWidth  = 1.5; end
% end
% 
% % lgnd2 = legend();
% % lgnd2.Location = 'northeast';
% % ylabel('<K_f^2(\tau_{c2}) - K_f^2(\tau_{c1})>');
% % xlabel('reference to sample arm ratio');
% % title('Diff of K_f^2');
% % set(gca,'XGrid','on','YGrid','on','YMinorGrid','on','XMinorGrid','on')
% % xlim([0 20])
% 
% ylims = ylim; xlims = xlim; 
% txtObj1 = text(xlims(2) * 1.04,  ylims(2)* 0.8 ,sprintf('Simulation Params:\n  Flux=%g[ph/sp/\\mus]\n  Exp.Time=%gms\n  Npixels=%dx%d\n  Niterations=%d',Id,timesToSave(expT_ind)/1000,nPixelsArr(pixels_ind),nPixelsArr(pixels_ind),Nconfig),'EdgeColor', 'black');
% txtObj2 = text(xlims(2) * 1.04,  ylims(2)* 0.57 ,mean(ylims),{'Theory Params:'; ['  Exp.Time=' num2str(Texp*1e-3) 'ms']; ['  beta=' num2str(beta)]},'EdgeColor', 'black');
% 
% set(ax11,'FontSize',15);
% % set(ax12,'FontSize',15);
% 
% % ~~~~  Save
% if normalize_flag
%     savefig(figCompareTheory,[figsFolder '\CompareTheory normalized .fig']);
%     saveas(figCompareTheory,[figsFolder '\CompareTheory normalized.svg']);
% else
%     savefig(figCompareTheory,[figsFolder '\CompareTheory.fig']);
%     saveas(figCompareTheory,[figsFolder '\CompareTheory.svg']);
% end
%% ====CNR======
figCompareTheoryCNR = figure('Name',['Compare theory and  Simulation  - CNR'], 'units','normalized','Position',[0.12   0.375    0.36    0.4701]);
ax3 = subplot(1,1,1);
% axSize = [0.6326    0.7600];
% axX = 0.1612;
% axY = 0.1396;
% ax3.Position  =[axX(1)  axY  axSize  ];

plot(rho_arr,CNRsim,'.-','color',[138,43,226]/255,'DisplayName',['Simulation']); hold on
plot(rho_arr ,CNRth,'.--','color',[138,43,226]/255,'DisplayName',['Theory'] );

ylabel('CNR');
xlabel(rhoStr,'Interpreter','latex');
title('CNR: Theory vs Simulation');
set(gca,'XGrid','on','YGrid','on','YMinorGrid','on','XMinorGrid','on','FontSize',13)
lgnd1 = legend();
% lgnd1.Location = 'best';
lgnd1.Position = [ 0.69112      0.68241      0.17919     0.087598];
xlim([0 200]);

lines3 = findobj(ax3, 'Type', 'line');
for i=1:length(lines3) ; lines3(i).LineWidth  = 1.5; end

insetShift = [0.42293      0.06727];
insetSize = [0.31454      0.30751];
ax3_inset = axes('Position', [( ax3.Position(1:2) + insetShift) insetSize],'Tag','Inset CNR');
plot(rho_arr,CNRsim,'.-','color',[138,43,226]/255,'LineWidth',1,'DisplayName',['Simulation']); hold on
plot(rho_arr ,CNRth,'.--','color',[138,43,226]/255,'LineWidth',1,'DisplayName',['Theory'] );
xlim([0 10])
ylabel('CNR');
set(gca,'XGrid','on','YGrid','on','YMinorGrid','on','XMinorGrid','on','FontSize',11)

%% Three Graphs : K^2, sigma(K^2), SNR 

figCompareTheory = figure('Name',['Compare theory and  Simulation'], 'units','normalized','Position',[0.1200    0.4778    0.7842    0.3673]);
xlims = [0 10];

% ~~~  K2 ~~~~~~~~~~~~~~~~~~~~~~~~~~~~
subplot(1,3,1);  
% ax11.Position = [axX(1)  axY  axSize  ];

lineA(1) = plot(rho_arr,Ksim2,'.-' ,'color',[1 0.4510 0] ,'DisplayName',['Simulation  \tau_c = ' num2str(tau2) '\mus']);  hold on
lineA(2) = plot(rho_arr ,Kth2,'.--','color',[1 0.4510 0] ,'DisplayName',['Theory  \tau_c = '     num2str(tau2) '\mus ']);
lineA(3) = plot(rho_arr,Ksim1,'.-' ,'color','b',          'DisplayName',['Simulation  \tau_c = ' num2str(tau1) '\mus ']);  hold on;
lineA(4) = plot(rho_arr ,Kth1,'.--','color','b',          'DisplayName',['Theory  \tau_c = '     num2str(tau1) '\mus '] );

ylabel('$\langle K_{f}^2(\tau_c) \rangle$','interpreter','latex');
xlabel(rhoStr,'interpreter','latex');
title('mean K_{f}^2 - Simulation vs Theory','interpreter','tex');
set(gca,'XGrid','on','YGrid','on','YMinorGrid','on','XMinorGrid','on')
lgnd1 = legend();
lgnd1.Location = 'northeast';
xlim(xlims)

set(gca,'FontSize',13);
for i=1:numel(lineA)
   lineA(i).LineWidth  = 1.5;
end

% STD K^2  
% figCompareTheoryNoise = figure('Name',['Compare theory and  Simulation  - Noise'], 'units','normalized','Position',[0.12   0.375    0.36    0.4701]);
subplot(1,3,2);

% --- tau1
lineB(1) = plot(rho_arr,NoiseSim2,'.-','color',[0.9 0.6510 0],'DisplayName',['Simulation \tau_c=' num2str(tau2) '\mus ']); hold on
lineB(2) = plot(rho_arr ,NoiseTh2,'.--','color',[0.9 0.6510 0],'DisplayName',['Theory \tau_c=' num2str(tau2) '\mus '] );
lineB(3) = plot(rho_arr,NoiseSim1,'.-','color',[0 80 200]/255,'DisplayName',['Simulation \tau_c=' num2str(tau1) '\mus ']); hold on
lineB(4) = plot(rho_arr ,NoiseTh1,'.--','color',[0 80 200]/255,'DisplayName',['Theory \tau_c=' num2str(tau1) '\mus '] );


ylabel('\sigma(K_{f}^2)');
xlabel(rhoStr,'Interpreter','latex');
title('std K_{f}^2 - Simulation vs Theory');
set(gca,'XGrid','on','YGrid','on','YMinorGrid','on','XMinorGrid','on')
lgnd2 = legend();
lgnd2.Location = 'northeast';
xlim(xlims)

set(gca,'FontSize',13);
for i=1:numel(lineB)
   lineB(i).LineWidth  = 1.5;
end

% SNR Plot
subplot(1,3,3);
lineC(1) = plot(rho_arr,Ksim2./NoiseSim2,'.-','color',[0.9 0.6510 0],'DisplayName',['Simulation \tau_c=' num2str(tau2) '\mus ']); hold on
lineC(2) = plot(rho_arr ,Kth2./NoiseTh2,'.--','color',[0.9 0.6510 0],'DisplayName',['Theory \tau_c=' num2str(tau2) '\mus '] );
lineC(3) = plot(rho_arr,Ksim1./NoiseSim1,'.-','color',[0 80 200]/255,'DisplayName',['Simulation \tau_c=' num2str(tau1) '\mus ']); hold on
lineC(4) = plot(rho_arr ,Kth1./NoiseTh1,'.--','color',[0 80 200]/255,'DisplayName',['Theory \tau_c=' num2str(tau1) '\mus '] );


ylabel('K_{f}^2/\sigma(K_{noNoise}^2)');
xlabel(rhoStr,'Interpreter','latex');
title('SNR_{f} - Simulation vs Theory');
set(gca,'XGrid','on','YGrid','on','YMinorGrid','on','XMinorGrid','on')
lgnd2 = legend();
lgnd2.Location = 'best';
xlim(xlims)

set(gca,'FontSize',13);
for i=1:numel(lineC)
   lineC(i).LineWidth  = 1.5;
end

% add text with parameters
ylims = ylim; xlims = xlim; 
txtObj2 = text(xlims(2) * 1.05,  ylims(1) + diff(ylims)* 0.54 ,sprintf(['  Exp.Time=%gms\n  s/p=%g\n\n',...
    '\\bfSimulation Params:\\rm\n  Flux=%g[ph/sp/\\mus]\n  Npixels=%dx%d\n  Niterations=%d\n  G=%g[DU/e]\n\n',...
    '\\bfModel Params:\\rm\n  \\beta=%g\n'],...
    timesToSave(expT_ind)/1000,sp,flux, nPixelsArr(pixels_ind),nPixelsArr(pixels_ind),Nconfig,P.G,beta),'EdgeColor', 'black','interpreter','tex');

axList = findobj(figCompareTheory, 'type', 'axes');
pause(0.5);
for k =1:3; axList(k).Position(1) = axList(k).Position(1) - 0.05; end