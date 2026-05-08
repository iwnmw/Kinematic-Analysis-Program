# Kinematic Analysis Program (KAP) - User Guide and READ ME

This document exists with two different audiences in mind:

 1) **Users of the KAP.** In other words, people who just to use the KAP to design a Stewart platform.
 2) **Contributors to the KAP.** In other words, people who will work on the KAP in the future to improve it or add additional functionalities.

 The document will be divided up into two major subsections. The first subsection will provide a user-friendly guide for Group 1. The second subsection will provided a detailed description of the KAP's backend and behind-the-scenes functionality for Group 2. Hopefully, this document will enable both easy usage and future contribution to the KAP.

 ## Group 1 - KAP User-Friendly Guide

 To open the KAP, the user must start from the MATLAB workspace. Navigate to whatever directory the file ```KAP2_0.mlapp``` is located in, and run this file. Running this file will open up the MATLAB App Designer workspace with the KAP loaded into this workspace. Click the green "Run" button at the top of this screen to actually run the KAP. This screen, as well as the run button to be pressed, are shown in the snapshot below.

 <p align="center">
  <img src="KAPinAppDesigner.png" alt="KAP in App Designer">
</p>

### KAP Design Screen

 Upon clicking the "Run" button, the KAP screen will be brought up. At first, only the left half of the KAP will be visible. For the visualization to look the best, the user should not maximize the KAP window yet - instead, wait to maximize the window until after the first analysis has been run. I am not sure why this is the case exactly, but GUIs created using MATLAB's App Designer are very finicky and I had a hard time getting the GUI to be robust to maximization. A snapshot of the design screen that will be shown on boot is provided below.

 <p align="center">
  <img src="InitialDesignScreen.png" alt="Design Screen on Boot">
</p>

Several components exist on this design screen. Starting from the bottom of the screen, six groups of numeric entry fields exist. These numeric entry fields allow the user to specify the workspace (i.e. range of motion) to analyze the platform's performance over in each of the six degrees of freedom (DOF) - X, Y, and Z translations (a.k.a. surge, sway, and heave, respectively) and roll, pitch, and yaw angles. In each degree of freedom, the user may specify a maximum and minimum value  to analyze in that DOF as well as the total number of points to analyze in that DOF. The workspace will be discretized into however many points the user specifies between the two extreme values the user specifies. If some DOF are of greater interest than others, this allows the user to possibly analyze a finer discretization in those critical DOF. 

As a note, the KAP is unitless. It is assumed that all translational units are the same. So, keep this in mind when designing a Stewart platform, and don't mix units.

Additionally, the box labelled "Analysis Type" allows the user to select whether dexterity or manipulability will be analyzed across the specified workspace. Both dexterity and manipulability are kinematic performance parameters, defining how effectively the manipulator is capable of moving at each point in the specified workspace. Dexterity is a representation of the degree of isotropy of available motion at each point in the workspace. Dexterity is the most commonly used kinematic performance parameter in robotics applications and is the default selected parameter. Manipulability is another kinematic performance parameter that may be analyzed as well, representing the velocity transmissibility from the actuators to the end-effector. Both of these parameters can be read about in more detail in the author's Master's Thesis: A Novel Hybrid Robotic Manipulator for Wave Motion Simulation, and are also well-documented in the academic literature on robotics.

Directly above the "Analysis Type" box, seven numeric entry fields can be used to specify the geometric design of the Stewart platform. The top four parameters, under the heading "Platform Geometry," define the joint placements on the two platforms. For traditional, single-circle Stewart platforms, only two geometric parameters define the placement of joints on each platform.The following diagram illustrates the placement of joints on one of the individual platforms.

 <p align="center">
  <img src="designParameters.png" alt="Design Parameters Visualization">
</p>

 For each platform, all six joints are placed on a single group in three pairs. A 120&deg; angular offset exists between the joint pairs. Additionally, another angular offset specifies the angular separation between joints in a pair. This angular offset between joints in a single joint pair is known as the "base angle" $\theta_B$ on the base platform and the "platform angle" $\theta_P$ on the end-effector platform. Moreover, all joints are placed on a single inscribed circle for each platform. The radius of this circle on the base platform is simply known as the "base radius" $r_B$ and the radius of this circle on the end-effector platform is simply the "platform radius" $r_P$. For a traditional, single-circle Stewart platform configuration, these four platforms fully define the joint placements of the Stewart platform.

Additionally, actuator geometry must be specified as well. Two main metrics are necessary for defining an actuator geometry: some kind of length metric and a stroke length. To define overall actuator length, "mean length," i.e. the length of the actuator when halfway extended, is employed. Other commonly used length metrics include "closed length" or "extended length." A length metric like this and a stroke length metric fully define actuator geometry (assuming all 6 actuators are identical).

Finally, the "Maximum Height Search" box is actually not a geomtric parameter - it merely defines the maximum height for which the program will search for the "Ideal Performance Height" of the manipulator. If you change the default heave values, just make sure that the "Maximum Height Search" box is set well above the maximum heave value you analyze. Otherwise, this value can remain unchanged.

As you update the geometric design of the Stewart platform, the wireframe visualization in the top-right will update live. Once you have a geometric configuration defined, click the "Run Analysis" button below the wireframe visualization. This will open up the second major screen - the analysis screen.

### KAP Analysis Screen

After the analysis screen is opened, you may maximize the KAP window. Again, I'm not sure why this is, but if you maximize it before, the visualizations will not appear properly. A snapshot of the analysis screen is provided below.

 <p align="center">
  <img src="KAPResults.png" alt="KAP Analysis Screen">
</p>

The most eye-catching and obvious feature of the analysis screen are the four subplots showcasing the kinematic performance of the current manipulator. The top two, fully populated scatter plots are **ideal** performance plots. These plots do not account for positions that are unreachabel due to actuator constraints and simply represent the platform's kinematic performance at every point in the analyzed workspace. Green markers indicate points of high performance while red, transparent markers indicate poorer performance. The bottom two plots, then, are **reachable** performance plots. These plots only plot the performance of positions that are reachable with the currently specified actuators.

The left two scatter plots are **constant orientation** (CO) plots. CO plots hold the three angular translations constant at zero degrees of rotation in all DOF and simply translate the platform through the specified X, Y, and Z workspace. The right two plots are **angular** plots, holding the platform's translational position fixed at the actuators' halfway-extended position and rotating the platform through the specified angular workspace. Performing separate CO and angular analyses like these enables the workspace to be visualized in 3 DOF at a time.

It is wise to compare the ideal performance plots and the actual reachable regions of the current actuator geometry. If the region of best performance in the ideal performance plots is not reachable by the current configuration, then the Stewart platform should most likely be redesigned to make sure that the platform is capable of reaching the regions it performs theoretically best in. The three metrics on the right side of the analysis screen, "Ideal Resting Height," "Actual Resting Height," and "Ideal Mean Actuator Length" define this. The "resting height" of a given platform configuration refers to the height the platform sits at when all actuators are halfway extended - essentially, this height is the center of the platform's workspace. The "Ideal Resting Height" is the resting height the platform should have if it is to be capable of reaching the region of best ideal performance. The "Actual Resting Height" is the actual resting height of the current configuration. If there is a mismatch between the ideal and actual resting height, then the current platform configuration is most likely incapable of reaching the regions where it theoretically exhibits the best performance. If such a mismatch exists, the "Ideal Mean Actuator Length" represents the mean actuator length at which the actual resting height would match the ideal resting height.

These three metrics to the top right of the screen provide the user with feedback on whether the current design can be improved to better align the reachable workspace with the regions of the ideal workspace with the highest performance. In addition to this feedback, the numeric fields at the bottom of the analysis screen provide various scalar measurements of performance. Global averages of kinematic performance (GCI or global conditioning index for dexterity, and GMI or global manipulability index for manipulability) for all four of the four scatter plots are provided. Additionally, raw reachability percentages are provided, providing a single scalar measurement of the percentage of the analyzed workspace that can be reached by the current platform configuration.

In summary, the results screen provides detailed feedback on the current Stewart platform configuration, as well as potential design change recommendations. After examining the results on this screen, the user may easily redesign the platform and analyze another iteration, enabling a fast and interative design of a Stewart platform geometry.

## Group 2 - KAP Contributors Guide

This guide is designed for those who plan to not only use the KAP for the design of a Stewart platform, but to actually contribute to the KAP by refining it or adding additional functionalities. Thus, this guide will walk through the backend of the KAP and describe the different parts and dependencies.

For any app developed in Matlab's App Designer, the app itself is run as a class from the "Code View" screen of the .mlapp file. To see this class, navigate to the Code View screen from the .mlapp file.

A few functions are frequently called within the KAP2_0 class, and these functions reside in the same directory as the ```KAP2_0.mlapp``` file. Before describing the actual functionality of the class itself, these dependencies will first be described.

### pseudo_dk.m

The first dependency, ```pseudo_dk.m``` (pseudo_dk standing for pseudo direct kinematics) used primarily to predict the actual resting height of the Stewart platform (resting height referring to the Z position of the platform when all actuators are halfway extended). In robotics, direct kinematics refers to the process of mapping actuator positions to an end-effector positions (while inverse kinematics involves mapping an end-effector position to the actuator positions required to reach that position). Computing direct kinematics for a Stewart platform manipulator is enormously challenging. Since only the "actual resting height" of a Stewart platform needs to be computed, and no other direct kinematic calculations are necessary, a pseudo-direct, iterative kinematic method that fixes all positions other than the Z translation at 0 is used instead. The method iterates through the specified range of heights (using the "Max. Height Search" parameter from the design screen) and applies inverse kinematics at each step to find the height that puts the linear actuators the closest to their halfway extended position. 

This function further depends on the function ```Stewart_vector_get()``` to compute the Stewart platform inverse kinematics at every step in the iterative, pseudo-direct kinematics proces. ```Stewart_vector_get()``` is described in the next subsection.

### Stewart_vector_get.m

```Stewart_vector_get()``` is a function that takes a vector of platform geometries, ```platformgeom```, and a six DOF platform pose vector, ```q```, and computes three sets of six vectors: ```bvec```, ```pvec```, and ```lvec```. ```bvec``` is the set of six vectors from the center of the base platform to the location of each of the base joints. ```pvec``` is the set of six vectors from the tool center point (TCP), i.e. the center of te end-effector platform, to each of the six spherical joints on the end-effector. Finally, ```lvec```, the most important and widely used set of vectors, computes the vectors defining each of the six legs. If you want to compute the magnitudes of the legs at a given position, you simply compute the magnitude of the six leg vectors at that position.

```Stewart_vector_get()``` has no other dependencies, but **the inverse kinematics of a 6-UPS Stewart platform are hard-coded into the main body of this function.** If you wish to adapt the KAP to another Stewart platform architecture, such as a 6-RUS (rotary actuated) architecture, you must modify the inverse kinematics in this function or create a new version of this function with a different set of inverse kinematic calculations.

### Stewart_Jacobian_get.m

```Stewart_Jacobian_get()``` takes as inputs the ```bvec```, ```pvec```, and ```lvec``` sets of vectors computed by ```Stewart_vector_get()``` as well as the pose ```q``` and returns the Jacobian matrix, ```J``` for the manipulator at the current pose. As a note, the left three columns of the Jacobian must be normalized in some way for kinematic analysis of the Jacobian matrix. The normalization method used is detailed in the original author's thesis, "A Novel Hybrid Manipulator for Wave Motion Simulation."

As another note, **the inverse kinematics of the 6-UPS Stewart platform architecture are also hard-coded into this function's main body.** So, if you want to adapt the KAP to another architecture with different inverse kinematics, you will need to modify this function as well.

### Stewart_performance.m

```Stewart_performance()``` takes the previously used ```platformgeom``` vector as well as the current pose ```q``` and computes the dexterity and manipulability values at the current pose. This function depends on ```Stewart_vector_get()``` and ```Stewart_Jacobian_get()```. Other than the more complex math contained in this function's dependencies, the computation of dexterity and manipulability from these vectors/matrices is quite simple, and the derivations are contained in the original author's thesis. This function should **not** need modified even if another Stewart platform architecture is ever employed.

### KAP2_0 Class Overview

Now, all the dependencies of the KAP2_0 class have been described, and the only thing that remains is to walk through the functionality of the KAP2_0 class itself. Most of the functionalities of the class are pretty effectively described by the function names themselves, so I will only provide a high level overview.

The ```initialize_plot()``` and ```update_plot()``` functions control the wireframe visualization of the Stewart platform architecture on the design screen. ```Stewart_vector_get()``` and ```pseudo_dk()``` are called to compute the necessary vectors and resting height for the current platform design.

By far the most complex function is the ```RunAnalysisButtonPushed()``` function. This employs the Stewart_performance() function (which in turn employs the 6-UPS inverse kinematics) to compute a tensor of dexterity and manipulability positions throughout the specified workspace. Then, all the other computations are computed, including similar tensors for reachability, ideal height computations, visualizations of performance, etc. If the KAP is ever re-made for more complex Stewart platform geometries, minimal changes probably need to be made to this function, as most of the inverse kinematic backend occurs in the various helper functions previously described.

This is a high-level overview of how the KAP backend actually works. Hopefully this is helpful to any future developers! If you ever have any questions, feel free to reach out to me at isaacbwoodward@gmail.com!