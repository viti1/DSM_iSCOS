% function [snr, meanK2, stdK2] = DSM()
addpath(['.' filesep 'auxiliary'])
clear 
LoadModelDefaultParams;

% Redefine some of the parameters
BlackLevel = 600;
Nparticles = 5000 ;
% Npixels = 50;
% Nt = 16000;
% timesToSave = [ 50 100 500 ,  \Dקך1000 , 1500, 2000,2500 ,3000, 5000 , 8000, 10000, 13000, 16000];

Npixels = 100;
Nt = 3000;
timesToSave = [ 500 1000 1500 2000 3000];

% Npixels = 5;
% Nt = 30;
% timesToSave = [] ;% 500 , 1000 , 1500, 2000,2500 ,3000];

readNoise = [2.5,10,25,50] ; %2.5; % in e-
delta_t = 1;
flux = 0.1;
IperSpec = flux*delta_t; % photons/speckle/delta_t 

rho_arr = [0 0.02 0.05 0.1 0.25 0.5 0.75 1 2 3 4 10 15 20 30 40 50 60 70 80 100 130 160 200]; %0.05, 0.2, 1, 2, 5, 8, 10, 20, 30, 50]; % Iref/Isamp
tau1 = 10;
tau2 = 20;

if ispc
    Nconfig = 1; 
else
    num_workers_env = 2; %str2double(getenv('SLURM_CPUS_PER_TASK'));
    Nconfig = num_workers_env;
end

if Nconfig==1
	saveEsampFlag = true;
else
	saveEsampFlag = false;
end

%% Save Params
[~, hostname] = system('hostname'); hostname(end)=[];
scriptFolder = fileparts(mfilename('fullpath'));

if Nparticles~=5000
  prefix = ['Nparticles' num2str(Nparticles) '_'];
elseif Nt > 5000
   prefix = 'long_';
elseif Nt < 501
   prefix = 'short_'; 
else
    prefix = '';
end
saveDir = [scriptFolder filesep 'Data' filesep prefix 'TwoTau_dt' num2str(delta_t) 'us_Nt' num2str(Nt) '_Npixels' num2str(Npixels) '_' hostname '_' strrep(strrep(char(datetime),':','_'),' ','_') ];
if ~exist([scriptFolder filesep 'Data'],'dir'); mkdir([scriptFolder filesep 'Data']); end
if ~exist(saveDir,'dir'); mkdir(saveDir); end

fprintf('Nconfig=%d , Nparticles=%d , Npixels=%d , delta_t=%gus , Nt=%d (expT=%.3gms)\n',Nconfig,Nparticles,Npixels,delta_t,Nt,Nt*delta_t*0.001);
save([saveDir filesep 'Params.mat' ]);

%% Config Parallel Pool
plotGraphs = ispc;
if ~ispc
    cc = parcluster('local');
    cc.NumWorkers = num_workers_env; % encrease number of available cpus per job
    saveProfile(cc)
end

%% Loop
[~, hostname] = system('hostname'); hostname(end)=[];
scriptFolder = fileparts(mfilename('fullpath'));

[ Kf2_tau1, Kraw2_tau1, Kf2_tau2, Kraw2_tau2 ] = InitNaN([Nconfig,length(rho_arr),length(readNoise)]);       
[ K2noNoise_tau1, K2noNoise_tau2 ] = InitNaN([Nconfig,length(rho_arr)]);
tt = tic;
parfor iter= 1:Nconfig
    disp(['iter = ' num2str(iter)]);
    % Call function and unpack all 4 outputs
    [Kf2_1, Kraw2_1, K2noNoise_1 ] = GenerateEsampMap(tau1, rho_arr, G, BlackLevel,sSize,Npixels, sp, Nparticles, NsampPerSpeckle, xmax, ymax, zmax, IperSpec, Nt, QE, wave_number,delta_t,readNoise,saveDir,iter,timesToSave,saveEsampFlag);
    [Kf2_2, Kraw2_2, K2noNoise_2 ] = GenerateEsampMap(tau2 , rho_arr, G, BlackLevel,sSize, Npixels, sp, Nparticles, NsampPerSpeckle, xmax, ymax, zmax, IperSpec, Nt, QE, wave_number,delta_t,readNoise,saveDir,iter,timesToSave,saveEsampFlag);
    
    % Assign each output to a separate preallocated array (sliced by iter)
    Kf2_tau1(iter,:,:)       = Kf2_1;
    Kraw2_tau1(iter,:,:)     = Kraw2_1;
    K2noNoise_tau1(iter,:) = K2noNoise_1;
    
    Kf2_tau2(iter,:,:)       = Kf2_2;
    Kraw2_tau2(iter,:,:)     = Kraw2_2;
    K2noNoise_tau2(iter,:) = K2noNoise_2;
end
time_to_run_min = toc(tt)/60 % min

% Clear all parallel pool and cluster objects
delete(gcp('nocreate')); % Close parallel pool if it exists
clear parallel.cluster.Local % Clear the class from memory
clear cc

save([saveDir filesep 'Contrast_Nconfig' num2str(Nconfig) '_flux' num2str(flux)  '_Npixels' num2str(Npixels) '.mat' ],...
    'Kf2_tau1','Kf2_tau2','K2noNoise_tau1','K2noNoise_tau2','Nconfig','time_to_run_min');
if plotGraphs
%% Plot
fig1 = figure('Name',['tau Diff ;  Nt=' num2str(Nt) ' N=' num2str(Nconfig) ' flux=' num2str(flux)...
    ' Npixels=' num2str(Npixels) 'x' num2str(Npixels) ' readNoise=' num2str(readNoise) 'e'],'units','normalized','Position',[0.01 0.2 0.8 0.6]);
% CNR 
Nx = 3;
Ny = 2;
subplot(2,3,1);
for k = 1:size(Kf2_tau2,3)
    plot(rho_arr,mean(Kf2_tau2(:,:,k)-Kf2_tau1(:,:,k),1)./std(Kf2_tau1(:,:,k),0,1),'.-','DisplayName',['Kf^2 r.n.=' num2str(readNoise(k))]);  hold on;
end
% ylabel(sprintf('<Kf^2(\\tau=%g\\mus) - Kf^2(\\tau=%g\\mus)> / std(Kf^2(\\tau=%g\\mus)))',tau1,tau2,tau1));
ylabel('<Kf^2(\tau_1) - Kf^2(\tau_2)> / std(Kf^2(\tau_1))');
xlabel('\rho (<I_{ref}>/<I_{samp}>)')
title(['CNR']);

% No Noise
subplot(Ny,Nx,1+Nx);
plot(rho_arr,mean(K2noNoise_tau2-K2noNoise_tau1,1)./std(K2noNoise_tau1,0,1),'.-','DisplayName','K^2 No Noise');
ylims = ylim; xlims = xlim;
text(-xlims(end)/2,mean(ylims),{['expT=' num2str(Nt*delta_t)]; ['Niter=' num2str(Nconfig)];[ 'flux=' num2str(flux)];...
    ['Npixels=' num2str(Npixels) 'x' num2str(Npixels)]; ['dt=' num2str(delta_t)]});
% ylabel(sprintf('<K^2(\\tau=%g\\mus) - K^2(\\tau=%g\\mus)> / std(K^2(\\tau=%g\\mus)))',tau1,tau2,tau1));
legend();
ylabel('<K^2(\tau_1) - K^2(\tau_2)> / std(K^2(\tau_1))');
title('CNR No Noise');

% tau1 - mean
subplot(Ny,Nx,2);
for k = 1:size(Kf2_tau2,3)
    plot(rho_arr,mean(Kf2_tau1(:,:,k),1),'.-','DisplayName',['Kf^2 r.n.=' num2str(readNoise(k))]); hold on;
end
legend()
ylabel(sprintf('<K^2(\\tau=%g\\mus)>',tau1));
xlabel('\rho (<I_{ref}>/<I_{samp}>)');
title(['mean K^2 \tau1= ' num2str(tau1) '\mus']);

% tau2 - mean
subplot(Ny,Nx,3);
for k = 1:size(Kf2_tau2,3)
    plot(rho_arr,mean(Kf2_tau2(:,:,k),1),'.-','DisplayName',['Kf^2 r.n.=' num2str(readNoise(k))]); hold on;
end
legend();
ylabel(sprintf('<K^2(\\tau=%g\\mus)>',tau2));
xlabel('\rho (<I_{ref}>/<I_{samp}>)');
title(['mean K^2 \tau2= ' num2str(tau2) '\mus']);

% tau1 - std
subplot(Ny,Nx,2+Nx);
for k = 1:size(Kf2_tau2,3)
    plot(rho_arr,std(Kf2_tau1(:,:,k),0,1),'.-','DisplayName',['Kf^2 r.n.=' num2str(readNoise(k))]); hold on;
end
legend();
ylabel(sprintf('std(K^2(\\tau=%g\\mus))',tau1));
xlabel('\rho (<I_{ref}>/<I_{samp}>)');
title(['STD K^2 \tau1= ' num2str(tau1) '\mus']);

% tau2 - std
subplot(Ny,Nx,3+Nx);
for k = 1:size(Kf2_tau2,3)
    plot(rho_arr,std(Kf2_tau2(:,:,k),0,1),'.-','DisplayName',['Kf^2 r.n.=' num2str(readNoise(k))]); hold on;
end
legend();
ylabel(sprintf('std(K^2(\\tau=%g\\mus))',tau2));
xlabel('\rho (<I_{ref}>/<I_{samp}>)');
title(['STD K^2 \tau2= ' num2str(tau2) '\mus']);

%% Save
figName = [saveDir filesep 'Contrast_Nconfig' num2str(Nconfig) '_flux' num2str(flux)  '_Npixels' num2str(Npixels) '_readNoise' strrep(num2str(readNoise),'           ',';') 'e' ];
savefig(fig1,[figName '.fig' ]);
% print(fig1, [figName '.svg'], '-dsvg', '-vector');
end
