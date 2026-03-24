load(".\Graphs\TwoTau_dt1us_Nt3000_Npixels100\Id0.01_N240 21-Aug-2025.mat");
%%
pixels_ind = 2; %numel(nPixelsArr);
expT_ind = numel(timesToSave);
rn_ind = 4;

figure;  
for n=[50:50:200,240]; plot(rho_arr,std(Kf2_tau2(1:n,:,rn_ind,pixels_ind,expT_ind),0,1),'DisplayName',['N = ' num2str(n) '']);  hold on; end  
legend(); 
xlim([0 1]);
ylabel('<K_f^2(\tau_c)>');
xlabel('reference to sample arm ratio');
title('Influence of Number of iterations');
xlims = xlim; ylims=ylim;
text(xlims(2)*0.67,ylims(2)*0.5,sprintf('Flux=%g[ph/sp/\\mus]\nExp.Time=%gms\nReadNoise=%ge\nNpixels=%dx%d',Id,timesToSave(expT_ind)/1000,readNoise(rn_ind),nPixelsArr(pixels_ind),nPixelsArr(pixels_ind)),'EdgeColor', 'black');