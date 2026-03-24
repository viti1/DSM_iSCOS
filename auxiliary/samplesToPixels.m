function result = samplesToPixels(A,NsampPerPixel)
        B = reshape(A, NsampPerPixel, size(A,1)/NsampPerPixel, NsampPerPixel, size(A,2)/NsampPerPixel);
        result = squeeze(sum(sum(B, 1), 3));
