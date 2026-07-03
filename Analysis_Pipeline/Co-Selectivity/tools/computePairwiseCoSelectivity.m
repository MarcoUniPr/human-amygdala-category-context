%% ============================================================
% LOCAL FUNCTIONS
%% ============================================================

function [percPos, percNeg, percOpp, countPos, countNeg, countOpp, denom] = ...
    computePairwiseCoSelectivity(Xred)

[nNeurons,nCat] = size(Xred);

percPos = zeros(nCat,nCat);
percNeg = zeros(nCat,nCat);
percOpp = zeros(nCat,nCat);

countPos = zeros(nCat,nCat);
countNeg = zeros(nCat,nCat);
countOpp = zeros(nCat,nCat);
denom    = zeros(nCat,nCat);

for i = 1:nCat

    for j = 1:nCat

        if i == j
            continue
        end

        involved = any(Xred(:,[i j]) ~= 0, 2);
        tot = sum(involved);

        denom(i,j) = tot;

        if tot == 0
            continue
        end

        co_pos = sum(Xred(:,i) == 1  & Xred(:,j) == 1);
        co_neg = sum(Xred(:,i) == -1 & Xred(:,j) == -1);
        opp    = sum((Xred(:,i) == 1  & Xred(:,j) == -1) | ...
                     (Xred(:,i) == -1 & Xred(:,j) == 1));

        countPos(i,j) = co_pos;
        countNeg(i,j) = co_neg;
        countOpp(i,j) = opp;

        percPos(i,j) = co_pos / tot * 100;
        percNeg(i,j) = co_neg / tot * 100;
        percOpp(i,j) = opp    / tot * 100;
    end
end

end