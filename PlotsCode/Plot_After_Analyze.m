%% Collect Data
addpath(['.' filesep 'auxiliary']);
clear
if ispc
    dataDir = 'D:\Vika\DSM_Sim_Data\';
else
    dataDir = ['.' filesep 'Data'];
end
% currTest = 'long_TwoTau_dt1us_Nt1600';
currTest = 'TwoTau_dt1us_Nt3000_Npixels100';
outFolder = ['.' filesep 'Graphs' filesep strrep(currTest,'*','')];

analyzeFlag = 1;

if analyzeFlag
    nPixelsArr = [ 10 25 50 100];
    readNoise = [ 2.5 10 25 50 ];
    Id = 0.01;
    outputFile = AnalyzeSeveralRuns(dataDir,currTest,nPixelsArr,readNoise,Id);
    Id = 0.1;
    outputFile = AnalyzeSeveralRuns(dataDir,currTest,nPixelsArr,readNoise,Id);
else
    Id = 0.01; %#ok<UNRCH>
    outputFileDir = dir([outFolder  '\Id' num2str(Id) '*.mat']); %#ok<UNRCH>
    Narr = cellfun(@(x) ExtractParametersFromString(x,'N'),{outputFileDir.name});
    [~,ind] = max(Narr); 
    outputFile = [outFolder filesep outputFileDir(ind).name];
end

load(outputFile);   

%% Plot for diff read Noise
smallGraphFlag = 0;

readNoiseArrStr=char(join(string(readNoise), ","));

time_ind = 2;
pixels_ind = numel(nPixelsArr);

fig1 = figure('Name',['tau Diff ;  expT=' num2str(timesToSave(time_ind)) ' N=' num2str(Nconfig) ' Id=' num2str(Id)...
    ' Npixels=' num2str(nPixelsArr(pixels_ind)) 'x' num2str(nPixelsArr(pixels_ind)) ' readNoise=[' readNoiseArrStr ']e'],'units','normalized','Position',[0.01 0.15 0.85 0.65]);
if ~smallGraphFlag
    Nx = 3;
    Ny = 2;
else
    Nx = 2;
    Ny = 1;
end
% CNR 
subplot(2,3,1);
for k = 1:size(Kf2_tau2,3)
    plot(rho_arr,mean(Kf2_tau2(:,:,k,pixels_ind,time_ind)-Kf2_tau1(:,:,k,pixels_ind,time_ind),1)./std(Kf2_tau1(:,:,k,pixels_ind,time_ind),0,1),'.-','DisplayName',['K_f^2 r.n.=' num2str(readNoise(k))]);  hold on;
end
% ylabel(sprintf('<K_f^2(\\tau=%g\\mus) - K_f^2(\\tau=%g\\mus)> / std(K_f^2(\\tau=%g\\mus)))',tau1,tau2,tau1));
ylabel('<K_f^2(\tau_1) - K_f^2(\tau_2)> / std(K_f^2(\tau_1))');
xlabel('\rho (<I_{ref}>/<I_{samp}>)')
title(['CNR']);
set(gca,'YMinorGrid','on')

% No Noise
if ~smallGraphFlag
    subplot(Ny,Nx,1+Nx);
else
    subplot(Ny,Nx,2);
end
plot(rho_arr,mean(K2noNoise_tau2(:,:,pixels_ind,time_ind)-K2noNoise_tau1(:,:,pixels_ind,time_ind),1)./std(K2noNoise_tau1(:,:,pixels_ind,time_ind),0,1),'.-','DisplayName','K^2 No Noise');
% ylabel(sprintf('<K^2(\\tau=%g\\mus) - K^2(\\tau=%g\\mus)> / std(K^2(\\tau=%g\\mus)))',tau1,tau2,tau1));
legend();
ylabel('<K^2(\tau_1) - K^2(\tau_2)> / std(K^2(\tau_1))');
title('CNR No Noise');
set(gca,'YMinorGrid','on')

% Text box with params
ylims = ylim; xlims = xlim;
text(-xlims(end)/2, ylims(2)*1.1,{['expT=' num2str(timesToSave(time_ind)*0.001) 'ms']; ['Niter=' num2str(Nconfig)];[ 'Id=' num2str(Id) 'ph/sp/\mus'];...
    ['Npixels=' num2str(nPixelsArr(pixels_ind)) 'x' num2str(nPixelsArr(pixels_ind))]; ['dt=' num2str(delta_t) '\mus']});

% tau1 - mean
subplot(Ny,Nx,2);
for k = 1:size(Kf2_tau2,3)
    plot(rho_arr,mean(Kf2_tau1(:,:,k,pixels_ind,time_ind),1),'.-','DisplayName',['r.n.=' num2str(readNoise(k)) 'e']); hold on;
end
legend()
ylabel(sprintf('<K_f^2(\\tau=%g\\mus)>',tau1));
xlabel('\rho (<I_{ref}>/<I_{samp}>)');
title(['mean K_f^2 \tau1= ' num2str(tau1) '\mus']);

% tau2 - mean
subplot(Ny,Nx,3);
for k = 1:size(Kf2_tau2,3)
    plot(rho_arr,mean(Kf2_tau2(:,:,k,pixels_ind,time_ind),1),'.-','DisplayName',['r.n.=' num2str(readNoise(k)) 'e']); hold on;
end
legend();
ylabel(sprintf('<K_f^2(\\tau=%g\\mus)>',tau2));
xlabel('\rho (<I_{ref}>/<I_{samp}>)');
title(['mean K_f^2 \tau2= ' num2str(tau2) '\mus']);

% tau1 - std
subplot(Ny,Nx,2+Nx);
for k = 1:size(Kf2_tau2,3)
    plot(rho_arr,std(Kf2_tau1(:,:,k,pixels_ind,time_ind),0,1),'.-','DisplayName',['r.n.=' num2str(readNoise(k))]); hold on;
end
legend();
ylabel(sprintf('std(K_f^2(\\tau=%g\\mus))',tau1));
xlabel('\rho (<I_{ref}>/<I_{samp}>)');
title(['STD K_f^2 \tau1= ' num2str(tau1) '\mus']);

% tau2 - std
subplot(Ny,Nx,3+Nx);
for k = 1:size(Kf2_tau2,3)
    plot(rho_arr,std(Kf2_tau2(:,:,k,pixels_ind,time_ind),0,1),'.-','DisplayName',['r.n.=' num2str(readNoise(k))]); hold on;
end
legend();
ylabel(sprintf('std(K^2(\\tau=%g\\mus))',tau2));
xlabel('\rho (<I_{ref}>/<I_{samp}>)');
title(['STD K_f^2 \tau2= ' num2str(tau2) '\mus']);

for i=1:Nx*Ny
    subplot(Ny,Nx,i);
    grid on
end

if smallGraphFlag
    graphStr = 'CNRonly_';
else
    graphStr = 'CNRetc_';
end
savefig(fig1, [outFolder '\' graphStr 'VsReadNoise_N' num2str(Nconfig) ' ' strrep( char(datetime()) ,':','-') '.fig']);

%% Plot for diff expT
rn_ind = 3;
pixels_ind = 3;
expT_idx = [1:6,9,size(Kf2_tau2,5)];
fig2 = figure('Name',['tau Diff ;  ReadNoise=' num2str(readNoise(rn_ind)) 'e N=' num2str(Nconfig) ' Id=' num2str(Id)...
    ' Npixels=' num2str(nPixelsArr(pixels_ind)) 'x' num2str(nPixelsArr(pixels_ind)) ],'units','normalized','Position',[0.01 0.2 0.85 0.65]);
% CNR 

subplot(2,3,1);
for k = expT_idx
    plot(rho_arr,mean(Kf2_tau2(:,:,rn_ind,pixels_ind,k)-Kf2_tau1(:,:,rn_ind,pixels_ind,k),1)./std(Kf2_tau1(:,:,rn_ind,pixels_ind,k),0,1),'.-','DisplayName',[' expT=' num2str(timesToSave(k)*0.001) 'ms']);  hold on;
end
% ylabel(sprintf('<K_f^2(\\tau=%g\\mus) - K_f^2(\\tau=%g\\mus)> / std(K_f^2(\\tau=%g\\mus)))',tau1,tau2,tau1));
ylabel('<K_f^2(\tau_1) - K_f^2(\tau_2)> / std(K_f^2(\tau_1))');
xlabel('\rho (<I_{ref}>/<I_{samp}>)')
title(['CNR']);
legend();
grid on
set(gca,'YMinorGrid','on')
set(gca,'XMinorGrid','on')

% No Noise
if ~smallGraphFlag
    subplot(Ny,Nx,1+Nx);
else
    subplot(Ny,Nx,2);
end
for k = 1:size(Kf2_tau2,5)
    plot(rho_arr,mean(K2noNoise_tau2(:,:,pixels_ind,k)-K2noNoise_tau1(:,:,pixels_ind,k),1)./std(K2noNoise_tau1(:,:,pixels_ind,k),0,1),'.-','DisplayName',['expT=' num2str(timesToSave(k)*0.001) 'ms']); hold on
end
    % ylabel(sprintf('<K^2(\\tau=%g\\mus) - K^2(\\tau=%g\\mus)> / std(K^2(\\tau=%g\\mus)))',tau1,tau2,tau1));
legend();
ylabel('<K^2(\tau_1) - K^2(\tau_2)> / std(K^2(\tau_1))');
title('CNR No Noise');
set(gca,'YMinorGrid','on')

% text box with parameters
ylims = ylim; xlims = xlim;
txtObj = text(-xlims(end)/2,ylims(2)*1.1,{['readNoise=' num2str(readNoise(rn_ind)) '[e]']; ['Niter=' num2str(Nconfig)];[ 'Id=' num2str(Id) ' [ph/sp/\mus]'];...
    ['Npixels=' num2str(nPixelsArr(pixels_ind)) 'x' num2str(nPixelsArr(pixels_ind))]; ['dt=' num2str(delta_t) '[\mus]']});

% tau1 - mean
subplot(Ny,Nx,2);
for k = 1:size(Kf2_tau2,5)
    plot(rho_arr,mean(Kf2_tau1(:,:,rn_ind,pixels_ind,k),1),'.-','DisplayName',['expT=' num2str(timesToSave(k)*0.001) 'ms']); hold on;
end
legend()
ylabel(sprintf('<K^2(\\tau=%g\\mus)>',tau1));
xlabel('\rho (<I_{ref}>/<I_{samp}>)');
title(['mean K^2 \tau_1= ' num2str(tau1) '\mus']);

% tau2 - mean
subplot(Ny,Nx,3);
for k = 1:size(Kf2_tau2,5)
    plot(rho_arr,mean(Kf2_tau2(:,:,rn_ind,pixels_ind,k),1),'.-','DisplayName',['expT=' num2str(timesToSave(k)*0.001) 'ms']); hold on;
end
legend();
ylabel(sprintf('<K^2(\\tau=%g\\mus)>',tau2));
xlabel('\rho (<I_{ref}>/<I_{samp}>)');
title(['mean K^2 \tau_2= ' num2str(tau2) '\mus']);

% tau1 - std
subplot(Ny,Nx,2+Nx);
for k = 1:size(Kf2_tau2,5)
    plot(rho_arr,std(Kf2_tau1(:,:,rn_ind,pixels_ind,k),0,1),'.-','DisplayName',['expT=' num2str(timesToSave(k)*0.001) 'ms']); hold on;
end
legend();
ylabel(sprintf('std(K^2(\\tau=%g\\mus))',tau1));
xlabel('\rho (<I_{ref}>/<I_{samp}>)');
title(['STD K^2 \tau_1= ' num2str(tau1) '\mus']);

% tau2 - std
subplot(Ny,Nx,3+Nx);
for k = 1:size(Kf2_tau2,5)
    plot(rho_arr,std(Kf2_tau2(:,:,rn_ind,pixels_ind,k),0,1),'.-','DisplayName',['expT=' num2str(timesToSave(k)*0.001) 'ms']); hold on;
end
legend();
ylabel(sprintf('std(K^2(\\tau=%g\\mus))',tau2));
xlabel('\rho (<I_{ref}>/<I_{samp}>)');
title(['STD K^2 \tau_2= ' num2str(tau2) '\mus']);

for i=1:Nx*Ny
    subplot(Ny,Nx,i);
    grid on
end

savefig(fig2, [outFolder '\' graphStr 'VsExpT_N' num2str(Nconfig) ' ' strrep( char(datetime()) ,':','-') '.fig']);

%% Plot for diff nPixels

rn_ind = 3;
time_ind = 2;
dim_legend = 4;

fig3 = figure('Name',['tau Diff ;  ReadNoise=' num2str(readNoise(rn_ind)) 'e N=' num2str(Nconfig) ' Id=' num2str(Id)...
    ' expT=' num2str(timesToSave(time_ind)) 'ms readNoise=' num2str(readNoise) 'e'],'units','normalized','Position',[0.01 0.2 0.8 0.6]);
% CNR 
Nx = 3;
Ny = 2;
subplot(2,3,1);
for k = 1:size(Kf2_tau2,dim_legend)
    plot(rho_arr,mean(Kf2_tau2(:,:,rn_ind,k,time_ind)-Kf2_tau1(:,:,rn_ind,k,time_ind),1)./std(Kf2_tau1(:,:,rn_ind,k,time_ind),0,1),'.-','DisplayName',['nPixels=' num2str(nPixelsArr(k)) 'x' num2str(nPixelsArr(k))]);  hold on;
end
% ylabel(sprintf('<K_f^2(\\tau=%g\\mus) - K_f^2(\\tau=%g\\mus)> / std(K_f^2(\\tau=%g\\mus)))',tau1,tau2,tau1));
ylabel('<K_f^2(\tau_1) - K_f^2(\tau_2)> / std(K_f^2(\tau_1))');
xlabel('\rho (<I_{ref}>/<I_{samp}>)')
title(['CNR']);
legend('location','best');
set(gca,'YMinorGrid','on')

% No Noise
if ~smallGraphFlag
    subplot(Ny,Nx,1+Nx);
else
    subplot(Ny,Nx,2);
end
for k = 1:size(Kf2_tau2,dim_legend)
    plot(rho_arr,mean(K2noNoise_tau2(:,:,k,time_ind)-K2noNoise_tau1(:,:,k,time_ind),1)./std(K2noNoise_tau1(:,:,k,time_ind),0,1),'.-','DisplayName',['nPixels=' num2str(nPixelsArr(k)) 'x' num2str(nPixelsArr(k))]); hold on
end
    % ylabel(sprintf('<K^2(\\tau=%g\\mus) - K^2(\\tau=%g\\mus)> / std(K^2(\\tau=%g\\mus)))',tau1,tau2,tau1));
legend();
ylabel('<K^2(\tau_1) - K^2(\tau_2)> / std(K^2(\tau_1))');
xlabel('\rho (<I_{ref}>/<I_{samp}>)');
title('CNR No Noise');
set(gca,'YMinorGrid','on')

% text box with parameters
ylims = ylim; xlims = xlim;
text(-xlims(end)/2,ylims(2) * 1.1,{['readNoise=' num2str(readNoise(rn_ind)) '[e]']; ['Niter=' num2str(Nconfig)];[ 'Id=' num2str(Id) ' [ph/sp/\mus]'];...
    ['expT=' num2str(timesToSave(time_ind)*0.001) '[ms]']; ['dt=' num2str(delta_t) '[\mus]']});

% tau1 - mean
subplot(Ny,Nx,2);
for k = 1:size(Kf2_tau2,dim_legend)
    plot(rho_arr,mean(Kf2_tau1(:,:,rn_ind,k,time_ind),1),'.-','DisplayName',['nPixels=' num2str(nPixelsArr(k)) 'x' num2str(nPixelsArr(k))]); hold on;
end
legend()
ylabel(sprintf('<K_f^2(\\tau=%g\\mus)>',tau1));
xlabel('\rho (<I_{ref}>/<I_{samp}>)');
title(['mean  K_f^2 \tau_1= ' num2str(tau1) '\mus']);

% tau2 - mean
subplot(Ny,Nx,3);
for k = 1:size(Kf2_tau2,dim_legend)
    plot(rho_arr,mean(Kf2_tau2(:,:,rn_ind,k,time_ind),1),'.-','DisplayName',['nPixels=' num2str(nPixelsArr(k)) 'x' num2str(nPixelsArr(k))]); hold on;
end
legend();
ylabel(sprintf('<K_f^2(\\tau=%g\\mus)>',tau2));
xlabel('\rho (<I_{ref}>/<I_{samp}>)');
title(['mean  K_f^2 \tau_2= ' num2str(tau2) '\mus']);

% tau1 - std
subplot(Ny,Nx,2+Nx);
for k = 1:size(Kf2_tau2,dim_legend)
    plot(rho_arr,std(Kf2_tau1(:,:,rn_ind,k,time_ind),0,1),'.-','DisplayName',['nPixels=' num2str(nPixelsArr(k)) 'x' num2str(nPixelsArr(k))]); hold on;
end
legend();
ylabel(sprintf('std(K_f^2(\\tau=%g\\mus))',tau1));
xlabel('\rho (<I_{ref}>/<I_{samp}>)');
title(['STD K_f^2  \tau_1= ' num2str(tau1) '\mus']);

% tau2 - std
subplot(Ny,Nx,3+Nx);
for k = 1:size(Kf2_tau2,dim_legend)
    plot(rho_arr,std(Kf2_tau2(:,:,rn_ind,k,time_ind),0,1),'.-','DisplayName',['nPixels=' num2str(nPixelsArr(k)) 'x' num2str(nPixelsArr(k))]); hold on;
end
legend();
ylabel(sprintf('std(K_f^2(\\tau=%g\\mus))',tau2));
xlabel('\rho (<I_{ref}>/<I_{samp}>)');
title(['STD K_f^2  \tau_2= ' num2str(tau2) '\mus']);

for i=1:Nx*Ny
    subplot(Ny,Nx,i);
    grid on
end

savefig(fig3, [outFolder '\' graphStr 'VsNpixels_N' num2str(Nconfig) ' ' strrep( char(datetime()) ,':','-') '.fig']);
