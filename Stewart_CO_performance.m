%% Stewart Constant Orientation (CO) Performance Matrices

% General Description:
% Iterates the Stewart_performance function over a desired workspace, input
% by the user. Returns matrices of local dexterity and manipulability
% values over the entire desired workspace. To allow data visualization, a
% constant-orientation workspace is utilized.

% Inputs:
% Takes the radius and joint angles of the base and end-effector platforms
% of a Stewart platform as the first four inputs. Angles must be specified
% in degrees, while the radii may be specified in any length unit so long
% as they are consistent.
% Additionally, takes the qrange matrix. This is a 3 column, 3 row matrix.
% Each row represents one of the degrees of freedom of the platform. The
% first row represents the X translational degree of freedom, the second
% the Y degree of freedom, and the third the Z degree of freedom. The 
% first and third columns contain the "edges" of the workspace in the 
% given degree of freedom, and the second column defines the 
% discretization the desired workspace will be integrated over. 
% Thus, the pose matrix qrange is set up as follows:

%   X_limit_1      X_number_of_pts     X_limit_2
%   Y_limit_1      Y_number_of_pts     Y_limit_2
%   Z_limit_1      Z_number_of_pts     Z_limit_2

% Note: for the qrange matrix, the difference between the X_limit entries
% must be divisible by X_discretization, and likewise for the Y and Z
% entries. If this is not done, MATLAB may fail to properly construct the
% DEX and MAN tensors.

% Additionally, the platform geometric parameters will be taken as a
% vector: platformgeom. The platformgeom vector is defined as follows:
% platformgeom = [baseradius baseangle platformradius platformangle]

% Outputs:
% Outputs DEX_tensor and MANI_tensor, tensors containing the local
% dexterity and manipulability values, respectively, at each of the
% locations in the desired constant-orientation workspace.

%% First, define the function and initialize values:

% Initialize the Function
function [GCI, GMI] = Stewart_CO_performance(platformgeom, qrange)

% Initialize the Dexterity and Manipulability Matrices
DEX_tensor = zeros(qrange(1,2), qrange(2,2), qrange(3,2)); % Initializes a 3D array with the proper number of entries in each degree of freedom in the input workspace
MANI_tensor = zeros(qrange(1,2), qrange(2,2), qrange(3,2)); % Initializes a 3D array with the proper number of entries in each degree of freedom in the input workspace

%% Nested Loops to Compute DEX and MAN at each point in the desired workspace

for i = 1:qrange(1,2) % X Loop
   for j = 1:qrange(2,2) % Y Loop
       for k = 1:qrange(3,2) % Z Loop
           [DEX, MANI] = Stewart_performance(platformgeom, [qrange(1,1)+(qrange(1,3)-qrange(1,1))*(i-1)/(qrange(1,2)-1) qrange(2,1)+(qrange(2,3)-qrange(2,1))*(j-1)/(qrange(2,2)-1) qrange(3,1)+(qrange(3,3)-qrange(3,1))*(k-1)/(qrange(3,2)-1) 0 0 0]); % Get DEX and MANI values at the point of interest
           DEX_tensor(i,j,k) = DEX;
           MANI_tensor(i,j,k) = MANI;
           % Testing to See How Points Are Being Generated
           % qrange(1,1)+(qrange(1,3)-qrange(1,1))*(i-1)/(qrange(1,2)-1)
           % qrange(2,1)+(qrange(2,3)-qrange(2,1))*(j-1)/(qrange(2,2)-1)
           % qrange(3,1)+(qrange(3,3)-qrange(3,1))*(k-1)/(qrange(3,2)-1)
       end
   end
end

%% Compute the GCI and GMI
GCI = mean2(DEX_tensor);
GMI = mean2(MANI_tensor);



%% 3D Plot to Visualize DEX and MANI data at Each Point in the Workspace

[X,Y,Z] = meshgrid(qrange(1,1):(qrange(1,3)-qrange(1,1))/(qrange(1,2)-1):qrange(1,3), qrange(2,1):(qrange(2,3)-qrange(2,1))/(qrange(2,2)-1):qrange(2,3), qrange(3,1):(qrange(3,3)-qrange(3,1))/(qrange(3,2)-1):qrange(3,3)); % Creates tensor of Cartesian Coordinates

% Reshape the coordinates and tensor values into vectors
X = X(:);
Y = Y(:);
Z = Z(:);
DEXtensorplot = DEX_tensor(:);  % Flatten the tensors to use as color data
MANItensorplot = MANI_tensor(:); % Flatten the tensors to use as color data

%% Dexterity Scatter Plot
% First, a custom color map
map = [1 1 1;
    0.1 0 0;
    0.3 0 0;
    0.5 0 0.2;
    0.6 0 0.4;
    0.4 0 0.6;
    0.2 0.4 0.4;
    0.1 0.6 0.1;
    0.1 0.8 0.1;
    0 1.0 0];
% Next, an alpha map for making lower values transparent
figure(1)
scatter3(X, Y, Z, 36, DEXtensorplot, 'filled', 'AlphaDataMapping','direct','AlphaData', [0 1]);
alpha color
alpha scaled
colormap(map);  % Modify colormap
colorbar;  % Show the colorbar to map values to colors
axis equal;  % Ensure equal scaling on all axes
title('3D Visualization of Dexterity');
xlabel('X, inches');
ylabel('Y, inches');
zlabel('Z, inches');

%% Manipulability Scatter Plot
figure(2)
scatter3(X, Y, Z, 36, MANItensorplot, 'filled', 'AlphaDataMapping','direct', 'Alphadata', [0 1]);
alpha color
alpha scaled
colormap(map);  % Modify colormap
colorbar;  % Show the colorbar to map values to colors
axis equal;  % Ensure equal scaling on all axes
title('3D Visualization of Manipulability');
xlabel('X, inches');
ylabel('Y, inches');
zlabel('Z, inches');



