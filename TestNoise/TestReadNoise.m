clear
%% Read Noise
NpixelsArr = [ 100 75 60 50:-10:20 17 15 12 10 9:-1:5 ];
readNoiseSigma = 2.5;
Niter = 1000;

% STD(Kr^2)/Kr^2 = std(var(Ir))/mean(var(Ir));

std_varIr = nan(numel(NpixelsArr),1);
mean_varIr = nan(numel(NpixelsArr),1);
for n=1:numel(NpixelsArr)
    varIr = nan(1,Niter);
    for k=1:Niter       
        varIr(k) = var(normrnd(0,readNoiseSigma,[NpixelsArr(n)^2 1]));
    end
    std_varIr(n) = std(varIr);
    mean_varIr(n) = mean(varIr);
end
%
figure('name',['Read Noise ' num2str(readNoiseSigma) 'e']);
plot(1./NpixelsArr,std_varIr./mean_varIr,'sm','DisplayName',sprintf('readNoise=%g DU',readNoiseSigma));
xlabel('1/w');
ylabel('$\sigma(K_r^2)/K_r^2$','interpreter','latex')
grid on

set(gca,'FontSize',13);
pp = polyfit(1./NpixelsArr,std_varIr./mean_varIr,1);
hold on;
plot(0:0.01:0.2,polyval(pp,0:0.01:0.2),'--k','LineWidth',1,'DisplayName','fit');

% text(0.1,0.25,);
if pp(2)>0 ; sign='+'; else; sign=''; end
lg = legend(sprintf('readNoise=%g DU',readNoiseSigma),sprintf('fit: y=%.4gx%s%.3g',pp(1),sign,pp(2)),'location','northwest');
