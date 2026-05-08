%% Stewart_leg_check: Performs the Functions of Stewart_CO_performance_matrices, but Evaluates the Magnitudes of the Leg Length Vector Magnitudes at Every Point, and Ensures Each Position is Possible

% Syntax:
% Inputs:
%    platformgeom: vector of 4 values containing basic geometric
% information of the platform being analyzed. Format: [baseradius,
% baseangle, platformradius, platformangle]. All angles must be in units of
% degrees, and length units may be in any unit of your choosing, so long as
% they are consistent through all inputs.
%    qrange: a 3x3 matrix representing the desired workspace to be
% analyzed. Follows the following syntax:
%   X_limit_1      X_discretization      X_limit_2
%   Y_limit_1      Y_discretization      Y_limit_2
%   Z_limit_1      Z_discretization      Z_limit_2
% Note: for the qrange matrix, the difference between the X_limit entries
% must be divisible by X_discretization, and likewise for the Y and Z
% entries. If this is not done, MATLAB may fail to properly construct the
% DEX and MAN tensors.
%    leginfo: vector of 2 values containing basic geometric information of
% individual platform legs. Format: [rll sl] where rll represents the
% "resting" leg length of a leg (or the length at which the leg is halfway
% extended) and sl represents the stroke length of the leg.

% Outputs:
%    DEX_tensor: 3D tensor, the size of which represents the workspace being
% analyzed. Each value represents the dexterity of the platform at that
% point in the workspace. A value of 0 represents either a singular value
% or (more likely) an unreachable value based on the leg length
% parameters provided.
%    MANI_tensor: 3D tensor, the size of which represents the workspace being
% analyzed. Each value represents the dexterity of the platform at that
% point in the workspace. A value of 0 represents either a singular value
% or (more likely) an unreachable value based on the leg length
% parameters provided.

function [] = Stewart_CO_leg_check(platformgeom, qrange, leginfo)

%% Initializing Values: 

% Dexterity and Manipulability Matrices
DEX_tensor = zeros(qrange(1,2), qrange(2,2), qrange(3,2)); % Initializes a 3D array with the proper number of entries in each degree of freedom in the input workspace
MANI_tensor = zeros(qrange(1,2), qrange(2,2), qrange(3,2)); % Initializes a 3D array with the proper number of entries in each degree of freedom in the input workspace

% Leg_magnitudes vector and leg_possible_range vector
leg_magnitudes = zeros(1,6); % Stores the magnitudes of all 6 leg length vectors at every point
leg_possible_range = [leginfo(1) - leginfo(2)/2 leginfo(1) + leginfo(2)/2]; % Stores the minimum and maximum possible leg lengths

%% Iterate over Workspace, Checking Leg Lengths at Each Point
for i = 1:qrange(1,2) % X Loop
   for j = 1:qrange(2,2) % Y Loop
       for k = 1:qrange(3,2) % Z Loop
           length_possible = 1; % Initialize the length_possible boolean to true every iteration dumb dumb
           % Get lvec at the current point
           [bvec, pvec, lvec] = Stewart_vector_get(platformgeom, [qrange(1,1)+(qrange(1,3)-qrange(1,1))*(i-1)/(qrange(1,2)-1) qrange(2,1)+(qrange(2,3)-qrange(2,1))*(j-1)/(qrange(2,2)-1) qrange(3,1)+(qrange(3,3)-qrange(3,1))*(k-1)/(qrange(3,2)-1) 0 0 0]);
           for l = 1:1:6
               leg_magnitudes(1,l) = norm(lvec(:,l)); % Get the magnitude of each l vector and store it in leg_magnitudes matrix
           end
           % Testing
           %fprintf('i index is %d, j index is %d, k index is %d.\n', i, j, k)
           %leg_magnitudes
           
           % If a single length vector has a magnitude outside the possible
           % range, set DEX and MANI to 0 at that i,j,k, set the
           % length_possible boolean to false, and break.
           for l = 1:1:6
               if leg_magnitudes(1,l) < leg_possible_range(1) || leg_magnitudes(1,l) > leg_possible_range(2)
                   length_possible = 0;
                   DEX_tensor(i,j,k) = 0;
                   MANI_tensor(i,j,k) = 0;
                   break
               end
           end
           % If the length_possible boolean hasn't been reset, compute DEX
           % and MANI normally
           if length_possible == 1
               [DEX, MANI] = Stewart_performance(platformgeom, [qrange(1,1)+(qrange(1,3)-qrange(1,1))*(i-1)/qrange(1,2) qrange(2,1)+(qrange(2,3)-qrange(2,1))*(j-1)/qrange(2,2) qrange(3,1)+(qrange(3,3)-qrange(3,1))*(k-1)/qrange(3,2) 0 0 0]);
               DEX_tensor(i,j,k) = DEX;
               MANI_tensor(i,j,k) = MANI;
           end
        end
    end
end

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
    0.2 0 0;
    0.3 0 0;
    0.4 0.2 0;
    0.5 0.3 0;
    0.5 0.4 0;
    0.5 0.6 0;
    0.4 0.8 0;
    0.3 1.0 0];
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