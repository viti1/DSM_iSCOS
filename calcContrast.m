function [K2raw, K2f] = calcContrast(IDU,G,readNoise,TheoreticalI)
  if nargin >= 4
      meanI = TheoreticalI; 
%       if abs(TheoreticalI-mean(IDU(:))) > 0.3
           %warning(['abs(TheoreticalI-mean(IDU(:))) = ' num2str(TheoreticalI-mean(IDU(:))) '> 0.3']);
%            fprintf('Size=%d: TheoryI = %g ; SimI = %g\n',size(IDU,1),TheoreticalI,mean(IDU(:)))
%       end
  else
      meanI = mean(IDU(:));
  end
  K2raw = ( std(IDU(:),[],1)./meanI )^2; % intrinsic signal contrast
  if exist('G','var') && ~isempty(G) && exist('readNoise','var') && ~isempty(readNoise)
      K2f = K2raw - G/meanI -((readNoise*G)^2+1/12)/meanI^2 ; % fixed contrast
  else
      K2f = NaN;
  end

