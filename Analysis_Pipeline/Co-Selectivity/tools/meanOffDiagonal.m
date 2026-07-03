function m = meanOffDiagonal(A)

mask = ~eye(size(A));

vals = A(mask);

m = mean(vals,'omitnan');

end