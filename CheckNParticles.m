addpath('..\..\SCOS\Code\SpeckleSizeFromSammy')

files = dir('.\Data\TwoTau_Nparticles*_dt1us_Nt300*');
nptcles = cellfun(@(x) sscanf(x,'TwoTau_Nparticles%f'), {files.name});
[nptcles,sort_ind] = sort(nptcles);
files = files(sort_ind);

for rho_i = [1,16,24]
    disp(rho_i)
    figure('Units','Normalized','Position', [0.1 0.1 0.5 0.7] ,'Name','Compare N particles');
    for k=1:numel(files)
        D = load(['.\Data\' files(k).name filesep 'Tau10Esamp_0001.mat']);
        
        param_file = dir(['.\Data\' files(k).name filesep 'Contrast*.mat']);
        if ~isempty(param_file)
            P = load(['.\Data\' files(k).name filesep param_file.name ]);
        else
            P.Nparticles = 50000;
        end
        ax = subplot(2,3,k);
        im = D.Iph_tosave{end}(:,:,rho_i);
        imagesc(im);
        speckle_size = Speckle_ACF_calc_dry(im(1:10,1:10));
        mean_im = mean(im,'all')
        raw_contrast = std(im,0,'all')/mean(im,'all');
        title({['Nparticles = ' num2str(P.Nparticles) '  \rho=' num2str(P.rho_arr(rho_i))], ...
            ['SpeckleSize=' num2str(speckle_size,3) '  RawContrast=' num2str(raw_contrast,3)]});
        SetAxisEqual();
        colorbar
    end
end