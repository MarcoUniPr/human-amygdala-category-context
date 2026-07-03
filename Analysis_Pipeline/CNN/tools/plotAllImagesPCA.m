function plotAllImagesPCA(features, labels, catOrder, figTitle, saveName)
% Plot PCA of image-level feature representations.
%
% Input:
%   features : nImages x nFeatures
%   labels   : categorical image labels
%   catOrder : category order
%   figTitle : figure title
%   saveName : output filename

[~, score, ~, ~, explained] = pca(features);

figure('Color','w');
hold on;

% Fixed category colors
colors = [
    0.00 0.45 0.74;   % airplane
    0.47 0.67 0.19;   % apple
    0.55 0.27 0.07;   % bear
    0.30 0.75 0.93;   % bird
    0.85 0.33 0.10;   % car
    0.50 0.50 0.50;   % chair
    0.49 0.18 0.56;   % dog
    0.93 0.69 0.13;   % elephant
    0.00 0.00 0.00;   % person
    0.64 0.08 0.18];  % zebra

for c = 1:numel(catOrder)

    idx = labels == catOrder{c};

    scatter(score(idx,1), ...
            score(idx,2), ...
            36, ...
            'MarkerFaceColor', colors(c,:), ...
            'MarkerEdgeColor', colors(c,:), ...
            'MarkerFaceAlpha', 0.65, ...
            'MarkerEdgeAlpha', 0.65, ...
            'DisplayName', catOrder{c});
end

xlabel(sprintf('PC1 (%.1f%%)', explained(1)));
ylabel(sprintf('PC2 (%.1f%%)', explained(2)));

title(figTitle,'Interpreter','none');

legend('Location','eastoutside');

axis square;
grid on;

set(gca,...
    'FontSize',12,...
    'TickDir','out',...
    'Box','off');

if nargin >= 5 && ~isempty(saveName)

    % PNG
    exportgraphics(gcf, saveName, ...
        'Resolution',300);

    [savePath, saveBase, ~] = fileparts(saveName);

    % PDF vettoriale
    exportgraphics(gcf, ...
        fullfile(savePath,[saveBase '.pdf']), ...
        'ContentType','vector');

    % FIG MATLAB
    savefig(gcf, ...
        fullfile(savePath,[saveBase '.fig']));
end

close(gcf)

end