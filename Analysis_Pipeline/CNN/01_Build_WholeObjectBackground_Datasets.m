% Generate whole-image, object-crop, and background-only datasets
% from verified YOLO/manual bounding boxes used in the previous script.
%
% Input: ObjectDetection/verified_bboxes.mat

clear all; 
clc; 
close all;

%% SETTINGS

bboxFile = fullfile(pwd, 'ObjectDetection', 'Verified_bboxes.mat');

outRoot = fullfile(pwd, 'ObjectBackground_Full');

wholeDir = fullfile(outRoot, 'WholeImage');
cropDir  = fullfile(outRoot, 'ObjectCrop');
bgDir    = fullfile(outRoot, 'BackgroundOnly');

imgSize = [224 224];

%% CREATE OUTPUT FOLDERS

if ~exist(outRoot,'dir'); mkdir(outRoot); end
if ~exist(wholeDir,'dir'); mkdir(wholeDir); end
if ~exist(cropDir,'dir'); mkdir(cropDir); end
if ~exist(bgDir,'dir'); mkdir(bgDir); end

%% LOAD BOUNDING BOX TABLE

load(bboxFile, 'bboxTable');

fprintf('Creating whole/object/background image datasets...\n');

%% MAIN LOOP

for i = 1:height(bboxTable)

    fileName = bboxTable.file{i};
    catName  = char(bboxTable.category(i));
    boxes    = bboxTable.bboxes{i};

    I = imread(fileName);

    if size(I,3) == 1
        I = repmat(I,[1 1 3]);
    end

    [~, baseName, ~] = fileparts(fileName);

    %% Category folders

    wholeCatDir = fullfile(wholeDir, catName);
    cropCatDir  = fullfile(cropDir, catName);
    bgCatDir    = fullfile(bgDir, catName);

    if ~exist(wholeCatDir,'dir'); mkdir(wholeCatDir); end
    if ~exist(cropCatDir,'dir'); mkdir(cropCatDir); end
    if ~exist(bgCatDir,'dir'); mkdir(bgCatDir); end

    %% Whole image

    Iwhole = imresize(I, imgSize);

    %% Object crop and background-only image

    if isempty(boxes)

        Icrop = Iwhole;
        Ibg   = Iwhole;

        fprintf('No box for image %d: %s\n', i, fileName);

    else

        mask = createUnionMask(I, boxes);

        if ~any(mask(:))

            Icrop = Iwhole;
            Ibg   = Iwhole;

        else

            Icrop = createObjectCrop(I, mask, imgSize);
            Ibg   = createBackgroundOnly(I, mask, imgSize);

        end
    end

    %% Save images

    imwrite(Iwhole, fullfile(wholeCatDir, [baseName '_whole.png']));
    imwrite(Icrop,  fullfile(cropCatDir,  [baseName '_objectCrop.png']));
    imwrite(Ibg,    fullfile(bgCatDir,    [baseName '_backgroundOnly.png']));

    if mod(i,50)==0
        fprintf('Created %d/%d image sets\n', i, height(bboxTable));
    end
end

fprintf('Done. Image datasets saved in:\n%s\n', outRoot);