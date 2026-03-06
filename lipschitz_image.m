function [denoised_image,detail] = lipschitz_image(noisy_image)
% Load the noisy image (replace 'noisy_image.png' with the path to your noisy image)

% noisy_image = im2double(imread('guided.jpg'));

% Hyperparameters
lambda = 0.001; % Regularization parameter Default=0.001
num_iterations = 2; % Number of optimization iterations Default = 5
L = 100; % Lipschitz constant value Default = 100

% Image size
[m, n] = size(noisy_image);

% Initialize the denoised image with the noisy image
denoised_image = noisy_image;

% Lipschitz constraint optimization using Total Variation (TV) regularization
for iter = 1:num_iterations
    % Calculate the gradient of the denoised image
    [gx, gy] = gradient(denoised_image);
    
    % Calculate the Lipschitz-constrained gradient
    grad_lipschitz = min(1, L ./ sqrt(gx.^2 + gy.^2));
    
    % Update the denoised image using TV regularization
    denoised_image = denoised_image - lambda * (divergence(grad_lipschitz .* gx, grad_lipschitz .* gy) + denoised_image - noisy_image);
end

% Display the original and denoised images
% figure;
% subplot(1, 2, 1);
% imshow(noisy_image);
% title('Noisy Image');
% 
% subplot(1, 2, 2);
% imshow(denoised_image,[]);
% title('Denoised Image');
detail = noisy_image-denoised_image;
% Save the denoised image (optional)
%imwrite(denoised_image, 'denoised_image.png');
end