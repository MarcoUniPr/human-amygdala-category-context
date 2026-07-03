function starTxt = significanceStars(p)

if p < 0.001
    starTxt = '***';
elseif p < 0.01
    starTxt = '**';
elseif p < 0.05
    starTxt = '*';
else
    starTxt = '';
end

end