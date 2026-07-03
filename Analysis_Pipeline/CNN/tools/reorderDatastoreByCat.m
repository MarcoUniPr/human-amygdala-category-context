function imdsOut = reorderDatastoreByCat(imdsIn, catOrder)

labels = imdsIn.Labels;

allFiles = {};
allLabels = categorical();

for c = 1:numel(catOrder)
    idx = labels == catOrder{c};
    allFiles = [allFiles; imdsIn.Files(idx)];
    allLabels = [allLabels; labels(idx)];
end

imdsOut = imageDatastore(allFiles);
imdsOut.Labels = categorical(allLabels, catOrder);

end