function [counts, rowLabels] = computeGroupCounts(Xred, g1, g2, g1Name, g2Name)

rowLabels = { ...
    [g1Name '-' g1Name], ...
    [g2Name '-' g2Name], ...
    [g1Name '-' g2Name]};

counts = zeros(3,3);

% Within group 1: unique unordered pairs
pairs1 = nchoosek(g1,2);

% Within group 2: unique unordered pairs
pairs2 = nchoosek(g2,2);

% Between groups: all cross-group pairs
[g1Grid,g2Grid] = ndgrid(g1,g2);
pairs12 = [g1Grid(:), g2Grid(:)];

pairSets = {pairs1, pairs2, pairs12};

for r = 1:3

    pairs = pairSets{r};

    for p = 1:size(pairs,1)

        i = pairs(p,1);
        j = pairs(p,2);

        for n = 1:size(Xred,1)

            a = Xred(n,i);
            b = Xred(n,j);

            if a == 1 && b == 1

                counts(r,1) = counts(r,1) + 1;

            elseif a == -1 && b == -1

                counts(r,2) = counts(r,2) + 1;

            elseif (a == 1 && b == -1) || ...
                   (a == -1 && b == 1)

                counts(r,3) = counts(r,3) + 1;
            end
        end
    end
end

end