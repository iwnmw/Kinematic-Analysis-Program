%% Stewart Performance Estimation

% Inputs:
% Takes the radius and joint angles of the base and end-effector platforms
% of a Stewart platform as the first four inputs (input as an array, platformgeom). Angles must be specified
% in degrees, while the radii may be specified in any length unit so long
% as they are consistent. Additionally takes the pose vector, q as an
% input, which is a 6 column, 1 row vector, where columns 1-3 are the X, Y,
% and Z Cartesian coordinates of the tool center point (TCP) and columns
% 4-6 are the angles of the platform according to the Z-Y-X convention
% (yaw, pitch, and roll, in that order).

% Outputs: Local dexterity and manipulability values at the specified
% platform pose (both are unitless quantities)

function [DEX, MANI] = Stewart_performance(platformgeom, q)

%% Calling Previously made Functions
[bvec, pvec, lvec] = Stewart_vector_get(platformgeom, q);
[J] = Stewart_Jacobian_get(bvec, pvec, lvec, q);

%% Dexterity/Manipulability Calculation
DEX = 1/cond(J);
MANI = abs(det(J));