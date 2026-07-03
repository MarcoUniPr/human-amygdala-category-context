function mask = createUnionMask(I, boxes)

mask = false(size(I,1), size(I,2));

for b = 1:size(boxes,1)

    x = round(boxes(b,1));
    y = round(boxes(b,2));
    w = round(boxes(b,3));
    h = round(boxes(b,4));

    x1 = max(1, x);
    y1 = max(1, y);
    x2 = min(size(I,2), x + w);
    y2 = min(size(I,1), y + h);

    mask(y1:y2, x1:x2) = true;
end

end