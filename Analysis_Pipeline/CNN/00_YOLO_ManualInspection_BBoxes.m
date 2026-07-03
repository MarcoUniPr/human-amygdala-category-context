% YOLO-based object detection with immediate manual inspection/correction.
%
% Required variables in workspace:
%   imds   - imageDatastore containing all stimulus images
%   labels - categorical labels aligned with imds.Files

clear all; 
clc; 
close all;

%% Stimuli images directory

projectRoot = ...
'K:\Dataset_AnnaB\Dataset_info\Stimuli_COCO';
catOrder = {'airplane','apple','bear','bird', ...
            'car','chair','dog','elephant', ...
            'person','zebra'};

%% LOAD IMAGES
%%%%%%%%%%%%%%%%%%%%%%%%
%% LOAD ONLY STIMULUS CATEGORY FOLDERS

allFiles = {};
allLabels = categorical();

for c = 1:numel(catOrder)

    catDir = fullfile(projectRoot, catOrder{c});

    tmp = imageDatastore(catDir, ...
        'IncludeSubfolders',false);

    allFiles = [allFiles; tmp.Files];

    allLabels = [allLabels; ...
        categorical(repmat(catOrder(c), numel(tmp.Files), 1), catOrder)];
end

imds = imageDatastore(allFiles);
imds.Labels = allLabels;

labels = imds.Labels;

disp(countEachLabel(imds)); %% check if all stimuli were loaded correctly according to the catogory

%% SETTINGS

outDir = fullfile(pwd, 'ObjectDetection');

if ~exist(outDir,'dir')
    mkdir(outDir);
end

bboxFile = fullfile(outDir, 'Verified_bboxes.mat');

detector = yolov4ObjectDetector("csp-darknet53-coco"); %requires the Computer Vision Toolbox Model for YOLO v4 Object Detection support package
%% DATASET LABEL -> COCO LABEL MAPPING

labelMap = containers.Map;
labelMap('airplane') = 'aeroplane';
labelMap('apple')    = 'apple';
labelMap('bear')     = 'bear';
labelMap('bird')     = 'bird';
labelMap('car')      = 'car';
labelMap('chair')    = 'chair';
labelMap('dog')      = 'dog';
labelMap('elephant') = 'elephant';
labelMap('person')   = 'person';
labelMap('zebra')    = 'zebra';

%% INITIALIZE OUTPUT TABLE

nImg = numel(imds.Files);

bboxTable = table;
bboxTable.file     = imds.Files(:);
bboxTable.category = string(labels(:));
bboxTable.bboxes   = cell(nImg,1);
bboxTable.scores   = cell(nImg,1);
bboxTable.source   = strings(nImg,1);

%% YOLO DETECTION + MANUAL INSPECTION

for i = 1:nImg

    I = imread(imds.Files{i});

    trueLabel = string(labels(i));
    targetLabel = string(labelMap(char(trueLabel)));

    [bboxes, scores, labelsDet] = detect(detector, I);

    targetIdx = strcmpi(string(labelsDet), targetLabel);

    autoBoxes  = bboxes(targetIdx,:);
    autoScores = scores(targetIdx);

    currentBoxes  = autoBoxes;
    currentScores = autoScores;

    doneImage = false;

    while ~doneImage

        figure(1); clf;
        imshow(I); hold on;

        if isempty(currentBoxes)

            text(20,20,'NO YOLO DETECTION', ...
                'Color','r', ...
                'FontSize',16, ...
                'FontWeight','bold', ...
                'BackgroundColor','w');

        else

            for k = 1:size(currentBoxes,1)

                rectangle('Position',currentBoxes(k,:), ...
                    'EdgeColor','g', ...
                    'LineWidth',3);

                if k <= numel(currentScores) && ~isnan(currentScores(k))
                    boxLabel = sprintf('%s %.2f', trueLabel, currentScores(k));
                else
                    boxLabel = sprintf('%s manual', trueLabel);
                end

                text(currentBoxes(k,1), max(1,currentBoxes(k,2)-10), boxLabel, ...
                    'Color','y', ...
                    'FontSize',12, ...
                    'FontWeight','bold', ...
                    'BackgroundColor','k');
            end
        end

        title(sprintf(['Image %d/%d | dataset label: %s | YOLO label: %s\n' ...
            'y = accept | a = add boxes | r = redraw all | s = skip'], ...
            i,nImg,trueLabel,targetLabel), ...
            'Interpreter','none');

        drawnow;

        userChoice = lower(input('Command [y accept | a add | r redraw | s skip]: ','s'));

        switch userChoice

            case 'y'

                bboxTable.bboxes{i} = currentBoxes;
                bboxTable.scores{i} = currentScores;

                if isempty(autoBoxes)
                    bboxTable.source(i) = "manual_empty_or_no_detection";
                elseif size(currentBoxes,1) == size(autoBoxes,1) && ...
                        all(abs(currentBoxes(:)-autoBoxes(:)) < 1e-6)
                    bboxTable.source(i) = "auto_verified";
                else
                    bboxTable.source(i) = "auto_corrected";
                end

                doneImage = true;

            case 'a'

                newBoxes = drawMultipleBoxesOnImage(I, ...
                    sprintf('Image %d/%d | %s | Add missing boxes', ...
                    i,nImg,trueLabel));

                if ~isempty(newBoxes)
                    currentBoxes  = [currentBoxes; newBoxes];
                    currentScores = [currentScores; nan(size(newBoxes,1),1)];
                end

            case 'r'

                newBoxes = drawMultipleBoxesOnImage(I, ...
                    sprintf('Image %d/%d | %s | Redraw all boxes', ...
                    i,nImg,trueLabel));

                currentBoxes  = newBoxes;
                currentScores = nan(size(newBoxes,1),1);

            case 's'

                bboxTable.bboxes{i} = currentBoxes;
                bboxTable.scores{i} = currentScores;
                bboxTable.source(i) = "skipped_check";

                doneImage = true;

            otherwise

                disp('Key not recognized. Use y, a, r, or s.');
        end
    end

    save(bboxFile,'bboxTable');

    fprintf('Saved image %d/%d | %s | source: %s | nBoxes: %d\n', ...
        i,nImg,trueLabel,bboxTable.source(i),size(bboxTable.bboxes{i},1));
end

fprintf('Done. Verified bboxes saved in:\n%s\n', bboxFile);