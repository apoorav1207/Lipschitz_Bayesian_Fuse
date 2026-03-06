for inde=1:38

index = inde;
disp(num2str(index));


path1 = ['IR',num2str(index),'.png'];
path2 = ['VIS',num2str(index),'.png'];
fused_path = ['fused_shear_rez8',num2str(index),'.png'];

source_image1 = imread(path1);
source_image2 = imread(path2);

if size(source_image2,3)>1
    source_image1 = rgb2gray(source_image1);
    source_image2 = rgb2gray(source_image2);
end

% fusion = best_results(source_image1,source_image2);
% fusion = test_lipschitz_bayesian_fuse(source_image1,source_image2,0.1,'bS');


imwrite(uint8(fusion),fused_path,'png');

end
