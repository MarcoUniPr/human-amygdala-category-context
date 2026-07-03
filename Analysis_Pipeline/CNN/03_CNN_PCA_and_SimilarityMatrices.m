%% Input: CNN_Features/CNN_Features_EarlyMidLate.mat
%% Output:
%       CNN_Similarity_EarlyMidLate.mat
%       PCA_*.png
%       Similarity_*.png

clear all; 
clc; 
close all;

%% PATHS

featureFile = fullfile(pwd, ...
    'CNN_Features', ...
    'CNN_Features_EarlyMidLate.mat');

outDir = fullfile(pwd, ...
    'CNN_Representations');

if ~exist(outDir,'dir')
    mkdir(outDir);
end

%% LOAD FEATURES

load(featureFile, ...
    'featWhole','featCrop','featBg', ...
    'labelsWhole','labelsCrop','labelsBg', ...
    'catOrder','layerLabels');

%% ORGANIZE DATA
features = struct;
features.whole = featWhole;
features.crop  = featCrop;
features.bg    = featBg;

labels = struct;
labels.whole = labelsWhole;
labels.crop  = labelsCrop;
labels.bg    = labelsBg;

conditions = {'whole','crop','bg'};

conditionNames = { ...
    'Whole image', ...
    'Object crop', ...
    'Background only'};

%% SIMILARITY MATRICES
S = struct;

for l = 1:numel(layerLabels)

    layerTag = layerLabels{l};

    fprintf('\nProcessing layer: %s\n', layerTag);

    for c = 1:numel(conditions)

        cond = conditions{c};

        X = features.(cond).(layerTag);
        Y = labels.(cond);

        %% Similarity matrix

        S.(layerTag).(cond) = ...
            categorySimilarity(X, Y, catOrder);

        %% Similarity plot

        plotSimilarityMatrixRaw( ...
            S.(layerTag).(cond), ...
            catOrder, ...
            sprintf('%s CNN similarity - %s', ...
            upper(layerTag), conditionNames{c}), ...
            fullfile(outDir, ...
            sprintf('Similarity_%s_%s.png', ...
            layerTag, cond)));

        %% PCA plot

        plotAllImagesPCA( ...
            X, ...
            Y, ...
            catOrder, ...
            sprintf('PCA - %s CNN - %s', ...
            upper(layerTag), conditionNames{c}), ...
            fullfile(outDir, ...
            sprintf('PCA_%s_%s.png', ...
            layerTag, cond)));
    end
end

%% SAVE
save(fullfile(outDir, ...
    'CNN_Similarity_EarlyMidLate.mat'), ...
    'S', ...
    'catOrder', ...
    'layerLabels', ...
    'conditions', ...
    '-v7.3');

fprintf('\nDone.\n');
fprintf('Results saved in:\n%s\n', outDir);