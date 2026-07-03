function M = computeGroupMatrix(P, g1, g2)

% P is a category x category percentage matrix.
% Diagonal values are excluded for within-group means.

M = nan(2,2);

M(1,1) = meanOffDiagonal(P(g1,g1));
M(2,2) = meanOffDiagonal(P(g2,g2));

M(1,2) = mean(P(g1,g2),'all','omitnan');
M(2,1) = mean(P(g2,g1),'all','omitnan');

end
