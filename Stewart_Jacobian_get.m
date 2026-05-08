%% Stewart Platform Jacobian Function, Stewart_Jacobian_get

% bvec, pvec, and lvec are all sets of vectors (given in a 3x6 matrix
% format). bvec stores position vectors of the legs' attachment points to
% the baseplate. pvec stores position vectors of the legs' attachment
% points to the end-effector plate. lvec stores the six leg vectors. q
% refers to a single vector describing the pose of the end-effector plate
% (contains X, Y, and Z cartesian coordinates of the plate center and then
% yaw, pitch, and roll angles alpha, beta, and gamma in that order). The
% function input consists of these four quantities.

% The function simply outputs the Jacobian matrix of the platform in the
% given pose. This matrix represents a mapping of joint velocities to
% end-effector velocity, and is frequently used to quantify performance of
% a given platform.

function [J] = Stewart_Jacobian_get(bvec, pvec, lvec, q)

%% Initializing Variables

J = zeros(6,6); % Initializing Jacobian Matrix as Empty 6x6

uvec = zeros(3,6); % Initializing uvec, the vector that will store unit
% vectors of leg lengths

radconvert = pi()/180; % Degree-radian conversion factor

rplat = norm(pvec(:,1)); % Defines rplat, the radius of the end-effector
% platform. Used as the characteristic length to nondimensionalize the
% right half of the platform's Jacobian matrix.

%% Creating uvec
for i = 1:1:6
    uvec(:,i) = lvec(:,i)/norm(lvec(:,i)); % Normalizes each column of
    % the lvec matrix by the magnitude of that column
end

%% Creating the Rotation Matrix

% First, defining individual angles alpha, beta, and gamma (and converting
% them to radians):
alpha  = q(4)*radconvert;
beta = q(5)*radconvert;
gamma = q(6)*radconvert;

R = [cos(alpha)*cos(beta) -sin(alpha)*cos(gamma) + cos(alpha)*sin(beta)*sin(gamma) sin(alpha)*sin(gamma) + cos(alpha)*sin(beta)*cos(gamma);
sin(alpha)*cos(beta) cos(alpha)*cos(gamma) + sin(alpha)*sin(beta)*sin(gamma) -cos(alpha)*sin(gamma) + sin(alpha)*sin(beta)*cos(gamma);
-sin(beta) cos(beta)*sin(gamma) cos(beta)*cos(gamma)];

%% Filling Out the Jacobian Matrix

uvectranspose = transpose(uvec); % Storing the transpose of uvec
J(:,1:3) = uvectranspose; % filling in the left half of the Jacobian

% For loop to fill out right half of the Jacobian
for i = 1:1:6
    J(i,4:6) = (1/rplat)*transpose(cross(R*pvec(:,i), uvec(:,i)));
end






