clear
allSimDirs = dir('.\Data\TwoTau_dt2us_Nt1000_Npixels100*');

matrix_size = [10 25 50 100 150 200 250];
expTime = 1000;
K2noNoise_tau1 = []; Kf2_tau1 = []; K2noNoise_tau2 = []; Kf2_tau2=[];
Nconfig = 0;
for si = 1:numel(allSimDirs)
    simDir  = ['.\Data\' allSimDirs(si).name ];

    paramFile = dir([simDir '\Contrast_*_Id0.1_Npixels100_readNoise2.5;10;25;50e*.mat']);
    if isempty(paramFile); continue; end
    
    D = load([simDir filesep paramFile(1).name]);
    if si==1
        rho_arr = D.rho_arr;
        readNoise = D.readNoise;
        tau2 = D.tau2;
        tau1 = D.tau1;
        Nt = D.Nt;
        Npixels = D.Npixels;
        Id = D.Id;
        delta_t = D.delta_t;
    else
        if ~isequal(rho_arr,D.rho_arr); continue; end
        if ~isequal(readNoise,D.readNoise); continue; end
    end

    
    if isempty(D.K2noNoise_tau1) || isempty(D.K2noNoise_tau1)
        disp([ simDir 'K2noNoise_tau1 or tau2 is empty'] );
        continue;
    end
    K2noNoise_tau1 = vertcat( K2noNoise_tau1 , D.K2noNoise_tau1) ;
    K2noNoise_tau2 = vertcat( K2noNoise_tau2 , D.K2noNoise_tau2) ;
    Kf2_tau1 = vertcat(Kf2_tau1, D.Kf2_tau1 );
    Kf2_tau2 = vertcat(Kf2_tau2, D.Kf2_tau2 );
    Nconfig = Nconfig + D.Nconfig;
    % ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
end

if ~isequal(size(K2noNoise_tau1),size(K2noNoise_tau2)) 
    error('~isequal(size(K2noNoise_tau1),size(K2noNoise_tau2))');
end
%% ~~~~~~~~~~~~~~~~ Plot ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
fig1 = figure('Name',['tau Diff ;  Nt=' num2str(Nt) ' N=' num2str(Nconfig) ' Id=' num2str(Id)...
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
text(-xlims(end)/2,mean(ylims),{['expT=' num2str(Nt*delta_t)]; ['Niter=' num2str(Nconfig)];[ 'Id=' num2str(Id)];...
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

% %% Save
% savefig(fig1,[saveDir filesep 'Contrast_Nconfig' num2str(Nconfig) '_Id' num2str(Id)  '_Npixels' num2str(Npixels) '_readNoise' strrep(num2str(readNoise),'           ',';') 'e.fig' ]);
