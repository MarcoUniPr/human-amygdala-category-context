%% Generalized co-selectivity analysis
% Xred: nNeurons x nCategories
% values:
%   +1 = positive selectivity
%   -1 = negative selectivity
%    0 = not selective

clear; clc; close all;

%% This analysis requires a file containing the results of the
%% repeated-measures ANOVA followed by Fisher's LSD post hoc tests.
%% The file is generated from the Xred matrix and reports the
%% category-selectivity profile of each neuron.

%% =========================
%% LOAD DATA
load("Selective_Stable_Sign.mat");   % must contain Xred

[nNeurons,nCat] = size(Xred);

catNames = {'Airplane','Apple','Bear','Bird','Car', ...
            'Chair','Dog','Elephant','Person','Zebra'};

assert(nCat == numel(catNames), ...
    'Number of columns in Xred does not match catNames.');

outRoot = fullfile(pwd,'CoSelectivity_Results_stabili_new');

if ~exist(outRoot,'dir')
    mkdir(outRoot);
end

%% DEFINE GROUPING SCHEMES %%%%
schemes = struct([]);

%% Wild vs Domestic/Human

schemes(1).name = 'Wild_vs_DomesticHuman';

schemes(1).groupNames = {'Wild','DomesticHuman'};

schemes(1).groups = { ...
    [3 4 8 10], ...      % Bear Bird Elephant Zebra
    [5 6 7 9]};          % Car Chair Dog Person

% ordine della heatmap
schemes(1).plotOrder = [9 6 7 5 3 8 4 10];
% Person Chair Dog Car | Bear Elephant Bird Zebra

schemes(1).groupBreak = 4.5;

% Wild vs Domestic/Human display 2x2
schemes(1).displayOrder = [2 1];  
% visualizza: DomesticHuman, Wild


%% Animate vs Inanimate
schemes(2).name = 'Animate_vs_Inanimate';

schemes(2).groupNames = {'Animate','Inanimate'};

schemes(2).groups = { ...
    [3 4 7 8 9 10], ...
    [1 2 5 6]};

schemes(2).plotOrder = [1 2 5 6 9 7 3 8 4 10];
% Airplane Apple Car Chair | Person Dog Bear Elephant Bird Zebra

schemes(2).groupBreak = 4.5;

% Animate vs Inanimate
schemes(2).displayOrder = [2 1];  
% visualize: Inanimate, Animate

%% Animals vs NonAnimals

schemes(3).name = 'Animals_vs_NonAnimals';

schemes(3).groupNames = {'Animals','NonAnimals'};

schemes(3).groups = { ...
    [3 4 7 8 10], ...
    [1 2 5 6 9]};

schemes(3).plotOrder = [1 2 5 6 9 3 8 4 7 10];
% Airplane Apple Car Chair Person | Bear Elephant Bird Dog Zebra

schemes(3).groupBreak = 5.5;

% Animals vs NonAnimals
schemes(3).displayOrder = [2 1];  
% visualizza: NonAnimals, Animals

%% CATEGORY-PAIR CO-SELECTIVITY MATRICES

[percPos, percNeg, percOpp, countPos, countNeg, countOpp, denom] = ...
    computePairwiseCoSelectivity(Xred);

% save(fullfile(outRoot,'Pairwise_CoSelectivity_AllCategories.mat'), ...
%     'percPos','percNeg','percOpp', ...
%     'countPos','countNeg','countOpp','denom', ...
%     'catNames');
% 
% plotThreeMatrices(percPos, percNeg, percOpp, catNames, ...
%     'All categories', ...
%     fullfile(outRoot,'CoSelectivity_10x10_AllCategories'));

%% RUN GROUPING SCHEMES
allResults = struct([]);

for s = 1:numel(schemes)

    scheme = schemes(s);

    outDir = fullfile(outRoot,scheme.name);

    if ~exist(outDir,'dir')
        mkdir(outDir);
    end

    fprintf('\n=====================================\n');
    fprintf('Scheme: %s\n', scheme.name);
    fprintf('=====================================\n');

    g1 = scheme.groups{1};
    g2 = scheme.groups{2};

    g1Name = scheme.groupNames{1};
    g2Name = scheme.groupNames{2};

    fprintf('%s: %s\n', g1Name, strjoin(catNames(g1),', '));
    fprintf('%s: %s\n', g2Name, strjoin(catNames(g2),', '));

    [counts, rowLabels] = computeGroupCounts(Xred, g1, g2, g1Name, g2Name);

    T_counts = array2table(counts, ...
        'VariableNames',{'CoPos','CoNeg','Opposite'}, ...
        'RowNames',rowLabels);

    disp('Raw counts: rows = group pair, columns = Co-pos / Co-neg / Opp');
    disp(T_counts);

    %% CHI-SQUARE TEST
    rowSums = sum(counts,2);
    colSums = sum(counts,1);
    N = sum(rowSums);

    expected = rowSums * colSums / N;

    chi2stat = sum((counts - expected).^2 ./ expected,'all');
    df = (size(counts,1)-1) * (size(counts,2)-1);
    pval = 1 - chi2cdf(chi2stat,df);

    fprintf('Chi-square: stat = %.3f, df = %d, p = %.5f\n', ...
        chi2stat, df, pval);

    T_expected = array2table(expected, ...
        'VariableNames',{'CoPos','CoNeg','Opposite'}, ...
        'RowNames',rowLabels);

    writetable(T_counts, ...
        fullfile(outDir,'GroupCounts_raw.csv'), ...
        'WriteRowNames',true);

    writetable(T_expected, ...
        fullfile(outDir,'GroupCounts_expected.csv'), ...
        'WriteRowNames',true);

    save(fullfile(outDir,'GroupCounts_statistics.mat'), ...
        'counts','expected','chi2stat','df','pval', ...
        'rowLabels','scheme','catNames');

    %% RANDOM PARTITION CONTROL
    % only for Wild_vs_DomesticHuman with permutation for chi-square
    
    if strcmp(scheme.name,'Wild_vs_DomesticHuman')
    
        nPerm = 10000;
        rng(1);
    
        coreCats = [3 4 5 6 7 8 9 10];  % exclude Airplane, Apple
    
        chi2_random = nan(nPerm,1);
    
        for rp = 1:nPerm
    
            permCats = coreCats(randperm(numel(coreCats)));
    
            randG1 = permCats(1:4);
            randG2 = permCats(5:8);
    
            [countsRand, ~] = computeGroupCounts( ...
                Xred, randG1, randG2, ...
                'RandomA','RandomB');
    
            rowSumsRand = sum(countsRand,2);
            colSumsRand = sum(countsRand,1);
            NRand = sum(rowSumsRand);
    
            expectedRand = rowSumsRand * colSumsRand / NRand;
    
            chi2_random(rp) = sum( ...
                (countsRand - expectedRand).^2 ./ expectedRand, ...
                'all');
        end
    
        p_perm_random = ...
            (1 + sum(chi2_random >= chi2stat)) / (nPerm + 1);
    
        fprintf('Random partition control: p = %.5f\n', p_perm_random);
    
        figure('Color','w','Position',[300 300 600 450]);
    
        histogram(chi2_random,20);
        hold on;
    
        xline(chi2stat,'r','LineWidth',3);
    
        xlabel('\chi^2 from random 4-vs-4 partitions');
        ylabel('Count');
    
        title(sprintf('Random partition control | real p = %.5f', ...
            p_perm_random), ...
            'Interpreter','none');
    
        box off;
        grid on;
    
        saveFigureAllFormats(gcf, ...
            fullfile(outDir,'RandomPartition_WildDomestic_chi2'));
    
        save(fullfile(outDir,'RandomPartition_WildDomestic.mat'), ...
            'chi2_random','chi2stat','p_perm_random', ...
            'nPerm','coreCats','scheme');
    end

    %% STACKED BAR: RAW COUNTS

    figure('Color','w','Position',[300 300 750 500]);

    bar(counts,'stacked');

    set(gca, ...
        'XTickLabel',rowLabels, ...
        'FontSize',12, ...
        'TickDir','out');

    ylabel('Co-selective occurrences');

    legend({'Co-positive','Co-negative','Opposite'}, ...
        'Location','northoutside', ...
        'Orientation','horizontal', ...
        'Box','off');

    title(sprintf('Co-selectivity distribution: %s', scheme.name), ...
        'Interpreter','none');

    box off;
    grid on;

    saveFigureAllFormats(gcf, ...
        fullfile(outDir,'GroupCounts_stacked_raw'));

    % %% =========================
    % % STACKED BAR: PERCENTAGES
    % %% =========================
    % 
    % countsPerc = counts ./ sum(counts,2) * 100;
    % 
    % figure('Color','w','Position',[300 300 750 500]);
    % 
    % bar(countsPerc,'stacked');
    % 
    % set(gca, ...
    %     'XTickLabel',rowLabels, ...
    %     'FontSize',12, ...
    %     'TickDir','out');
    % 
    % ylabel('Percentage of co-selective occurrences');
    % 
    % legend({'Co-positive','Co-negative','Opposite'}, ...
    %     'Location','northoutside', ...
    %     'Orientation','horizontal', ...
    %     'Box','off');
    % 
    % title(sprintf('Co-selectivity distribution: %s', scheme.name), ...
    %     'Interpreter','none');
    % 
    % box off;
    % grid on;
    % 
    % saveFigureAllFormats(gcf, ...
    %     fullfile(outDir,'GroupCounts_stacked_percent'));

    %% =========================
    % GROUPED CATEGORY MATRICES
    % Only categories included in the current grouping scheme.
    %
    % Wild_vs_DomesticHuman:
    %   Bear, Bird, Elephant, Zebra | Car, Chair, Dog, Person
    %   => 8 x 8 matrix, excluding Airplane and Apple
    %
    % Other schemes:
    %   Uses only the categories belonging to the two groups.
    %% =========================

    groupOrder = scheme.plotOrder;
    groupLabels = catNames(groupOrder);
    groupBreak = scheme.groupBreak;

    MposGrouped = percPos(groupOrder, groupOrder);
    MnegGrouped = percNeg(groupOrder, groupOrder);
    MoppGrouped = percOpp(groupOrder, groupOrder);

    plotThreeMatricesWithGroupLines( ...
        MposGrouped, MnegGrouped, MoppGrouped, ...
        groupLabels, groupBreak, ...
        sprintf('Grouped category co-selectivity: %s', scheme.name), ...
        fullfile(outDir,'Grouped_Category_CoSelectivity'));

    save(fullfile(outDir,'Grouped_Category_CoSelectivity_Data.mat'), ...
        'MposGrouped','MnegGrouped','MoppGrouped', ...
        'groupOrder','groupLabels','groupBreak','scheme','catNames');

    
    %% GROUP-LEVEL 2 x 2 MATRIX

    Mpos2 = computeGroupMatrix(percPos, g1, g2);
    Mneg2 = computeGroupMatrix(percNeg, g1, g2);
    Mopp2 = computeGroupMatrix(percOpp, g1, g2);
    
    % reorder 2x2 matrices to match the visual order used in grouped heatmaps
    ord = scheme.displayOrder;
    
    Mpos2 = Mpos2(ord,ord);
    Mneg2 = Mneg2(ord,ord);
    Mopp2 = Mopp2(ord,ord);
    
    groupNamesOriginal = {g1Name,g2Name};
    groupNames = groupNamesOriginal(ord);
    
    plotThreeMatrices(Mpos2, Mneg2, Mopp2, groupNames, ...
    sprintf('Group-level co-selectivity: %s', scheme.name), ...
    fullfile(outDir,'GroupLevel_2x2_CoSelectivity'));

    
    %% STORE RESULTS

    allResults(s).scheme = scheme;
    allResults(s).counts = counts;
    allResults(s).expected = expected;
    allResults(s).chi2stat = chi2stat;
    allResults(s).df = df;
    allResults(s).pval = pval;
    allResults(s).MposGrouped = MposGrouped;
    allResults(s).MnegGrouped = MnegGrouped;
    allResults(s).MoppGrouped = MoppGrouped;
    allResults(s).groupOrder = groupOrder;
    allResults(s).groupLabels = groupLabels;
    allResults(s).Mpos2 = Mpos2;
    allResults(s).Mneg2 = Mneg2;
    allResults(s).Mopp2 = Mopp2;
end

save(fullfile(outRoot,'All_CoSelectivity_Results.mat'), ...
    'allResults','schemes','catNames');

fprintf('\nAll analyses saved in:\n%s\n', outRoot);












