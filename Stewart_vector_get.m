%% Stewart Platform Function: Generation of Base/Platform Point Vectors and Length Vectors

% Syntax: takes the radii of the base plate and platform plates as an
% arbitrary unit, and the platform angles (used to generate the offset of
% adjacent points from one another, typically from roughly 5-25 degrees) as
% inputs. Additionally takes the q vector, which is the pose vector
% of the moveable platform's centerpoint, once again in any units so long
% as units are consistent throughout the inputs.
% Then, the arrays bvec and pvec are output. Each of these
% vectors is a length measurement using the unit input into the function.
% bvec is the set of vectors from the baseplate origin to each individual
% base-leg joint. pvec is the set of vectors from the TCP to each
% individual end-effector point (before the rotation matrix is applied).
% This function is used to generate these vectors for various platform
% geometries
%
% Note: for "shared" joint configurations, such as a Stewart 6-3, 3-6, or
% 3-3 configuration, simply input a baseangle or platformangle of 0,
% respectively. For instance, a 6-3 configuration can be simulated by
% inputing platformangle == 0, specificying there should be no angular
% separation between adjacent points on the end-effector platform.

function [bvec, pvec, lvec] = Stewart_vector_get(platformgeom, q)

%% Initializing Values:

% Initialize each of the three outputs to be arrays of the appropriate
% sizes: 
bvec = zeros(3, 6);
pvec = zeros(3, 6);
lvec = zeros(3, 6);

baseplate_origin = [0 0 0]; % Baseplate origin at global origin

radconvert = pi()/180; % Degree-radian conversion factor

basepoint_group_angular_separation = (360/3)*radconvert;

baseangle_math = platformgeom(2)*radconvert/2;
platformangle_math = platformgeom(4)*radconvert/2;

%% Next, Compute all Basepoint Coordinates (bvec)

% For loops to compute all basepoint coordinates
for i =1:2:5
    bvec(1,i) = baseplate_origin(1) + platformgeom(1)*cos(-baseangle_math - (i-1)/2*basepoint_group_angular_separation);
    bvec(2,i) = baseplate_origin(2) + platformgeom(1)*sin(-baseangle_math - (i-1)/2*basepoint_group_angular_separation);
    bvec(3,i) = baseplate_origin(3) + 0;
end

for i = 2:2:6
    bvec(1,i) = baseplate_origin(1) + platformgeom(1)*cos(baseangle_math - (i/2)*basepoint_group_angular_separation);
    bvec(2,i) = baseplate_origin(2) + platformgeom(1)*sin(baseangle_math - (i/2)*basepoint_group_angular_separation);
    bvec(3,i) = baseplate_origin(3) + 0;
end

%% Next, Compute all Platform Points (pvec) (Before Rotation matrix is Applied)

% For loops to compute all platform coordinates
for i =1:2:5
    pvec(1,i) = platformgeom(3)*cos(-60*radconvert + platformangle_math - (i-1)/2*basepoint_group_angular_separation);
    pvec(2,i) = platformgeom(3)*sin(-60*radconvert + platformangle_math - (i-1)/2*basepoint_group_angular_separation);
    pvec(3,i) = 0;
end

for i = 2:2:6
    pvec(1,i) = platformgeom(3)*cos(-60*radconvert - platformangle_math - (i-2)/2*basepoint_group_angular_separation);
    pvec(2,i) = platformgeom(3)*sin(-60*radconvert - platformangle_math - (i-2)/2*basepoint_group_angular_separation);
    pvec(3,i) = 0;
end

%% Next, Define the Rotation Matrix

% First, defining individual angles alpha, beta, and gamma (and converting
% them to radians):
alpha  = q(4)*radconvert;
beta = q(5)*radconvert;
gamma = q(6)*radconvert;

R = [cos(alpha)*cos(beta) -sin(alpha)*cos(gamma) + cos(alpha)*sin(beta)*sin(gamma) sin(alpha)*sin(gamma) + cos(alpha)*sin(beta)*cos(gamma);
sin(alpha)*cos(beta) cos(alpha)*cos(gamma) + sin(alpha)*sin(beta)*sin(gamma) -cos(alpha)*sin(gamma) + sin(alpha)*sin(beta)*cos(gamma);
-sin(beta) cos(beta)*sin(gamma) cos(beta)*cos(gamma)];

% Define the vector tvec as the Cartesian coordinates of the TCP
t = transpose(q(1:3));

%% Finally, Determine Each of the Six Leg Lengths
for i = 1:1:6
    lvec(:,i) = t + R*pvec(:,i) -bvec(:,i);
end

%% To Check the Program, Create a 3D Plot of the Total Platform Geometry

% figure('name', 'Stewart Platform Geometry Visualization')
% view([-37.5 30]) % Set View Angles
% hold on
% 
% %First, Plot the Base Points
% plot3([bvec(1,1) bvec(1,2)], [bvec(2,1) bvec(2,2)], [bvec(3,1) bvec(3,2)], 'Color', [0 0.5 0])
% plot3([bvec(1,2) bvec(1,3)], [bvec(2,2) bvec(2,3)], [bvec(3,2) bvec(3,3)], 'Color', [0 0.5 0])
% plot3([bvec(1,3) bvec(1,4)], [bvec(2,3) bvec(2,4)], [bvec(3,3) bvec(3,4)], 'Color', [0 0.5 0])
% plot3([bvec(1,4) bvec(1,5)], [bvec(2,4) bvec(2,5)], [bvec(3,4) bvec(3,5)], 'Color', [0 0.5 0])
% plot3([bvec(1,5) bvec(1,6)], [bvec(2,5) bvec(2,6)], [bvec(3,5) bvec(3,6)], 'Color', [0 0.5 0])
% plot3([bvec(1,6) bvec(1,1)], [bvec(2,6) bvec(2,1)], [bvec(3,6) bvec(3,1)], 'Color', [0 0.5 0])
% 
% %Then, Plot the Leg Length Vectors
% plot3([bvec(1,1) bvec(1,1)+lvec(1,1)], [bvec(2,1) bvec(2,1)+lvec(2,1)], [bvec(3,1) bvec(3,1)+lvec(3,1)], 'Color', [0.8 0 0])
% plot3([bvec(1,2) bvec(1,2)+lvec(1,2)], [bvec(2,2) bvec(2,2)+lvec(2,2)], [bvec(3,2) bvec(3,2)+lvec(3,2)], 'Color', [0.8 0 0])
% plot3([bvec(1,3) bvec(1,3)+lvec(1,3)], [bvec(2,3) bvec(2,3)+lvec(2,3)], [bvec(3,3) bvec(3,3)+lvec(3,3)], 'Color', [0.8 0 0])
% plot3([bvec(1,4) bvec(1,4)+lvec(1,4)], [bvec(2,4) bvec(2,4)+lvec(2,4)], [bvec(3,4) bvec(3,4)+lvec(3,4)], 'Color', [0.8 0 0])
% plot3([bvec(1,5) bvec(1,5)+lvec(1,5)], [bvec(2,5) bvec(2,5)+lvec(2,5)], [bvec(3,5) bvec(3,5)+lvec(3,5)], 'Color', [0.8 0 0])
% plot3([bvec(1,6) bvec(1,6)+lvec(1,6)], [bvec(2,6) bvec(2,6)+lvec(2,6)], [bvec(3,6) bvec(3,6)+lvec(3,6)], 'Color', [0.8 0 0])
% 
% %Then, Plot the End Effector Platform
% plot3([bvec(1,1)+lvec(1,1) bvec(1,2)+lvec(1,2)], [bvec(2,1)+lvec(2,1) bvec(2,2)+lvec(2,2)], [bvec(3,1)+lvec(3,1) bvec(3,2)+lvec(3,2)], 'Color', [0 0 0.8])
% plot3([bvec(1,2)+lvec(1,2) bvec(1,3)+lvec(1,3)], [bvec(2,2)+lvec(2,2) bvec(2,3)+lvec(2,3)], [bvec(3,2)+lvec(3,2) bvec(3,3)+lvec(3,3)], 'Color', [0 0 0.8])
% plot3([bvec(1,3)+lvec(1,3) bvec(1,4)+lvec(1,4)], [bvec(2,3)+lvec(2,3) bvec(2,4)+lvec(2,4)], [bvec(3,3)+lvec(3,3) bvec(3,4)+lvec(3,4)], 'Color', [0 0 0.8])
% plot3([bvec(1,4)+lvec(1,4) bvec(1,5)+lvec(1,5)], [bvec(2,4)+lvec(2,4) bvec(2,5)+lvec(2,5)], [bvec(3,4)+lvec(3,4) bvec(3,5)+lvec(3,5)], 'Color', [0 0 0.8])
% plot3([bvec(1,5)+lvec(1,5) bvec(1,6)+lvec(1,6)], [bvec(2,5)+lvec(2,5) bvec(2,6)+lvec(2,6)], [bvec(3,5)+lvec(3,5) bvec(3,6)+lvec(3,6)], 'Color', [0 0 0.8])
% plot3([bvec(1,6)+lvec(1,6) bvec(1,1)+lvec(1,1)], [bvec(2,6)+lvec(2,6) bvec(2,1)+lvec(2,1)], [bvec(3,6)+lvec(3,6) bvec(3,1)+lvec(3,1)], 'Color', [0 0 0.8])
% 
% %Finally, Plot the TCP and Origin of the Base Platform
% plot3(q(1),q(2),q(3), 'o', 'Color', [0.5 0.5 0.5], 'LineWidth', 4) % Plotting the TCP
% plot3(0,0,0, 'o', 'Color', [0.5 0.5 0.5], 'LineWidth', 4) % Plotting the Origin
% 
% xlabel('X')
% ylabel('Y')
% zlabel('Z')