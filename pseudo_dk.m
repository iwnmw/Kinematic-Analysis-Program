%% Syntax
% Overall Description:
% Performs a pseudo-direct kinematic operation on an input leg length to
% find the platform's pose when all lengths have that leg length.

% Inputs:
% desired_length: the leg length for which the platform's pose will be
% computed.

% range: a vector of two values that bound the range over which leg lengths
% will be computed. Format: [lower_bound upper_bound]

% platformgeom: an array of platform geometry characteristics. Format:
% [base_radius base_angle platform_radius platform_angle)

% Outputs:
% q_result: the pose the platform has at the given leg length

% summed_error: the total error

%% Initialization of Function and Values

function [q_result, leg_error] = pseudo_dk(desired_length, range, platformgeom)

points_number = 10000; % Number of points to be used in each step
error_vec = zeros(points_number,6); % Vector to store error of each leg at each iteration
error_sum = zeros(points_number,1); % Vector storing total error of all legs at each iteration

%% Main loop
% For loop to iterate over workspace. Goal is to get the error_sum
% vector containing the total leg error at every point so that you can
% then reduce the interval.
for i = 1:points_number
     [bvec, pvec, lvec] = Stewart_vector_get(platformgeom, [0 0 range(1) + (i-1)*abs(range(2)-range(1))/(points_number-1) 0 0 0]);
     leg_magnitudes = [norm(lvec(:,1)) norm(lvec(:,2)) norm(lvec(:,3)) norm(lvec(:,4)) norm(lvec(:,5)) norm(lvec(:,6))]; % Delete this after program is proof tested to reduce computations
     error_vec(i,:) = [abs(leg_magnitudes(1)-desired_length) abs(leg_magnitudes(2)-desired_length) abs(leg_magnitudes(3)-desired_length) abs(leg_magnitudes(4)-desired_length) abs(leg_magnitudes(5)-desired_length) abs(leg_magnitudes(6)-desired_length)];
     error_sum(i) = sum(error_vec(i,:));
end

%% Locate Pose from error_sum Vector
[summed_error, min_index] = min(error_sum);
q_result = [0 0 range(1)+(min_index-1)*abs(range(2)-range(1))/(points_number-1) 0 0 0];
leg_error = summed_error/6;

