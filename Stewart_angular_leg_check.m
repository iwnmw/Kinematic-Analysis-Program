%% Stewart_angular_leg_check() Syntax
% Overall Description: for a given platform geometry, leg geometry
% parameters, and range of pose angles desired,
% Stewart_angular_leg_check() computes the "center pose" of the
% manipulator (the pose at which all actuators are halfway extended, thus
% the pose at which the workspace is as large as possible in either
% direction). Then, from that center pose, the program iterates over the
% entire specified angular workspace and evaluates dexterity and
% manipulability at each point in the workspace. This subroutine DOES
% factor in reachable positions, and positions unreachable by the given
% legs will instantly have a dexterity/manipulability value set to 0.

% Inputs:
% platformgeom: an array of platform geometry characteristics. Format:
% [base_radius base_angle platform_radius platform_angle)

% leginfo: vector of 2 values containing basic geometric information of
% individual platform legs. Format: [rll sl] where rll represents the
% "resting" leg length of a leg (or the length at which the leg is halfway
% extended) and sl represents the stroke length of the leg.

% q_ang_range: the desired angular workspace to be tested. Angles defined
% according to the Z-Y-X convention, so in the order of yaw, pitch, roll.
% All units are in degrees.
% Format:

%   yaw_limit_1      yaw_number_of_points      yaw_limit_2
%  pitch_limit_1    pitch_number_of_points    pitch_limit_2
%   roll_limit_1     roll_number_of_points     roll_limit_2

% Outputs:
% GCI: Global Conditioning Index (represents average dexterity) of platform
% for the specified angular workspace.

% GMI: Global Manipulability Index of platform for the specified angular
% workspace.

% Plots: Outputs plots of dexterity and manipulability at every point in
% the workspace.

%% Definition of the Function and Initializing Values

function [] = Stewart_angular_leg_check(platformgeom, q_ang_range, leginfo)

% Initialize the Dexterity and Manipulability Matrices
DEX_tensor = zeros(q_ang_range(1,2), q_ang_range(2,2), q_ang_range(3,2)); % Initializes a 3D array with the proper number of entries in each degree of freedom in the input workspace
MANI_tensor = zeros(q_ang_range(1,2), q_ang_range(2,2), q_ang_range(3,2)); % Initializes a 3D array with the proper number of entries in each degree of freedom in the input workspace

% Determine CP (Center Pose) of the Platform Given the Resting Leg Lengths
[CP, leg_error] = pseudo_dk(leginfo(1), [0 15], platformgeom);
% Important Note: Range of 0 to 15 Inches Is Used as Default to Check for
% CP over. But This May Need to Be Adjusted if Larger RLL Is Used

% Leg_magnitudes vector and leg_possible_range vector
leg_magnitudes = zeros(1,6); % Stores the magnitudes of all 6 leg length vectors at every point
leg_possible_range = [leginfo(1) - leginfo(2)/2 leginfo(1) + leginfo(2)/2]; % Stores the minimum and maximum possible leg lengths

%% Nested Loops to Compute DEX and MAN at each point in the desired workspace

for i = 1:q_ang_range(1,2) % Yaw Loop
   for j = 1:q_ang_range(2,2) % Pitch Loop
       for k = 1:q_ang_range(3,2) % Roll Loop
           length_possible = 1; % Initialize the length_possible boolean to true every iteration dumb dumb
           % Get lvec at the current point
           [bvec, pvec, lvec] = Stewart_vector_get(platformgeom, [0 0 CP(3) q_ang_range(1,1)+(q_ang_range(1,3)-q_ang_range(1,1))*(i-1)/(q_ang_range(1,2)-1) q_ang_range(2,1)+(q_ang_range(2,3)-q_ang_range(2,1))*(j-1)/(q_ang_range(2,2)-1) q_ang_range(3,1)+(q_ang_range(3,3)-q_ang_range(3,1))*(k-1)/(q_ang_range(3,2)-1)]); % Compute Lvecs at Each Point
           for l = 1:1:6
               leg_magnitudes(1,l) = norm(lvec(:,l)); % Get the magnitude of each l vector and store it in leg_magnitudes matrix
           end
           % Testing
           % fprintf('i index is %d, j index is %d, k index is %d.\n', i, j, k)
           % leg_magnitudes
           % CP
           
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
               [DEX, MANI] = Stewart_performance(platformgeom, [0 0 CP(3) q_ang_range(1,1)+(q_ang_range(1,3)-q_ang_range(1,1))*(i-1)/q_ang_range(1,2) q_ang_range(2,1)+(q_ang_range(2,3)-q_ang_range(2,1))*(j-1)/q_ang_range(2,2) q_ang_range(3,1)+(q_ang_range(3,3)-q_ang_range(3,1))*(k-1)/q_ang_range(3,2)]); % Get DEX and MANI values at the point of interest
               DEX_tensor(i,j,k) = DEX;
               MANI_tensor(i,j,k) = MANI;
           end
        end
    end
end

%% Compute the GCI and GMI
GCI = mean2(DEX_tensor);
GMI = mean2(MANI_tensor);

%% 3D Plot to Visualize DEX and MANI data at Each Point in the Workspace

[gamma,beta,alfa] = meshgrid(q_ang_range(1,1):(q_ang_range(1,3)-q_ang_range(1,1))/(q_ang_range(1,2)-1):q_ang_range(1,3), q_ang_range(2,1):(q_ang_range(2,3)-q_ang_range(2,1))/(q_ang_range(2,2)-1):q_ang_range(2,3), q_ang_range(3,1):(q_ang_range(3,3)-q_ang_range(3,1))/(q_ang_range(3,2)-1):q_ang_range(3,3)); % Creates tensor of Cartesian Coordinates

% Reshape the coordinates and tensor values into vectors
gamma = gamma(:);
beta = beta(:);
alfa = alfa(:);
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
scatter3(gamma, beta, alfa, 36, DEXtensorplot, 'filled', 'AlphaDataMapping','direct','AlphaData', [0 1]);
alpha color
alpha scaled
colormap(map);  % Modify colormap
colorbar;  % Show the colorbar to map values to colors
axis equal;  % Ensure equal scaling on all axes
title('3D Visualization of Dexterity');
xlabel('Yaw, degrees');
ylabel('Pitch, degrees');
zlabel('Roll, degrees');

%% Manipulability Scatter Plot
figure(2)
scatter3(gamma, beta, alfa, 36, MANItensorplot, 'filled', 'AlphaDataMapping','direct', 'Alphadata', [0 1]);
alpha color
alpha scaled
colormap(map);  % Modify colormap
colorbar;  % Show the colorbar to map values to colors
axis equal;  % Ensure equal scaling on all axes
title('3D Visualization of Manipulability');
xlabel('Yaw, degrees');
ylabel('Pitch, degrees');
zlabel('Roll, degrees');