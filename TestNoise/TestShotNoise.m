%% Kf
load(".\Graphs\TwoTau_dt1us_Nt3000_Npixels100_\ThI_round_flux0.4_N240 14-Mar-2026 20-47-38.mat");
pixels_ind = numel(nPixelsArr);
expT_ind = numel(timesToSave);
Ksim1 = K2noNoise_tau1(:,:,pixels_ind,expT_ind);
Ksim2 = K2noNoise_tau2(:,:,pixels_ind,expT_ind);
%%
figure;
sigma_Kf_func = @(K2) K2.*sqrt(2*(1+2*K2)) ;
plot(std(Ksim1,0,1),sigma_Kf_func(mean(Ksim1,1)),'.-'); hold on;

%% Calc s/p and Pdf
username = getenv('USERNAME');
addpath(['C:\Users\' username '\OneDrive - Bar-Ilan University - Students\PhD Research\SCOS\Code\SpeckleSizeFromSammy']);

pcname = getenv('COMPUTERNAME');
if isequal(pcname,'COM198765')
    dataDir = ['C:\Users\' username '\OneDrive - Bar Ilan University\DSM_Sim_Data'];
else
    dataDir = 'D:\Vika\OneDrive - Bar Ilan University\DSM_Sim_Data';
end

currTest = 'TwoTau_dt1us_Nt3000_Npixels100_';
allSimDirs = dir([ dataDir filesep 'TwoTau_dt1us_Nt3000_Npixels100_dml02.local.biu.ac.il_13-Jul-2025_16_55_*']); %dir([ dataDir filesep currTest '*' ]);
k1=1; k2=1;
frames1 = nan(100,100,240);
frames2 = nan(100,100,240);

for si = 1:numel(allSimDirs)
    disp(si)
    simDir  = [dataDir filesep allSimDirs(si).name ];
    disp(allSimDirs(si).name);
    
    paramFile = dir([simDir filesep 'Params.mat']);
    if isempty(paramFile)
        paramFile = dir([simDir filesep 'Contrast_*.mat']);
        if isempty(paramFile)
            disp(['No Contrast_*.mat file']);
            continue; 
        end
    end 
    P = load([simDir filesep paramFile(1).name]);
    NsampPerPixel = ceil(P.NsampPerSpeckle/P.sp);
    if ~exist('rho_arr','var') % it's the first folder with data
        rho_arr = P.rho_arr;
%         readNoise = P.readNoise;
        tau2 = P.tau2;
        tau1 = P.tau1;
        Nt = P.Nt;
        Npixels = P.Npixels;
        delta_t = P.delta_t;
        timesToSave = P.timesToSave;
        if timesToSave(end) < Nt*delta_t
            timesToSave(end+1) = Nt*delta_t; %#ok<SAGROW>
        end
    else
        if ~isequal(rho_arr,P.rho_arr); continue; end
%         if ~isequal(readNoise,P.readNoise); continue; end
    end

    files1 = dir([simDir filesep 'Tau10Esamp*.mat']);
    files2 = dir([simDir filesep 'Tau20Esamp*.mat']);
    nFiles = min(numel(files1),numel(files2));
    
    for file_idx = 1:nFiles
        D = load([simDir filesep files1(file_idx).name]);
        frames1(:,:,k1) = samplesToPixels(D.Iph_tosave{end}(:,:,1),NsampPerPixel);
        k1 = k1+1;
    end
        
    for file_idx = 1:nFiles
        D = load([simDir filesep files2(file_idx).name]);
        frames2(:,:,k2) = samplesToPixels(D.Iph_tosave{end}(:,:,1),NsampPerPixel);
        k2 = k2+1;
    end
end

frames1(:,:,k1:end) = [];
frames2(:,:,k2:end) = [];

frames1 = frames1 * P.QE  ;
frames2 = frames2 * P.QE  ;
%%
sSize = 1.724; % speckle size in um   : originally - we expect to get the same value
sp=2; % s/p = speckle size/pixel size
NsampPerSpeckle = 4;
NsampPerPixel = ceil(NsampPerSpeckle/sp);
dpixel = sSize/sp;
dSample = dpixel / NsampPerPixel;
sSize1 = Speckle_ACF_calc_dry(frames1) * dpixel  % =  1.6376 um
sSize2 = Speckle_ACF_calc_dry(frames2) * dpixel  % =  1.6361 um -> s/p= 1.9

%%
% load('Frames3ms.mat')
% load(".\Graphs\TwoTau_dt1us_Nt3000_Npixels100_\ThI_round_flux0.4_N240 14-Mar-2026 20-47-38.mat");
%%
P.flux = 0.4; 
% P.QE = 0.3;
% P.G = 0.5;
% P.sp = 2;
SampleIDU = P.flux * timesToSave(end) * P.QE * P.G / (P.sp)^2 ;
Theory_IDU_arr = SampleIDU*(1.+rho_arr) ;

%%

 
[pdf,edges] = histcounts(frames1(:),200);
pdf = pdf/sum(pdf);
x = edges(1:end-1) + diff(edges(1:2))/2; x = x';

gauss = normpdf(x, mean(frames1,'all'), std(frames1,0,'all'));
gauss = gauss/sum(gauss);
figure;
plot(x,pdf,'.','DisplayName','data'); hold on
plot(x,gauss,'-r','DisplayName','gaussian with the same std and mean')
title('Intensity distribution from simulation')
legend()
xlabel('pixel value'); ylabel('PDF')
%%
figure;
f = fit(x, pdf', 'gauss1')
plot(f, x, pdf);
xlabel('pixel value'); ylabel('PDF')
legend('Data', 'Gaussian Fit');
% text()
title('Intensity distribution from simulation')

%%
K2_theory = @(x,rho_s,bet)  bet*( rho_s.^2 .* (exp(-2*x) - 1 + 2*x) ./ (2 * x^2) + 4 * rho_s .* (1 - rho_s) .* (exp(-x) - 1 + x) ./ (x.^2)  );

%%
frames2 = frames2 * P.QE ;
figure; 
[pdf,edges] = histcounts(frames2(:),200);
pdf = pdf/sum(pdf);
x = edges(1:end-1) + diff(edges(1:2))/2; x = x';
% plot(edges(1:end-1),pdf,'.');
f = fit(x, pdf', 'gauss1')

plot(f, x, pdf);
xlabel(['pixel value [photons] Flux=' num2str(P.flux) '[ph/sp/\mus]']); ylabel('PDF')
legend('Data', 'Gaussian Fit');

Ie = P.flux * timesToSave(end) * P.QE / (P.sp)^2;   
stdTh = sqrt( K2_theory(Texp/tau2,1,1)) * Ie
%%
skewness1a = 3*( mean(frames1(:)) - median(frames1(:)) )/std(frames1(:) );
skewness1b = ( mean(frames1(:)) - mode(frames1(:)) )/std(frames1(:));

skewness2a = 3*( mean(frames2(:)) - median(frames2(:)) )/std(frames2(:) );
skewness2b = ( mean(frames2(:)) - mode(frames2(:)) )/std(frames2(:));
%%
% 1. Generate shot noise from frames
nFrames = size(frames1,3);
meanKs2VsNpix1 = nan(1,numel(NpixelsArr));
stdKs2VsNpix1 = nan(1,numel(NpixelsArr));
for n = 1:numel(NpixelsArr)
    Ks2 = nan(1,nFrames);
    for i = 1:nFrames
        nValues = frames2_05ms(1:NpixelsArr(n),1:NpixelsArr(n),i) ;         
        Ks2(i) = var( poissrnd(nValues(:)) - nValues(:) ) / Ie^2;
    end
    stdKs2VsNpix1(n) = std(Ks2);
    meanKs2VsNpix1(n) = mean(Ks2);
end

figSN = figure('name','Shot Noise Model');
plot(1./NpixelsArr, stdKs2VsNpix1./meanKs2VsNpix1,'*r','DisplayName','Frames from Sim \tau_c=20\mus'); hold on;
ylabel('$\sigma(Ks^2)/K_s^2$','interpreter','latex')
xlabel('1/nPixels')
%%
% 2. Generate shot noise according to a gaussian with sigma as the theory sigma
nFrames = 500;
tau_c = 10; %\mus
Texp = 3000;
Ie = P.flux * Texp * P.QE / (P.sp)^2;   
stdTh1 = sqrt( K2_theory(Texp/tau_c,1,1)) * Ie;


Ks2 = nan(numel(NpixelsArr),nFrames);
for i = 1:nFrames
    nValues = randn(NpixelsArr(1)^2,1)*stdTh1 + Ie;
    noiseValues = poissrnd(nValues) - nValues;
    for n = 1:numel(NpixelsArr)
        Ks2(n,i) = var( noiseValues(1:NpixelsArr(n)^2) ) / Ie^2;
    end
end
stdKs2VsNpix2 = std(Ks2,0,2);
meanKs2VsNpix2 = mean(Ks2,2);

% Fit and Plot
figure;
plot(1./NpixelsArr, stdKs2VsNpix2./meanKs2VsNpix2,'sb','DisplayName',['Normal Distribution ' num2str(nFrames) ' frames']); hold on;
pp = polyfit(1./NpixelsArr,stdKs2VsNpix2./meanKs2VsNpix2,1);
plot(0:0.01:0.2,polyval(pp,0:0.01:0.2),'--k','DisplayName',sprintf('y=%.4gx+%.4g',pp(1),pp(2)));
%%
% 3. Generate shot noise according to a exponent with sigma as the theory sigma
nFrames = 300;
tau_c = 10; %\mus
Texp = 3000;
Ie = P.flux * Texp * P.QE / (P.sp)^2;   
stdTh1 = sqrt( K2_theory(Texp/tau_c,1,1)) * Ie;


Ks2_3 = nan(numel(NpixelsArr),nFrames);
for i = 1:nFrames
    nValues = exprnd(stdTh1, [NpixelsArr(1)^2,1]);
    noiseValues = poissrnd(nValues) - nValues;
    for n = 1:numel(NpixelsArr)
        Ks2_3(n,i) = var( noiseValues(1:NpixelsArr(n)^2) ) / Ie^2;
    end
end
stdKs2VsNpix3 = std(Ks2_3,0,2);
meanKs2VsNpix3 = mean(Ks2_3,2);

figure;
plot(1./NpixelsArr, stdKs2VsNpix3./meanKs2VsNpix3,'dc','MarkerFaceColor','c','DisplayName',['Exponent Distribution \mu =' num2str(stdTh1)]); hold on;
pp = polyfit(1./NpixelsArr,stdKs2VsNpix3./meanKs2VsNpix3,1);
hold on;
xlims = xlim; ylims=ylim;
plot(0:0.01:0.2,polyval(pp,0:0.01:0.2),'--k','DisplayName',sprintf('y=%.4gx+%.4g',pp(1),pp(2)));
legend()

