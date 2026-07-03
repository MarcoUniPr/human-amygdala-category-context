function Ibg = createBackgroundOnly(I, mask, imgSize)

Ibg = I;
Ibg(repmat(mask,[1 1 3])) = 0;
Ibg = imresize(Ibg, imgSize);

end