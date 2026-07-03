function S_cat = categorySimilarity(features, labels, catOrder)
% Compute category-level cosine similarity matrix.
%
% Input:
%   features : nImages x nFeatures feature matrix
%   labels   : categorical labels for each image
%   catOrder : cell array defining category order
%
% Output:
%   S_cat    : nCategories x nCategories similarity matrix

nCat = numel(catOrder);

% Normalize each image feature vector to unit norm
X = normalize(features, 2, 'norm');

% Image-by-image cosine similarity
S_img = X * X';

% Category-by-category similarity
S_cat = nan(nCat,nCat);

for i = 1:nCat

    idx_i = labels == catOrder{i};

    for j = 1:nCat

        idx_j = labels == catOrder{j};

        block = S_img(idx_i, idx_j);

        % Remove self-similarity for within-category blocks
        if i == j
            block(eye(size(block)) == 1) = nan;
        end

        S_cat(i,j) = mean(block(:), 'omitnan');
    end
end

end