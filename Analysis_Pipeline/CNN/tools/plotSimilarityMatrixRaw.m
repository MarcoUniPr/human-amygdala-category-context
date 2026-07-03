function plotSimilarityMatrixRaw(S, catOrder, figTitle, saveName)
% Plot category-level similarity matrix.
%
% Input:
%   S         : nCategories x nCategories similarity matrix
%   catOrder  : category labels
%   figTitle  : figure title
%   saveName  : output filename

figure('Color','w');

imagesc(S);

axis square;

colormap(jet);
colorbar;

xticks(1:numel(catOrder));
yticks(1:numel(catOrder));

xticklabels(catOrder);
yticklabels(catOrder);

xtickangle(45);

set(gca, ...
    'FontSize',11, ...
    'TickDir','out');

title(figTitle,'Interpreter','none');

if nargin >= 4 && ~isempty(saveName)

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

end