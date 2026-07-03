function Icrop = createObjectCrop(I, mask, imgSize)

[yy, xx] = find(mask);

y1 = min(yy);
y2 = max(yy);
x1 = min(xx);
x2 = max(xx);

Icrop = I(y1:y2, x1:x2, :);
Icrop = imresize(Icrop, imgSize);

end