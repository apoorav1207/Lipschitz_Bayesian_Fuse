function [fused_img,posterior1,posterior2] = test_bayesian_fuse(img1,img2,flag)
%% First one
% % Load the two images to be fused
% img1 = imread('jeepi.png');
% img2 = imread('jeepv.png');

% % Convert the images to grayscale
% img1 = im2double(img1);
% img2 = im2double(img2);
% 
% % Define the weighting factors for the two images
% w1 = 1;
% w2 = 1;
% 
% % Define the mean and standard deviation of the images
% mean1 = mean2(img1(:));
% std1 = std2(img1(:));
% mean2 = mean2(img2(:));
% std2 = std2(img2(:));
% 
% % Use Bayesian algorithm to fuse the images
% fused_img = (w1*std2^2*img1 + w2*std1^2*img2)/(w1*std2^2 + w2*std1^2);
% 
% % Display the fused image
% imshow(fused_img);

%% Second one 
% Load source images
% img1 = imread('gunA.png');
% img2 = imread('gunB.png');
% 
% % Convert the images to grayscale
% img1 = double(img1);
% img2 = double(img2);

% % Calculate eigenvalue decomposition
% [V1,D1] = eig(img1);
% [V2,D2] = eig(img2);
% 
% % Calculate weighting factors based on eigenvalues
% w1 = D1./(D1+D2);
% w2 = D2./(D1+D2);
% 
% % Calculate weighted sum of eigenvectors
% fused_eig = w1*V1 + w2*V2;
% 
% % Apply inverse eigenvalue decomposition to obtain fused image
% fused_img = inv(fused_eig);
% 
% % Display fused image
% imshow(fused_img);

% Input: two images, img1 and img2
% Output: fused image, img_fused

% Define prior probabilities for the two images
% p1 = 0.5;
% p2 = 0.5;
% 
% % Define likelihoods for the two images
% likelihood1 = im2double(img1);
% likelihood2 = im2double(img2);
% 
% % Calculate the posterior probabilities
% posterior1 = likelihood1 .* p1;
% posterior2 = likelihood2 .* p2;
% 
% % Normalize the posterior probabilities
% posterior1 = posterior1 ./ (posterior1 + posterior2);
% posterior2 = posterior2 ./ (posterior1 + posterior2);
% 
% % Fuse the two images using the posterior probabilities
% img_fused = posterior1 .* img1 + posterior2 .* img2;
% 
% % Show the fused image
% imshow(img_fused);
% Load the two images to be fused
% Define the weighting factors for the two images
w1 = 1;
w2 = 1;


switch flag
    case 'gau'
        likelihood1 = compute_likelihood(img1,'gau');
        likelihood2 = compute_likelihood(img2,'gau');
        posterior1 = w1 * likelihood1 ./ (w1 * likelihood1 + w2 * likelihood2);
        posterior2 = w2 * likelihood2 ./ (w1 * likelihood1 + w2 * likelihood2);
    case 'we'
        likelihood1 = compute_likelihood(img1,'we');
        likelihood2 = compute_likelihood(img2,'we');
        posterior1 = w1 * likelihood1 ./ (w1 * likelihood1 + w2 * likelihood2);
        posterior2 = w2 * likelihood2 ./ (w1 * likelihood1 + w2 * likelihood2);
    case 'lap'
        likelihood1 = compute_likelihood(img1,'lap');
        likelihood1 = likelihood1./max(likelihood1(:));
        posterior1 = likelihood1;
        posterior2 = 1-likelihood1;
    case 'bS'
        likelihood1 = compute_likelihood(img1,'bS');
        likelihood1 = likelihood1./max(likelihood1(:));
        posterior1 = 1-likelihood1;
        posterior2 = likelihood1;
    case 'we_bS'
        likelihood1 = test_gaussian_weibull(img1);
        likelihood1 = likelihood1./max(likelihood1(:));
        posterior1 = 1-likelihood1;
        posterior2 = likelihood1;
    case 'gau_we'
        likelihood1 = compute_likelihood(img1,'gau');
        likelihood2 = compute_likelihood(img2,'we');
        posterior1 = w1 * likelihood1 ./ (w1 * likelihood1 + w2 * likelihood2);
        posterior2 = w2 * likelihood2 ./ (w1 * likelihood1 + w2 * likelihood2);
    case 'ben'
        likelihood = compute_likelihood(img1,img2,'ben');
        posterior1 = likelihood;
        posterior2 = (1-likelihood);
end


% Use Bayesian algorithm to compute the likelihood of each pixel
% likelihood1 = compute_likelihood(img1,flag);
% likelihood2 = compute_likelihood(img2,flag);
% 
% % likelihood1 = test_gaussian_weibull(img1);
% % likelihood2 = test_gaussian_weibull(img2);
% 
% % likelihood1 = likelihood1./max(likelihood1(:));
% 
% % Compute the posterior probability of each pixel
% posterior1 = w1 * likelihood1 ./ (w1 * likelihood1 + w2 * likelihood2);
% posterior2 = w2 * likelihood2 ./ (w1 * likelihood1 + w2 * likelihood2);

% posterior1 = imguidedfilter(posterior1,'DegreeofSmoothing',1000);
% posterior2 = imguidedfilter(posterior2,'DegreeofSmoothing',1000);

% posterior1 = 1-likelihood1;
% posterior2 = likelihood1;

% Fuse the images using the posterior probabilities
fused_img = posterior2 .* img1 + posterior1 .* img2;
% fused_img = likelihood1 .* img1 + (1-likelihood1) .* img2;

% x={img1,img2};
% [QABF,LABF,NABF,NABF1]=objective_fusion_perform_fn(fused_img,x);

% Display the fused image
% imshow([fused_img,img1,img2],[]);
