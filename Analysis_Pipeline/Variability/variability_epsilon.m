%%%% THIS SCRIPT WAS WRITTEN TO CALCULATE VARIABILITY IN NEURONAL RESPONSES
%%%% TO ALL THE STIMULUS PRESENTED WITHIN EACH CATEGORY

clear all;
close all;
clc;
%% TO RUN THIS SCRIPTYOU NEED A .MAT FILE CONTAINING A MATRIX [nNeurons_Firing rate x nTrial]
% ordered trials: 50 trials for each category

cd ('K:\Dataset_AnnaB\Obj_Recognition_UOMO\COCO_Analysis\Firing_rate\');
load("Matrice_variability.mat");

%% INPUT %%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%
nCat = 10;
nTrials = 50;
[nNeurons, nTrial] = size(FR);

% Parameter to avoid saturation
epsilon = 1;  % in spike/s, it can be modified (0.5 or 2)

VarIndex_eps = nan(nNeurons, nCat);
for nn = 1:nNeurons
    for cc = 1:nCat
        idx = (cc-1)*nTrials + (1:nTrials); % trial categoria
        fr_trials = FR(nn, idx);

        fr_max = max(fr_trials);
        fr_min = min(fr_trials);
        % Normalized index
        VarIndex_eps(nn,cc) = (fr_max - fr_min) / (fr_max + fr_min + epsilon);
    end
end

%%%%%%%%%%%%%%%%%%%
%%%%%% FIGURE PLOT %%%%%%%%%%%%%%%%
colors = [
    1.0 0.0 0.0;   % red
    0.0 0.0 1.0;   % blue
    1.0 0.5 0.0;   % orange
    0.4 0.8 0.8;   % light green
    1.0 0.4 0.7;   % pink
    0.0 0.8 0.0;   % green
    0.6 0.0 0.8;   % purple
    1.0 1.0 0.0;   % yellow
    0.4 0.6 1.0;   % light blue
    0.0 0.0 0.0;   % black
];
figure;
hold on
for cc = 1:nCat
    scatter(cc*ones(nNeurons,1), VarIndex_eps(:,cc), 15, 'filled', ...
        'MarkerFaceAlpha',0.4,'MarkerFaceColor', colors(cc,:))
end
xlim([0.5 nCat+0.5])
ylim([0 1])
xticks(1:nCat)
xlabel('Category')
ylabel('Normalized VarIndex (=1)')
title('Trial-to-trial Variability')
grid on