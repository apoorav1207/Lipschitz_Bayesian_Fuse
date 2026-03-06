% function [F2,res] = test_lipschitz_bayesian_fuse(Ix1,Ix2,a,flag)
Ix1=((imread('IR2.png')));
Ix2=((imread('VIS2.png')));
flag = 'bS';
if size(Ix2,3)>1
    Ix1 = rgb2gray(Ix1);
    Ix2 = rgb2gray(Ix2);
end
Ix1 = double((Ix1));
% Ix2 = double((Ix2));
% Ix2 = double(imlocalbrighten(Ix2,0.0));
%% Enhance images
tic
% I1 = Ix1;
% I2 = double(Ix2);
I1 = 255*(demoforegif(Ix1,8,0.09));
% I2 = 255*(demoforegif(Ix2,100,0.09));
I2 = double(imlocalbrighten(Ix2,0.7)); %a
%% Two level Multiscale Image Decomposition using Lipschitz Constraints
[B1,D1] = lipschitz_image(I1); [B2,D2] = lipschitz_image(I2);
[B11,D11] = lipschitz_image(B1); [B21,D21] = lipschitz_image(B2);
%% Fusion of Base layers
% Bx1 = test_bayesian_fuse(B1,B2,flag); Bx2 = test_bayesian_fuse(B11,B21,flag);
[B,p1,p2] = test_bayesian_fuse(B1,B2,flag);
%% Detail layer fusion using Frankot-Chellappa method
Da1 = frankotchellappa(D1,D2); Da2 = frankotchellappa(D11,D21); Da = max(Da1,Da2);

% Alternate
% Da1 = zeros(size(B)); Da2 = zeros(size(B)); Da = zeros(size(B));
% for i=1:m
%     for j=1:n
%         [Da1(i,j),~]=compute_hausdorff_distance(D1(i,j),D2(i,j),30);
%         [Da2(i,j),~]=compute_hausdorff_distance(D11(i,j),D21(i,j),30);
%     end
% end
% 
% for i=1:m
%     for j=1:n
%         [Da(i,j),~]=compute_hausdorff_distance(Da1(i,j),Da2(i,j),300);
%     end
% end



%% Final fusion of Base and Detail layer
F2 = B+Da;
toc
%% Image show and fusion assessment 
F = mat2gray(F2);
figure,imshow([I1 I2],[])
% figure,imshow(F,[])
%% Zooming (Available: 1,2,4,5,9,12,13,16,18,19,24,25,26,27,32,33,35,gun,10(barb),36) 
figure,test_zoom_case(F,'2')
% % % For IR33, VIS33
% zoom_image2(F,280,160,50,60,4,298,205,305,80,70,475,323,2.5,1.8)
%% Results
% res = asess_all(Ix1, Ix2, F2);

