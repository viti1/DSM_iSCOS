function [ Kraw2, Kf2 , K2noNoise , times]  = calcK2_perNpixels_perExpT(datafile,paramfile,readNoiseArr,nPixelsArr,flux)
%% [Kraw2 ,Kf2] : nan(rho_arr,readNoiseArr,nPixelsArr,timesToSave);  
%% Load
D = load(datafile);
if ischar(paramfile)
    P = load(paramfile);
else
    P = paramfile;
end
times = D.timesToSave;
NsampPerPixel = ceil(P.NsampPerSpeckle/P.sp);
% Nsamp = P.Npixels*NsampPerPixel; % total samples in um
% IperSamp = P.IperSpec/P.NsampPerSpeckle; %photons
analysisStart = tic;
if ~isfield(P,'flux') && isfield(P,'Id')
    P.flux = P.Id*4; % fix for a mistake that stems from SapmlesPerPixel was in 1D instead of 2D
end
if ~exist('flux','var')
    flux = P.flux;
end

%% Init
[Kraw2 ,Kf2 ] = InitNaN([numel(P.rho_arr),numel(readNoiseArr),numel(nPixelsArr),length(times)]);  
K2noNoise     = InitNaN([numel(P.rho_arr),numel(nPixelsArr),length(times)]);  
  
%%  Devide into pixels and add Noise  
for time_idx = 1:numel(times)
    SampleIDU = flux * times(time_idx) * P.QE * P.G / (P.sp)^2; %   flux[ph/sp/mus] * exposureTime[mus] * QE[e/ph] * G[DU/e] * [sp/pix]
    
    for ri = 1:length(P.rho_arr)
        % Integrate over Pixels
        Iph_pix = samplesToPixels(D.Iph_tosave{time_idx}(:,:,ri),NsampPerPixel);
        
        % correct for different photon flux from the original run
        Iph_pix = Iph_pix*flux/P.flux;  
        
        % convert from photons to electrons ( for reference arm - accoring to rho)
        Ie = Iph_pix * P.QE ; % sum over time in electrons

        Theory_IDU = SampleIDU*(1+P.rho_arr(ri)) ;
        %fprintf('rho = %g: <I> = %.3g ; Th1=%.3g \n' , P.rho_arr(ri),mean2(round( P.G * Ie )),Theory_IDU) ;
        Ie_with_shotNoise = poissrnd(Ie);
        randMat = randn(size(Ie));
        for rni = 1:numel(readNoiseArr)
            % add noise in electrons
            Ie_with_noise = Ie_with_shotNoise + readNoiseArr(rni)*randMat;

            % convert to Digital Units (DU) ( G[DU/e] ) % round of floor???
            IDU = round( P.G * Ie_with_noise + P.BlackLevel);  % bias -> to get all the statistics even if its <0
            if any(IDU(:) < 0) ; disp(['nnz(IDU < 0) = ' num2str(nnz(IDU < 0))]); end
            %if nnz(floor( G * Ie_with_noise) < 0) > 0 ; disp(['nnz(G * Ie_with_noise < 0) = ' num2str(nnz(G * Ie_with_noise < 0))]); end

            IDU(IDU < 0) = 0;
            IDU = IDU - P.BlackLevel;
    
%             fprintf('ReadNoise=%g : theory mean = %.3g; no noise mean = %.3g ; with noise mean = %.3g\n',readNoiseArr(rni),Theory_IDU,mean2(floor( P.G * Ie )),mean2(IDU));
            for pi = 1: numel(nPixelsArr)
                [ Kraw2(ri,rni,pi,time_idx),Kf2(ri,rni,pi,time_idx) ] = calcContrast( IDU(1:nPixelsArr(pi),1:nPixelsArr(pi)), P.G, readNoiseArr(rni),Theory_IDU );
            end
        end

        InoNoise_DU =   floor( P.G * Ie ) ;
        for pi = 1: numel(nPixelsArr)
            K2noNoise(ri,pi,time_idx) = calcContrast(InoNoise_DU(1:nPixelsArr(pi),1:nPixelsArr(pi)),[],[],Theory_IDU)  ;  
        end
    end % end loop over rho
end % end loop over times
timeAnalysis_min = toc(analysisStart)/60;
% fprintf('Time to calc for %dx%d pixels : %gh %.2gm \n' , P.Npixels, P.Npixels, floor(timeAnalysis_min/60), mod(timeAnalysis_min,60) );