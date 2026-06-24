%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%                                                                         %
% Matlab Lab Testat Winter Term 2025/26                                   %
%                                                                         %
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

clear all
close all
%%%% Read in a test image with a door %%%%%

% First test image 
image = imread('./01 - R2441 - i.JPG');
[M N C] = size(image);
figure(1),imshow(image,'Border','tight');

% Second test image
%image = imread('./01 - R2442 - i.JPG');

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Task 1: Image Preprocessing - Contrast Adjustment, Noise Reduction      %
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%%%% Your code goes here ...

%%%% Conversion to Gray Value Image %%%%
if size(image, 3) == 3
    img_gray = rgb2gray(image);
else
    img_gray = image;
end

%%%% Adjust Contrast %%%%
img = imadjust(img_gray); %Histogrammspreizung ->deutlichere Kanten

%%%% Noise reduction via binomial low-pass filtering %%%% 
h_binom = [1 4 6 4 1] / 16;
img = imfilter(img, h_binom, 'replicate');   %horizontal
img = imfilter(img, h_binom', 'replicate');  %vertikal
 
%%%% If you have no result load the given one %%%%

%load('Solutions_Task_1.mat')
figure(1),imshow(img,'Border','tight');

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Task 2: Feature Extraction - Contours                                   %
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%%%% Your code goes here ...
img_dbl = double(img);

%%%% Optimized Sobel x %%%%
sx_smooth = [3; 10; 3];
sx_diff = [-1  0  1];
img_sobel_x = imfilter(imfilter(img_dbl, sx_smooth, 'replicate'), sx_diff, 'replicate') / 32; %Normalisierug
%y
sy_diff = [-1; 0; 1];
sy_smooth = [3  10  3];
img_sobel_y = imfilter(imfilter(img_dbl, sy_diff, 'replicate'), sy_smooth, 'replicate') / 32;

%%%% Edge Strength %%%%
img_edge_strength_x = abs(img_sobel_x);
img_edge_strength_y = abs(img_sobel_y);

% Schwellenwert
thresh_x = 3.0 * mean(img_edge_strength_x(:)); 
thresh_y = 2.5 * mean(img_edge_strength_y(:)); 

se = strel('square', 3);
% Negative x-Gradients (bright to dark)  %
mask_neg_x = (img_sobel_x < -thresh_x);
mask_neg_x = bwareaopen(mask_neg_x, 20); 
img_neg_edge_x = imdilate(mask_neg_x, se);

% Positive x-Gradients (dark to bright) %
mask_pos_x = (img_sobel_x > thresh_x);
mask_pos_x = bwareaopen(mask_pos_x, 20);
img_pos_edge_x = imdilate(mask_pos_x, se);

% Negative y-Gradients (bright to dark)  %
mask_neg_y = (img_sobel_y < -thresh_y);
mask_neg_y = bwareaopen(mask_neg_y, 20);
img_neg_edge_y = imdilate(mask_neg_y, se);

% Positive y-Gradients (dark to bright) %
mask_pos_y = (img_sobel_y > thresh_y);
mask_pos_y = bwareaopen(mask_pos_y, 20);
img_pos_edge_y = imdilate(mask_pos_y, se);

%%%% If you have no result load the given one %%%%

%load('Solutions_Task_2.mat')

%%%% Visualize Results %%%%
figure(2),imagesc(img_sobel_x); colorbar; colormap hsv; axis off;
figure(3),imagesc(log(1+img_edge_strength_x)); colorbar; axis off;
figure(4),imagesc(img_neg_edge_x); colorbar; colormap gray; axis off;
figure(5),imagesc(img_pos_edge_x); colorbar; colormap gray; axis off;
figure(6),imagesc(img_neg_edge_y); colorbar; colormap gray; axis off;
figure(7),imagesc(img_pos_edge_y); colorbar; colormap gray; axis off;

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Task 3: Segmentation of Door Gap Contour                                %
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%%%% Your code goes here ...

% Extract Vertical Edge candidates
img_sym_x = img_neg_edge_x & img_pos_edge_x;
candidates_x = imclose(img_sym_x, strel('line', 15, 90)); 
candidates_x = bwareaopen(candidates_x, 50); %zu kurze Segmente lösdhen

% Extract Horizontal Edge candidates
% Negativkanten als Basis für beide, für Robustheit
candidates_y = img_neg_edge_y; 
candidates_y = imclose(candidates_y, strel('line', 20, 0)); 
candidates_y = bwareaopen(candidates_y, 100); 

%%%% If you have no result load the given one %%%%

%load('Solutions_Task_3.mat')

%%%% Visualize Results %%%%
figure(8),imagesc(max(max(img_sym_x))-abs(img_sym_x));colorbar; colormap gray;axis off;
figure(9),imagesc(1-candidates_x);colorbar; colormap gray;axis off;
figure(10),imagesc(1-candidates_y);colorbar; colormap gray;axis off

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Task 4: Measuring Lines of the Door Gap                                 %
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%%%% Your code goes here ...

%%%% Find vertical Hough Lines %%%%
[H_x, T_x, R_x] = hough(candidates_x, 'Theta', -10:0.5:10);
%2 stärksten Peaks(linker/rechter Spalt)
P_x = houghpeaks(H_x, 2, 'Threshold', 0.4*max(H_x(:)), 'NHoodSize', [31 31]);
lines_x_struct = houghlines(candidates_x, T_x, R_x, P_x, 'FillGap', 20, 'MinLength', 100);

%->Hesse-Normalform vektor
l_x = zeros(3, 2);
for k = 1:min(2, length(lines_x_struct))
    theta = deg2rad(lines_x_struct(k).theta);
    rho = lines_x_struct(k).rho;
    l_x(:, k) = [cos(theta); sin(theta); -rho];
end

%%%% Find horizontal Hough Lines %%%%
[H_y, T_y, R_y] = hough(candidates_y, 'Theta', [-89.5:0.5:-75, 75:0.5:89.5]);

% oben zwei Kanten -> mehr Peaks, damit der richtige dabei ist
P_y_all = houghpeaks(H_y, 6, 'Threshold', 0.2*max(H_y(:)), 'NHoodSize', [21 21]);
lines_y_candidates = houghlines(candidates_y, T_y, R_y, P_y_all, 'FillGap', 80, 'MinLength', 150);

% Kandidaten sortieren in Oben und Unten basierend auf y-Position
top_candidates = [];
bottom_candidates = [];

for k = 1:length(lines_y_candidates)
    % Berechnung y-Koordinate Bildmitte für Sortierung
    theta = deg2rad(lines_y_candidates(k).theta);
    rho = lines_y_candidates(k).rho;
    % Hesse: x*cos + y*sin = rho => y = (rho - x*cos) / sin
    y_mid = (rho - (N/2) * cos(theta)) / sin(theta);
    
    entry = struct('idx', k, 'y_mid', y_mid, 'rho', rho, 'theta', theta);
    
    if y_mid < M/2
        top_candidates = [top_candidates; entry];
    else
        bottom_candidates = [bottom_candidates; entry];
    end
end

l_y = zeros(3, 2);
current_line_idx = 1;

% Oben: nimmt unterste Linie im oberen Bildbereich (Türspalt)
% Kante Wand/Rahmen ist höher (kleineres y) -> max(y_mid) gesucht
if ~isempty(top_candidates)
    [~, best_idx] = max([top_candidates.y_mid]);
    sel = top_candidates(best_idx);
    l_y(:, current_line_idx) = [cos(sel.theta); sin(sel.theta); -sel.rho];
    current_line_idx = current_line_idx + 1;
end

% Unten: nimmt die stärkste im unteren Bereich
if ~isempty(bottom_candidates)
     sel = bottom_candidates(1); 
     l_y(:, current_line_idx) = [cos(sel.theta); sin(sel.theta); -sel.rho];
end

%%%% If you have no result load the given one %%%%

%load('Solutions_Task_4.mat')
%%%% Visualize Results %%%%
figure(11),imshow(image,'Border','tight');hold on;
for k=1:2,
    plot([round(-(l_x(2,k)+l_x(3,k))/l_x(1,k)); round(-(M*l_x(2,k)+l_x(3,k))/l_x(1,k));],...
    [1,M],...
    'LineWidth',1,'Color','green');hold on;
end
for k=1:2,
plot([1,N],...
    [round(-(l_y(1,k)+l_y(3,k))/l_y(2,k)); round(-(N*l_y(1,k)+l_y(3,k))/l_y(2,k));],... 
    'LineWidth',1,'Color','green');hold on;
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Task 5: Measure and Classify Corner Points                              %
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%%%% Your code goes here ...

% Find left and right door gap lines %
%Abstand vom Ursprung -> links < rechts
[~, idx_x] = sort(abs(l_x(3,:))); 
l_x_left = l_x(:, idx_x(1));
l_x_right = l_x(:, idx_x(2));

% Find up and down door gap lines %
[~, idx_y] = sort(abs(l_y(3,:))); 
l_y_up = l_y(:, idx_y(1));      %kleines Rho(näher an 0) -> oben
l_y_down = l_y(:, idx_y(2));    %großes Rho -> unten

% Find corner points %
% A*x = b für je zwei Geraden lösen 
calc_intersect = @(l1, l2) ( [l1(1) l1(2); l2(1) l2(2)] \ [-l1(3); -l2(3)] )';

lu = calc_intersect(l_x_left, l_y_up);
lb = calc_intersect(l_x_left, l_y_down);
ru = calc_intersect(l_x_right, l_y_up);
rb = calc_intersect(l_x_right, l_y_down);

%%%% If you have no result load the given one %%%%

%load('Solutions_Task_5.mat')
%%%% Visualize Results %%%%
figure(12),imshow(image,'Border','tight');hold on;
plot([round(-(l_x_left(2)+l_x_left(3))/l_x_left(1)); round(-(M*l_x_left(2)+l_x_left(3))/l_x_left(1));],...
    [1,M],...
    'LineWidth',1,'Color','red');hold on;
plot([round(-(l_x_right(2)+l_x_right(3))/l_x_right(1)); round(-(M*l_x_right(2)+l_x_right(3))/l_x_right(1));],...
    [1,M],...
    'LineWidth',1,'Color','green');hold on;
plot([1,N],...
    [round(-(l_y_up(1)+l_y_up(3))/l_y_up(2)); round(-(N*l_y_up(1)+l_y_up(3))/l_y_up(2));],... 
    'LineWidth',1,'Color','red');hold on;
plot([1,N],...
    [round(-(l_y_down(1)+l_y_down(3))/l_y_down(2)); round(-(N*l_y_down(1)+l_y_down(3))/l_y_down(2));],... 
    'LineWidth',1,'Color','green');hold on;
plot(lb(1),lb(2),'ro','MarkerFaceColor','r');hold on;
plot(lu(1),lu(2),'go','MarkerFaceColor','g');hold on;
plot(ru(1),ru(2),'bo','MarkerFaceColor','b');hold on;
plot(rb(1),rb(2),'ko','MarkerFaceColor','k');hold on;
