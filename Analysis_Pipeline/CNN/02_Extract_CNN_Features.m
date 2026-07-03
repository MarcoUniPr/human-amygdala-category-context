% Extract ResNet early/mid/late features from:
%   1. Whole images
%   2. Object crops
%   3. Background-only images

clear all; 
clc; 
close all;

%% SETTINGS

objectBgRoot = fullfile(pwd, 'ObjectBackground_Full');

wholeDir = fullfile(objectBgRoot, 'WholeImage');
cropDir  = fullfile(objectBgRoot, 'ObjectCrop');
bgDir    = fullfile(objectBgRoot, 'BackgroundOnly');

outDir = fullfile(pwd, 'CNN_Features');

if ~exist(outDir,'dir')
    mkdir(outDir);
end

catOrder = {'airplane','apple','bear','bird', ...
            'car','chair','dog','elephant', ...
            'person','zebra'};

layersToExtract = { ...
    'activation_1_relu', ...  % early
    'activation_22_relu', ...  % mid
    'avg_pool'};               % late

layerLabels = {'early','mid','late'};

%% CREATE DATASTORES

imdsWhole = imageDatastore(wholeDir, ...
    'IncludeSubfolders',true, ...
    'LabelSource','foldernames');

imdsCrop = imageDatastore(cropDir, ...
    'IncludeSubfolders',true, ...
    'LabelSource','foldernames');

imdsBg = imageDatastore(bgDir, ...
    'IncludeSubfolders',true, ...
    'LabelSource','foldernames');

imdsWhole = reorderDatastoreByCat(imdsWhole, catOrder);
imdsCrop  = reorderDatastoreByCat(imdsCrop,  catOrder);
imdsBg    = reorderDatastoreByCat(imdsBg,    catOrder);

labelsWhole = imdsWhole.Labels;
labelsCrop  = imdsCrop.Labels;
labelsBg    = imdsBg.Labels;

disp(countEachLabel(imdsWhole));
disp(countEachLabel(imdsCrop));
disp(countEachLabel(imdsBg));

%% LOAD RESNET

fprintf('Loading ResNet50...\n');

net = resnet50;
inputSize = net.Layers(1).InputSize;

%% EXTRACT FEATURES

featWhole = struct;
featCrop  = struct;
featBg    = struct;

for l = 1:numel(layersToExtract)

    layerName = layersToExtract{l};
    layerTag  = layerLabels{l};

    fprintf('Extracting %s ResNet features from whole images: %s...\n', ...
        layerTag, layerName);

    featWhole.(layerTag) = extractResNetFeaturesPooled( ...
        imdsWhole, net, inputSize, layerName);

    fprintf('Extracting %s ResNet features from object crops: %s...\n', ...
        layerTag, layerName);

    featCrop.(layerTag) = extractResNetFeaturesPooled( ...
        imdsCrop, net, inputSize, layerName);

    fprintf('Extracting %s ResNet features from background-only images: %s...\n', ...
        layerTag, layerName);

    featBg.(layerTag) = extractResNetFeaturesPooled( ...
        imdsBg, net, inputSize, layerName);
end

%% SAVE

save(fullfile(outDir,'CNN_Features_EarlyMidLate.mat'), ...
    'featWhole','featCrop','featBg', ...
    'labelsWhole','labelsCrop','labelsBg', ...
    'catOrder','layersToExtract','layerLabels', ...
    '-v7.3');

fprintf('Done. CNN features saved in:\n%s\n', outDir);