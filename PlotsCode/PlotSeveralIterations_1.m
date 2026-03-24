dataFolder = '.\Data';

% paramsStr = 'Nt500_Nconfig30_Id0.1_Npixels35_readNoise20e';
% paramsStr = 'Nt500_Nconfig30_Id0.1_Npixels35_readNoise2.5e';
% paramsStr = 'Nt500_Nconfig50_Id0.1_Npixels25_readNoise20e';
paramsStr = 'Nt500_Nconfig50_Id0.1_Npixels25_readNoise20e'


mfiles = dir([dataFolder '\TwoTau_' paramsStr '*.mat']);

%% Load Data
D = cell(size(mfiles));
for fi = 1:numel(mfiles)
   D{fi} = load([dataFolder filesep mfiles(fi).name]);
end
tau1 = D{1}.tau1;
tau2 = D{1}.tau2;
%% Plot
fig1  = figure('name',['Repeatability: ',strrep(paramsStr,'_',' ')] ,'Units','Normalized','Position',[0 0.1 1 0.7]);
Nx= 5;
Ny= 2;
   % CNR 
   figure(fig1);
   subplot(2,5,1);
   for fi=1:numel(D)
       plot(D{fi}.rho_arr,mean(D{fi}.Kf2_tau2-D{fi}.Kf2_tau1,1)./std(D{fi}.Kf2_tau1,0,1),'.-'); hold on
   end
   ylabel(sprintf('<Kf^2(\\tau=%g\\mus) - Kf^2(\\tau=%g\\mus)> / std(Kf^2))',tau1,tau2));
   xlabel('\rho (<I_{ref}>/<I_{samp}>)')
   title(['CNR (without Iref subtraction)']);
   ylims = ylim; xlims = xlim;
   text(-2.2,mean(ylims),{['Nt=' num2str(D{1}.Nt)]; ['dt=' num2str(D{1}.delta_t) '\mus' ]; ['Niter=' num2str(D{1}.Nconfig)];[ 'Id=' num2str(D{1}.Id)];...
       ['Npixels=' num2str(D{1}.Npixels) 'x' num2str(D{1}.Npixels)];['readNoise=' num2str(D{1}.readNoise) 'e']});      

   subplot(2,5,1+Nx);
   for fi=1:numel(D)
       plot(D{fi}.rho_arr,mean(D{fi}.K2noNoise_tau2-D{fi}.K2noNoise_tau1,1)./std(D{fi}.K2noNoise_tau1,0,1),'.-'); hold on
   end
   ylabel(sprintf('<Kf^2(\\tau=%g\\mus) - Kf^2(\\tau=%g\\mus)> / std(Kf^2))',tau1,tau2));
   xlabel('\rho (<I_{ref}>/<I_{samp}>)')
   title(['No Noise - CNR (without Iref subtraction)']);

   % tau1 - mean
   subplot(2,5,2);
   for fi=1:numel(D)       
       plot(D{fi}.rho_arr,mean(D{fi}.Kf2_tau1,1),'.-'); hold on;
   end
   ylabel(sprintf('<K^2(\\tau=%g\\mus)>',tau1));
   xlabel('\rho (<I_{ref}>/<I_{samp}>)');
   title(['MEAN K^2(\tau= ' num2str(tau1) '\mus) ']);
   
   subplot(2,5,2+Nx);
   for fi=1:numel(D)
      plot(D{fi}.rho_arr,mean(D{fi}.K2noNoise_tau1,1),'.-'); hold on;
   end
   ylabel(sprintf('<K^2(\\tau=%g\\mus)>',tau1));
   xlabel('\rho (<I_{ref}>/<I_{samp}>)');
   title(['No Noise - MEAN K^2 \tau= ' num2str(tau1) '\mus) ']);
         
  
   
   % tau1 - std
   subplot(2,5,3);
   for fi=1:numel(D)       
       plot(D{fi}.rho_arr,std(D{fi}.Kf2_tau1,0,1),'.-'); hold on;
   end
   ylabel(sprintf('std(K^2(\\tau=%g\\mus))',tau1));
   xlabel('\rho (<I_{ref}>/<I_{samp}>)');
   title(['STD K^2(\tau= ' num2str(tau1) '\mus)']);
   
   subplot(2,5,3+Nx);
   for fi=1:numel(D)       
       plot(D{fi}.rho_arr,std(D{fi}.K2noNoise_tau1,0,1),'.-'); hold on;
   end
   ylabel(sprintf('std(K^2(\\tau=%g\\mus))',tau1));
   xlabel('\rho (<I_{ref}>/<I_{samp}>)');
   title(['No Noise STD K^2(\tau= ' num2str(tau1) '\mus)']);
   
   % tau2 - mean
   subplot(2,5,4);
   for fi=1:numel(D)       
       plot(D{fi}.rho_arr,mean(D{fi}.Kf2_tau2,1),'.-'); hold on;
   end
   ylabel(sprintf('<K^2(\\tau=%g\\mus)>',tau2));
   xlabel('\rho (<I_{ref}>/<I_{samp}>)');
   title(['MEAN K^2(\tau= ' num2str(tau2) '\mus) ']);
   
   subplot(2,5,4+Nx);
   for fi=1:numel(D)
      plot(D{fi}.rho_arr,mean(D{fi}.K2noNoise_tau2),'.-'); hold on;
   end
   ylabel(sprintf('<K^2(\\tau=%g\\mus)>',tau2));
   xlabel('\rho (<I_{ref}>/<I_{samp}>)');
   title(['No Noise - MEAN K^2 \tau= ' num2str(tau2) '\mus) ']);
         
  
   
   % tau1 - std
   subplot(2,5,5);
   for fi=1:numel(D)       
       plot(D{fi}.rho_arr,std(D{fi}.Kf2_tau2,0,1),'.-'); hold on;
   end
   ylabel(sprintf('std(K^2(\\tau=%g\\mus))',tau2));
   xlabel('\rho (<I_{ref}>/<I_{samp}>)');
   title(['STD K^2(\tau= ' num2str(tau2) '\mus)']);
   
   subplot(2,5,5+Nx);
   for fi=1:numel(D)       
       plot(D{fi}.rho_arr,std(D{fi}.K2noNoise_tau2,0,1),'.-'); hold on;
   end
   ylabel(sprintf('std(K^2(\\tau=%g\\mus))',tau2));
   xlabel('\rho (<I_{ref}>/<I_{samp}>)');
   title(['No Noise STD K^2(\tau= ' num2str(tau2) '\mus)']);

 %% 
fig2  = figure('name',['Repeatability  ', strrep(paramsStr,'_',' ')] ,'Units','Normalized','Position',[0.04 0.1 0.85 0.7]);
Nx= 3;
Ny= 2;
   % tau1 - mean
   subplot(Ny,Nx,1);
   for fi=1:numel(D)       
       errorbar(D{fi}.rho_arr,mean(D{fi}.Kf2_tau1,1),std(D{fi}.Kf2_tau1,0,1),'.-'); hold on;
   end
   ylabel(sprintf('<K^2(\\tau=%g\\mus)>',tau1));
   xlabel('\rho (<I_{ref}>/<I_{samp}>)');
   title(['MEAN K^2(\tau= ' num2str(tau1) '\mus) ']);
   ylims = ylim; xlims = xlim;
   text(-1.2,mean(ylims),{['Nt=' num2str(D{1}.Nt)]; ['dt=' num2str(D{1}.delta_t) '\mus' ]; ['Niter=' num2str(D{1}.Nconfig)];[ 'Id=' num2str(D{1}.Id)];...
       ['Npixels=' num2str(D{1}.Npixels) 'x' num2str(D{1}.Npixels)];['readNoise=' num2str(D{1}.readNoise) 'e']});      
   
   subplot(Ny,Nx,1+Nx);
   for fi=1:numel(D)
      errorbar(D{fi}.rho_arr,mean(D{fi}.K2noNoise_tau1,1),std(D{fi}.K2noNoise_tau1,0,1),'.-'); hold on;
   end
   ylabel(sprintf('<K^2(\\tau=%g\\mus)>',tau1));
   xlabel('\rho (<I_{ref}>/<I_{samp}>)');
   title(['No Noise - MEAN K^2 \tau= ' num2str(tau1) '\mus) ']);
   
   % tau2 - mean
   subplot(Ny,Nx,2);
   for fi=1:numel(D)       
       errorbar(D{fi}.rho_arr,mean(D{fi}.Kf2_tau2,1),std(D{fi}.Kf2_tau2,0,1),'.-'); hold on;
   end
   ylabel(sprintf('<K^2(\\tau=%g\\mus)>',tau2));
   xlabel('\rho (<I_{ref}>/<I_{samp}>)');
   title(['MEAN K^2(\tau= ' num2str(tau2) '\mus) ']);
   
   subplot(Ny,Nx,2+Nx);
   for fi=1:numel(D)
      errorbar(D{fi}.rho_arr,mean(D{fi}.K2noNoise_tau2,1),std(D{fi}.K2noNoise_tau2,0,1),'.-'); hold on;
   end
   ylabel(sprintf('<K^2(\\tau=%g\\mus)>',tau2));
   xlabel('\rho (<I_{ref}>/<I_{samp}>)');
   title(['No Noise - MEAN K^2 \tau= ' num2str(tau2) '\mus) ']);
         
     
     % tau1-tau2
   subplot(Ny,Nx,3);
   for fi=1:numel(D)       
       errorbar(D{fi}.rho_arr,mean(D{fi}.Kf2_tau2-D{fi}.Kf2_tau1,1),std(D{fi}.Kf2_tau1-D{fi}.Kf2_tau1,0,1),'.-'); hold on;
   end
   ylabel(sprintf('<K^2(\\tau=%g\\mus)>',tau1));
   xlabel('\rho (<I_{ref}>/<I_{samp}>)');
   title(['Diff : K^2(\tau= ' num2str(tau2) '\mus) - K^2(\tau= ' num2str(tau1) '\mus']);
   ylims = ylim; xlims = xlim;
 
   subplot(Ny,Nx,3+Nx);
   for fi=1:numel(D)
      errorbar(D{fi}.rho_arr,mean(D{fi}.K2noNoise_tau2-D{fi}.K2noNoise_tau1,1),std(D{fi}.K2noNoise_tau2-D{fi}.K2noNoise_tau1,0,1),'.-'); hold on;
   end
   ylabel(sprintf('<K^2(\\tau=%g\\mus)>',tau1));
   xlabel('\rho (<I_{ref}>/<I_{samp}>)');
   title(['No Noise - Diff : K^2(\tau= ' num2str(tau2) '\mus) - K^2(\tau= ' num2str(tau1) '\mus'] );
     
