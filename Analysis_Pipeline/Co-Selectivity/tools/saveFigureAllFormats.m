function saveFigureAllFormats(figHandle, saveBase)

saveas(figHandle, [saveBase '.png']);
saveas(figHandle, [saveBase '.pdf']);
savefig(figHandle, [saveBase '.fig']);

end