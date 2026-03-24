function [ Kf2, Kraw2, K2noNoise ] = GenerateEsampMap(tauc,rho_arr,G,BlackLevel,sSize,Npixels,sp,Nparticles,NsampPerSpeckle,xmax,ymax,zmax,IperSpec,Nt,QE,wave_number,delta_t,readNoiseArr,saveDir,iter,timesToSave,saveEsampFlag)
% Input: 
%   tauc - decorrelation time
%   rho_arr - array with rho = Iref/Isamp
%
% Output:
%   Kf2   - Contrast square fixed (after noise subtraction), size: [numel(rho_arr) numel(readNoiseArr)]
%   Kraw2 - Contrast square raw   (before noise subtraction), size: [numel(rho_arr) numel(readNoiseArr)]
%   K2noNoise - Contrast of the image without adding camera noises to it

%% Check Input
if ~exist('saveEsampFlag','var')
    saveEsampFlag = false;
end
saveEachNtimesteps = 200;

%% Init output
Kraw2  = nan(numel(rho_arr),numel(readNoiseArr));
Kf2    = nan(numel(rho_arr),numel(readNoiseArr));
K2noNoise  = nan(numel(rho_arr),1);

startEsamp = tic;
%% Init Constants    
dpixel = sSize/sp; % camera pixel size in um
NsampPerPixel = ceil(NsampPerSpeckle/sp);
Nsamp = Npixels*NsampPerPixel; % total samples in um
IperSamp = IperSpec/(NsampPerSpeckle^2); %photons

% influence of tauc on random walk
D = 1/(tauc*wave_number^2); % Diffusion coefficient in um^2/us
dr = sqrt(2*D*delta_t); % random walk step length
    
% Camera Location
xcam = xmax/2; % center of camera in x in um
ycam = ymax/2; % center of camera in y in um
zcam = zmax*3; % position of camera in z in um

% Camera Pixel Coordinates
xx = xcam + ones(Nsamp,1) * ( (([1:Nsamp] - 0.5*Nsamp)*dpixel/NsampPerPixel ) );
yy = ycam + ( (([1:Nsamp]' - 0.5*Nsamp)*dpixel/NsampPerPixel ) ) * ones(1,Nsamp);

% Reference Arm 
Eref_norm = ones(Nsamp,Nsamp); % E reference normalized

% Initial Particle Position
xp = rand(Nparticles,1)*xmax;
yp = rand(Nparticles,1)*ymax;
zp = rand(Nparticles,1)*zmax;

% Init TimesToSave
if exist('saveDir','var') && ~isempty(saveDir)
    if exist('timesToSave','var')
        if any(timesToSave > Nt*delta_t)
            error('Maximum simulated time is %.2gus , could not save required times: %s',Nt*delta_t,num2str(timesToSave) );
        end
        if isempty(timesToSave) || timesToSave(end) ~= Nt*delta_t
            timesToSave(end+1) = Nt*delta_t;
        end
    else
        timesToSave = Nt*delta_t;
    end
    Iph_tosave = cell(1,numel(timesToSave));        
end

Iph = zeros(Nsamp,Nsamp,numel(rho_arr));
if saveEsampFlag
    Esamp = nan(Nsamp,Nsamp,Nt);
end
ti = 1;
tmpFileName = sprintf('%s%sTau%gTmp_%04d.mat', saveDir , filesep, tauc, iter);
for tt=1:Nt
    Esamp_curr = zeros(Nsamp,Nsamp);
    for nn=1:Nparticles
        r1 = sqrt( (xp(nn)-xx).^2 + (yp(nn)-yy).^2 + (zp(nn)-zcam).^2 ); % distance from every pixel of certain particle (2D matrix)
        Esamp_curr = Esamp_curr + exp(sqrt(-1)*wave_number*r1)./r1;        
    end
    if saveEsampFlag
        Esamp(:,:,tt) = Esamp_curr;
    end
    
    if tt==1
        meanIsamp = mean(Esamp_curr.*conj(Esamp_curr),'all');
        factor = IperSamp/meanIsamp;
    end
    for ri = 1:length(rho_arr)
        Etot_curr_rho = Esamp_curr*sqrt(factor) + sqrt(rho_arr(ri)*IperSamp)*Eref_norm; % total E field in ph per time step
        Iph(:,:,ri) = Iph(:,:,ri) + Etot_curr_rho.*conj(Etot_curr_rho);
    end

    if ti <= numel(timesToSave) && tt == round(timesToSave(ti)/delta_t)
        Iph_tosave{ti} = Iph; % saves photon matrix (samples,not pixels), for each rho 
        ti = ti+1;
    end
    
    % generate next particles location
    xp = xp + randn(Nparticles,1)*dr;
    yp = yp + randn(Nparticles,1)*dr;
    zp = zp + randn(Nparticles,1)*dr;
    
    xp = mod(xp,xmax);
    yp = mod(yp,xmax);
    zp = mod(zp,xmax);
    
    if mod(tt,saveEachNtimesteps) == 0
        if ~saveEsampFlag
            save(tmpFileName,'Iph','ti','Iph_tosave','xp','yp','zp','timesToSave','tt');
        else
            save(tmpFileName,'Iph','ti','Iph_tosave','xp','yp','zp','timesToSave','tt','Esamp');
        end
    end        
end

if ~saveEsampFlag
    save(sprintf('%s%sTau%gEsamp_%04d.mat', saveDir , filesep, tauc, iter),'Iph_tosave','timesToSave');
else
    save(sprintf('%s%sTau%gEsamp_%04d.mat', saveDir , filesep, tauc, iter),'Iph_tosave','timesToSave','Esamp');
end
delete(tmpFileName);
timeEsamp_min = round(toc(startEsamp)/60);
fprintf('Nparticles=%d , Npixels=%d , Nt=%d dt=%g : %.3g min \n',Nparticles,Npixels,Nt,delta_t, timeEsamp_min)
% fprintf('Time to simulated Esamp(rho) for %dx%d pixels : %.0gh %.0gm \n' ,Npixels, Npixels,floor(timeEsamp_min/60), mod(timeEsamp_min,60));

analysisStart = tic;
%%  Devide into pixels and add Noise    
for ri = 1:length(rho_arr)
    % Integrate over Pixels
    Iph_pix = zeros(Npixels,Npixels);
    for xp=NsampPerPixel:NsampPerPixel:Nsamp
        for yp=NsampPerPixel:NsampPerPixel:Nsamp
            Iph_pix(xp/NsampPerPixel,yp/NsampPerPixel)= sum(Iph_tosave{end}(xp-NsampPerPixel+1:xp,yp-NsampPerPixel+1:yp,ri),[1,2]);
        end
    end
   
    % convert from photons to electrons ( for reference arm - accoring to rho)
    Ie = reshape(Iph_pix,[Npixels*Npixels 1]) * QE ; % sum over time, electrons
        
    Ie_with_shotNoise = poissrnd(Ie);
    randMat = randn(size(Ie));
    for rni = 1:numel(readNoiseArr)
        % add noise in electrons
        Ie_with_noise = Ie_with_shotNoise + readNoiseArr(rni)*randMat;
        
        % convert to Digital Units (DU) ( G[DU/e] ) % round of floor???
        IDU = floor( G * (Ie_with_noise + BlackLevel));  % B-bias in electrons -> to get all the statistics even if its <0
        if any(IDU(:) < 0) ; disp(['nnz(IDU < 0) = ' num2str(nnz(IDU < 0))]); end
        %if nnz(floor( G * Ie_with_noise) < 0) > 0 ; disp(['nnz(G * Ie_with_noise < 0) = ' num2str(nnz(G * Ie_with_noise < 0))]); end
        
        IDU(IDU < 0) = 0;
        IDU = IDU - BlackLevel*G;
        
        [ Kraw2(ri,rni),Kf2(ri,rni) ] = calcContrast(IDU,G,readNoiseArr(rni));
    end
    
    InoNoise_DU =   floor( G * Ie ) ;
    K2noNoise(ri) = calcContrast(InoNoise_DU)  ;    
end % end loop over rho
% timeAnalysis_min = toc(analysisStart)/60;
% fprintf('Time to analyze for %dx%d pixels : %d h %.2g m \n' , Npixels, Npixels, floor(timeAnalysis_min/60), mod(timeAnalysis_min,60) );

end