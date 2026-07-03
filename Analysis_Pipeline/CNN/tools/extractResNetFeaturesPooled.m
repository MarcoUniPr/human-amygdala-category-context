function feat = extractResNetFeaturesPooled(imds, net, inputSize, layerName)

augimds = augmentedImageDatastore(inputSize(1:2), imds, ...
    'ColorPreprocessing','gray2rgb');

A = activations(net, augimds, layerName, ...
    'MiniBatchSize',16);

if ndims(A) == 2
    feat = A;
    return
end

nImages = size(A,4);

firstMap = A(:,:,:,1);
firstVec = squeeze(mean(mean(firstMap,1),2));
nFeat = numel(firstVec);

feat = zeros(nImages,nFeat);

for i = 1:nImages
    X = A(:,:,:,i);
    X = squeeze(mean(mean(X,1),2));
    feat(i,:) = X(:)';
end

end