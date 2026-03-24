clear
% function Plot_Theoretical_Value
figsFolder = '.\Graphs\NoiseModel\';

% load(".\Graphs\TwoTau_dt1us_Nt3000_Npixels100\Id0.1_N240 21-Aug-2025.mat");
% load(".\Graphs\TwoTau_dt1us_Nt3000_Npixels100_\ThI_round_flux0.4_N240 14-Mar-2026 20-47-38.mat");
% load(".\Graphs\TwoTau_dt1us_Nt3000_Npixels50\ThI_round_flux0.4_N240_sp1_G1_QE0.45.mat");
load(".\Graphs\TwoTau_dt1us_Nt3000_Npixels100_\ThI_round_flux0.25_N240 21-Mar-2026 19-45-30.mat");
% rn_ind = 2;
pixels_ind = 2; %numel(nPixelsArr);
expT_ind = 5; %numel(timesToSave);
%% ===============================================================================================
rho_s = 1./(1+rho_arr);
beta_l = 1;
sp = P.sp;
beta = beta_l * sp^2/(1+sp^2); % where βl is the value of β when s/p ≫ 1, which can be less than 1 due to the effect of the laser coherence length and the polarization states

K2_theory = @(x,rho_s,bet)  bet*( rho_s.^2 .* (exp(-2*x) - 1 + 2*x) ./ (2 * x^2) + 4 * rho_s .* (1 - rho_s) .* (exp(-x) - 1 + x) ./ (x.^2)  );
Ksim1 = mean(K2noNoise_tau1(:,:,pixels_ind,expT_ind),1);
Ksim2 = mean(K2noNoise_tau2(:,:,pixels_ind,expT_ind),1);
Texp = timesToSave(expT_ind);
Kth1  = K2_theory(Texp/tau1,rho_s,beta);
Kth2  = K2_theory(Texp/tau2,rho_s,beta);

Csp= 0.292;
CKs = 1.9; 
CKr = 1.47;
Nfr = size(Kf2_tau1,1);
Npix = nPixelsArr(pixels_ind);
NOI = Npix^2/(1+Csp*sp^2); 

% sigmaKs = CKs / Npix * Kth2  ;
% sigmaKr = CKr / Npix * Kth2 ; 
sigma_Kf_func = @(K2) K2.*sqrt(2*(1+2*K2)/NOI) ;
sigma_Kf2 = sigma_Kf_func(Kth2);
sigma_Kf1 = sigma_Kf_func(Kth1);


NoiseTh2  = sqrt(sigma_Kf2.^2)  ;
NoiseSim2 = std(K2noNoise_tau2(:,:,pixels_ind,expT_ind),0,1);
NoiseTh1  = sqrt(sigma_Kf1.^2)  ;
NoiseSim1 = std(K2noNoise_tau1(:,:,pixels_ind,expT_ind),0,1);


CNRth  =  ( Kth2-Kth1 ) * sqrt(Nfr) ./ NoiseTh2 ;
CNRsim =  ( Ksim2-Ksim1 ) ./ NoiseSim2 ;

rhoStr = '$ \langle I_{ref}\rangle / \langle I_{samp}\rangle $';

%% Fig - mean K^2
figCompareTheory = figure('Name',['Compare theory and  Simulation'], 'units','normalized','Position',[0.1200    0.4778    0.7842    0.3673]);

axSize = [0.3546    0.76];
axX = 0.03 + [0.0579 0.4962];   
axY = 0.1193;
% ~~~  K2 ~~~~~~~~~~~~~~~~~~~~~~~~~~~~
subplot(1,3,1);  
% ax11.Position = [axX(1)  axY  axSize  ];

lineA(1) = plot(rho_arr,Ksim2,'.-' ,'color',[1 0.4510 0] ,'DisplayName',['Simulation  \tau_c = ' num2str(tau2) '\mus']);  hold on
lineA(2) = plot(rho_arr ,Kth2,'.--','color',[1 0.4510 0] ,'DisplayName',['Theory  \tau_c = '     num2str(tau2) '\mus ']);
lineA(3) = plot(rho_arr,Ksim1,'.-' ,'color','b',          'DisplayName',['Simulation  \tau_c = ' num2str(tau1) '\mus ']);  hold on;
lineA(4) = plot(rho_arr ,Kth1,'.--','color','b',          'DisplayName',['Theory  \tau_c = '     num2str(tau1) '\mus '] );

ylabel('$\langle K_{noNoise}^2(\tau_c) \rangle$','interpreter','latex');
xlabel(rhoStr,'interpreter','latex');
title('mean K_{noNoise}^2 - Simulation vs Theory','interpreter','tex');
set(gca,'XGrid','on','YGrid','on','YMinorGrid','on','XMinorGrid','on')
lgnd1 = legend();
lgnd1.Location = 'northeast';
xlim([0 20])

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


ylabel('\sigma(K_{noNoise}^2)');
xlabel(rhoStr,'Interpreter','latex');
title('std K_{noNoise}^2 - Simulation vs Theory');
set(gca,'XGrid','on','YGrid','on','YMinorGrid','on','XMinorGrid','on')
lgnd2 = legend();
lgnd2.Location = 'northeast';
xlim([0 10])

set(gca,'FontSize',13);
for i=1:numel(lineB)
   lineB(i).LineWidth  = 1.5;
end

% SNR Plot
% figure('name','SNR - Simulation vs Theory');
subplot(1,3,3);
lineC(1) = plot(rho_arr,Ksim2./NoiseSim2,'.-','color',[0.9 0.6510 0],'DisplayName',['Simulation \tau_c=' num2str(tau2) '\mus ']); hold on
lineC(2) = plot(rho_arr ,Kth2./NoiseTh2,'.--','color',[0.9 0.6510 0],'DisplayName',['Theory \tau_c=' num2str(tau2) '\mus '] );
lineC(3) = plot(rho_arr,Ksim1./NoiseSim1,'.-','color',[0 80 200]/255,'DisplayName',['Simulation \tau_c=' num2str(tau1) '\mus ']); hold on
lineC(4) = plot(rho_arr ,Kth1./NoiseTh1,'.--','color',[0 80 200]/255,'DisplayName',['Theory \tau_c=' num2str(tau1) '\mus '] );


ylabel('K_{noNoise}^2/\sigma(K_{noNoise}^2)');
xlabel(rhoStr,'Interpreter','latex');
title('SNR_{noNoise} - Simulation vs Theory');
set(gca,'XGrid','on','YGrid','on','YMinorGrid','on','XMinorGrid','on')
lgnd2 = legend();
lgnd2.Location = 'northeast';
xlim([0 10])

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
% axList(2).Position(1) = 0.3465;
% axList(1).Position(1) = 0.6288;
%% Plot to get NOI
% Note : Different K^2 achieved by different \rho
NOIfig = figure('name','find NOI','Units','Normalized','Position',[0.3542 0.5167 0.4932 0.3889]);
subplot(1,2,1)
x_axis = Ksim1.*sqrt(2*(1+2*Ksim1));
plot( x_axis ,NoiseSim1,'*r'); hold on
ylabel('$\sigma(K_f^2)$','interpreter','latex');
xlabel('$K_f^2\sqrt{2(1+2K_f^2}$','interpreter','latex');
pp = polyfit(x_axis,NoiseSim1,1);
plot(x_axis,polyval(pp,x_axis),'--k','DisplayName',sprintf('y=%.4gx+%.4g',pp(1),pp(2)));
legend()
NOI_fit = 1./pp(1)^2 ; % m = 1/sqrt(NOI)
f_sp_fit = NOI_fit/Npix^2;
f_sp_th = 1/(1+P.sp^2*Csp);
ylims = ylim; xlims = xlim; 
text(mean(xlims)*0.2,  ylims(2)*0.7, sprintf('NOI=%.4g\nf(s/p)=%.3g\nf(s/p) Theory=%.3g',NOI_fit,f_sp_fit,f_sp_th));
title(['\tau_c=' num2str(tau1) '\mus, different \rho']);
set(gca,'FontSize',11);

subplot(1,2,2)
x_axis = Ksim2.*sqrt(2*(1+2*Ksim2));
plot( x_axis ,NoiseSim2,'*r'); hold on
ylabel('$\sigma(K_f^2)$','interpreter','latex');
xlabel('$K_f^2\sqrt{2(1+2K_f^2}$','interpreter','latex');
pp = polyfit(x_axis,NoiseSim2,1);
plot(x_axis,polyval(pp,x_axis),'--k','DisplayName',sprintf('y=%.4gx+%.4g',pp(1),pp(2)));
legend()
NOI_fit = 1./pp(1)^2 ; % m = 1/sqrt(NOI)
f_sp_fit = NOI_fit/Npix^2;
f_sp_th = 1/(1+P.sp^2*Csp);
ylims = ylim; xlims = xlim; 
text(mean(xlims)*0.2,  ylims(2)*0.7, sprintf('NOI=%.4g\nf(s/p)=%.3g\nf(s/p) Theory=%.3g',NOI_fit,f_sp_fit,f_sp_th));
title(['\tau_c=' num2str(tau2) '\mus, different \rho']);
set(gca,'FontSize',11);

% add text with parameters
ylims = ylim; xlims = xlim; 
txtObj1 = text(xlims(2) * 1.05,  ylims(2)* 0.54 ,sprintf(['  Exp.Time=%gms\n  s/p=%g\n\n',...
    '\\bfSimulation Params:\\rm\n  Flux=%g[ph/sp/\\mus]\n  Npixels=%dx%d\n  Niterations=%d\n  G=%g[DU/e]\n\n',...
    '\\bfModel Params:\\rm\n  \\beta=%g\n'],...
    timesToSave(expT_ind)/1000,sp,flux, nPixelsArr(pixels_ind),nPixelsArr(pixels_ind),Nconfig,P.G,beta),'EdgeColor', 'black','interpreter','tex');

% rearrange axes position to fit the text in figure
NOIax = findobj(NOIfig, 'type', 'axes');
NOIax(1).Position(1) = 0.5;
NOIax(2).Position(1) = 0.0793;
NOIax(1).Position(4) = 0.75;
NOIax(2).Position(4) = 0.75;
NOIax(1).Position(2) = 0.15;
NOIax(2).Position(2) = 0.15;


%% Try buid the f(s/p) for different exposure times
pixels_ind = 2; %numel(nPixelsArr);

rho_s = 1/(1+rho_arr(1));
beta_l = 1;
sp = P.sp;
beta = beta_l * sp^2/(1+sp^2); % where βl is the value of β when s/p ≫ 1, which can be less than 1 due to the effect of the laser coherence length and the polarization states

K2_theory = @(x,rho_s,bet)  bet*( rho_s.^2 .* (exp(-2.*x) - 1 + 2.*x) ./ (2 * x.^2) + 4 * rho_s .* (1 - rho_s) .* (exp(-x) - 1 + x) ./ (x.^2)  );
Ksim1 = squeeze(mean(K2noNoise_tau1(:,1,pixels_ind,:),1));
Ksim2 = squeeze(mean(K2noNoise_tau2(:,1,pixels_ind,:),1));
Texp = timesToSave;
Kth1  = K2_theory(Texp/tau1,rho_s,beta);
Kth2  = K2_theory(Texp/tau2,rho_s,beta);

Csp= 0.292;
Npix = nPixelsArr(pixels_ind);
NOI = Npix^2/(1+Csp*sp^2); 

sigma_Kf_func = @(K2) K2.*sqrt(2*(1+2*K2)/NOI) ;
sigma_Kf2 = sigma_Kf_func(Kth2)';
sigma_Kf1 = sigma_Kf_func(Kth1)';


NoiseTh2  = sqrt(sigma_Kf2.^2)  ;
NoiseSim2 = squeeze(std(K2noNoise_tau2(:,1,pixels_ind,:),0,1));
NoiseTh1  = sqrt(sigma_Kf1.^2)  ;
NoiseSim1 = squeeze(std(K2noNoise_tau1(:,1,pixels_ind,:),0,1));
%%
NOIfig2 = figure('name','find NOI with different exposure times','Units','Normalized','Position',[0.3542 0.5167 0.4932 0.3889]);
subplot(1,2,1)
x_axis = Ksim1.*sqrt(2*(1+2*Ksim1));
plot( x_axis ,NoiseSim1,'*r'); hold on
ylabel('$\sigma(K_f^2)$','interpreter','latex');
xlabel('$K_f^2\sqrt{2(1+2K_f^2}$','interpreter','latex');
pp = polyfit(x_axis,NoiseSim1,1);
plot(x_axis,polyval(pp,x_axis),'--k','DisplayName',sprintf('y=%.4gx+%.4g',pp(1),pp(2)));
legend()
NOI_fit = 1./pp(1)^2 ; % m = 1/sqrt(NOI)
f_sp_fit = NOI_fit/Npix^2;
f_sp_th = 1/(1+P.sp^2*Csp);
ylims = ylim; xlims = xlim; 
text(mean(xlims)*0.2,  ylims(2)*0.7, sprintf('NOI=%.4g\nf(s/p)=%.3g\nf(s/p) Theory=%.3g',NOI_fit,f_sp_fit,f_sp_th));
title(['\tau_c=' num2str(tau1) '\mus, different exp. Time']);
set(gca,'FontSize',11);

subplot(1,2,2)
x_axis = Ksim2.*sqrt(2*(1+2*Ksim2));
plot( x_axis ,NoiseSim2,'*r'); hold on
ylabel('$\sigma(K_f^2)$','interpreter','latex');
xlabel('$K_f^2\sqrt{2(1+2K_f^2}$','interpreter','latex');
pp = polyfit(x_axis,NoiseSim2,1);
plot(x_axis,polyval(pp,x_axis),'--k','DisplayName',sprintf('y=%.4gx+%.4g',pp(1),pp(2)));
legend()
NOI_fit = 1./pp(1)^2 ; % m = 1/sqrt(NOI)
f_sp_fit = NOI_fit/Npix^2;
f_sp_th = 1/(1+P.sp^2*Csp);
ylims = ylim; xlims = xlim; 
text(mean(xlims)*0.2,  ylims(2)*0.7, sprintf('NOI=%.4g\nf(s/p)=%.3g\nf(s/p) Theory=%.3g',NOI_fit,f_sp_fit,f_sp_th));
title(['\tau_c=' num2str(tau2) '\mus, different exp. Time']);
set(gca,'FontSize',11);

% add text with parameters
ylims = ylim; xlims = xlim; 
txtObj1 = text(xlims(2) * 1.05,  ylims(2)* 0.54 ,sprintf(['  \\rho=0\n  s/p=%g\n\n',...
    '\\bfSimulation Params:\\rm\n  Flux=%g[ph/sp/\\mus]\n  Npixels=%dx%d\n  Niterations=%d\n  G=%g[DU/e]\n\n',...
    '\\bfModel Params:\\rm\n  \\beta=%g\n'],...
    sp,flux, nPixelsArr(pixels_ind),nPixelsArr(pixels_ind),Nconfig,P.G,beta),'EdgeColor', 'black','interpreter','tex');

% rearrange axes position to fit the text in figure
NOIax2 = findobj(NOIfig2, 'type', 'axes');
NOIax2(1).Position(1) = 0.5;
NOIax2(2).Position(1) = 0.0793;
NOIax2(1).Position(4) = 0.75;
NOIax2(2).Position(4) = 0.75;
NOIax2(1).Position(2) = 0.15;
NOIax2(2).Position(2) = 0.15;