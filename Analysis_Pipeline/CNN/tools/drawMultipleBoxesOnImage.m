function boxes = drawMultipleBoxesOnImage(I, figTitle)

figure(2); clf;
imshow(I);

title(sprintf('%s\nDraw box, double click/Enter to confirm. Choose No when finished.', ...
    figTitle), ...
    'Interpreter','none');

boxes = [];

keepAdding = true;

while keepAdding

    h = drawrectangle('Color','r');

    try

        wait(h);

        if isvalid(h)
            boxes = [boxes; h.Position];
        end

    catch
        disp('ROI deleted or invalid. No box added.');
    end

    answer = questdlg('Add another box?', ...
        'More boxes?', ...
        'Yes','No','No');

    if isempty(answer) || strcmp(answer,'No')
        keepAdding = false;
    end
end

close

end