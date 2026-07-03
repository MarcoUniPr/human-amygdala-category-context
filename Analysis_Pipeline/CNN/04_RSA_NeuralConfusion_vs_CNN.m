%% Compare neural confusion structure with CNN similarity matrices.

%% INPUT:
%   NeuralConfusionMatrix_for_RSA.mat
%   CNN_Similarity_EarlyMidLate.mat

clear; clc; close all;

%% IMAGES DIRECTORY

projectRoot = ...
'K:\Dataset_AnnaB\Dataset_info\Stimuli_COCO';

%% LOAD INPUTFILES 
neuralFile = ...
'K:\Dataset_AnnaB\COCO_Analysis\Decoding\AM\All\prova_decoding_risultati_2\Decoding_200ms_20ms\Confusion Matrix\NeuralConfusionMatrix_for_RSA.mat';

cnnFile = fullfile(projectRoot, ...
    'CNN_Representations', ...
    'CNN_Similarity_EarlyMidLate.mat');

outDir = fullfile(projectRoot, ...
    'RSA');

if ~exist(outDir,'dir')
    mkdir(outDir);
end

%% SETTINGS
nPerm = 10000;
rng(1);

%% LOAD DATA
assert(exist(neuralFile,'file')==2, ...
    'Neural file not found.');

assert(exist(cnnFile,'file')==2, ...
    'CNN similarity file not found.');

N = load(neuralFile);
C = load(cnnFile);

%% REQUIRED VARIABLES
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% CM_observed_sym is the symmetrized version of the observed confusion matrix,
%% preserving the original category order used for the CNN similarity matrices.
%% Symmetrization is required because the confusion matrix is not necessarily symmetric.

assert(isfield(N,'CM_observed_sym'), ...
    'Missing CM_observed_sym');

assert(isfield(C,'S'), ...
    'Missing S');

assert(isfield(C,'catOrder'), ...
    'Missing catOrder');

S_neural = N.CM_observed_sym;
S_visual = C.S;

catOrder = C.catOrder;

fprintf('\nCategory order:\n');
disp(catOrder')

%% BASIC CHECKS
%%%%%%%%%%%%%%%%%%%%%%%%%
nCat = size(S_neural,1);

assert(size(S_neural,1)==size(S_neural,2), ...
    'Neural matrix must be square.');

assert(nCat==numel(catOrder), ...
    'Category mismatch.');

mask = triu(true(nCat),1);

%% RSA SETTINGS
%%%%%%%%%%%%%%%%%%%%%%%%%%%

layers = {'early','mid','late'};
conditions = {'whole','crop','bg'};

%% RSA CORRELATIONS
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
rho = nan(numel(layers), numel(conditions));
p_param = nan(numel(layers), numel(conditions));

for l = 1:numel(layers)

    layer = layers{l};

    for c = 1:numel(conditions)

        cond = conditions{c};

        Svis = S_visual.(layer).(cond);

        [rho(l,c), p_param(l,c)] = corr( ...
            S_neural(mask), ...
            Svis(mask), ...
            'Type','Spearman', ...
            'Rows','complete');

    end
end

%% PERMUTATION TEST
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

rhoNull = nan(nPerm,numel(layers),numel(conditions));

for p = 1:nPerm

    permIdx = randperm(nCat);

    Sperm = S_neural(permIdx,permIdx);

    for l = 1:numel(layers)

        layer = layers{l};

        for c = 1:numel(conditions)

            cond = conditions{c};

            Svis = S_visual.(layer).(cond);

            rhoNull(p,l,c) = corr( ...
                Sperm(mask), ...
                Svis(mask), ...
                'Type','Spearman', ...
                'Rows','complete');
        end
    end
end

p_perm = nan(numel(layers), numel(conditions));

for l = 1:numel(layers)

    for c = 1:numel(conditions)

        p_perm(l,c) = ...
            (1 + sum(rhoNull(:,l,c) >= rho(l,c))) ...
            /(nPerm + 1);
    end
end

%% CREATE TABLES

T_rho = array2table(rho, ...
    'VariableNames',conditions, ...
    'RowNames',layers);

T_perm = array2table(p_perm, ...
    'VariableNames',conditions, ...
    'RowNames',layers);

disp(T_rho)
disp(T_perm)

RSA_Table = table;

RSA_Table.Layer = repelem(string(layers)',3);

RSA_Table.Condition = repmat( ...
    ["Whole";"ObjectCrop";"Background"], ...
    numel(layers),1);

RSA_Table.Rho = reshape(rho',[],1);
RSA_Table.PermutationP = reshape(p_perm',[],1);

disp(RSA_Table)

%% BARPLOT
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

figure('Color','w','Position',[300 300 900 600]);

b = bar(rho);

hold on

set(gca,...
    'XTickLabel',{'Early','Mid','Late'},...
    'FontSize',14,...
    'TickDir','out');

ylabel('Spearman \rho');

legend({'Whole image', ...
        'Object crop', ...
        'Background only'}, ...
        'Location','best', ...
        'Box','off');

title('RSA: Neural confusion vs CNN similarity');

grid on
box off

for l = 1:numel(layers)

    for c = 1:numel(conditions)

        starTxt = significanceStars(p_perm(l,c));

        if ~isempty(starTxt)

            x = b(c).XEndPoints(l);
            y = b(c).YEndPoints(l);

            text(x,...
                y+0.03,...
                starTxt,...
                'HorizontalAlignment','center',...
                'FontSize',16,...
                'FontWeight','bold');
        end
    end
end

exportgraphics(gcf,...
    fullfile(outDir,...
    'RSA_ResNet_whole_crop_background.png'),...
    'Resolution',300);
% PDF
exportgraphics(gcf,...
    fullfile(outDir,...
    'RSA_ResNet_whole_crop_background.pdf'),...
    'ContentType','vector');

% MATLAB FIGURE
savefig(gcf,...
    fullfile(outDir,...
    'RSA_ResNet_whole_crop_background.fig'));

%% SAVE OUTPUTS
save(fullfile(outDir,'RSA_results.mat'), ...
    'rho', ...
    'p_param', ...
    'p_perm', ...
    'rhoNull', ...
    'RSA_Table', ...
    'T_rho', ...
    'T_perm', ...
    'layers', ...
    'conditions', ...
    'catOrder');

writetable(RSA_Table, ...
    fullfile(outDir,'RSA_results.csv'));

writetable(T_rho, ...
    fullfile(outDir,'RSA_matrix_rho.csv'), ...
    'WriteRowNames',true);

writetable(T_perm, ...
    fullfile(outDir,'RSA_matrix_permutationP.csv'), ...
    'WriteRowNames',true);

fprintf('\nDone.\n');
fprintf('Results saved in:\n%s\n', outDir);