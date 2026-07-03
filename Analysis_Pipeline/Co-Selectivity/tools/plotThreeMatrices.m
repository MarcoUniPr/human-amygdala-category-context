function plotThreeMatrices(Mpos, Mneg, Mopp, labels, figTitle, saveBase)

maxAll = max([Mpos(:); Mneg(:); Mopp(:)], [], 'omitnan');

figure('Color','w','Position',[200 300 1200 400]);

matrices = {Mpos, Mneg, Mopp};
titles = {'Co-positive (%)','Co-negative (%)','Opposite sign (%)'};

for k = 1:3

    subplot(1,3,k);

    imagesc(matrices{k});
    axis square;
    colorbar;

    if maxAll > 0
        caxis([0 15]);% default maxAll
    end

    title(titles{k});

    set(gca, ...
        'XTick',1:numel(labels), ...
        'YTick',1:numel(labels), ...
        'XTickLabel',labels, ...
        'YTickLabel',labels, ...
        'XTickLabelRotation',45, ...
        'FontSize',11, ...
        'TickDir','out');
end

colormap(flipud(hot));

sgtitle(figTitle,'Interpreter','none');

saveFigureAllFormats(gcf, saveBase);

end