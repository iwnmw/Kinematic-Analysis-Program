%% Geometric Parameter Study Post-Test Analysis Script

% Conduct data analysis and visualization on the results of the geometric
% parameter study conducted using the Kinematic Analysis Program.

%% First, Extract Data from Excel into MATLAB Tables

% Initialize file name
filename = "Geometry Parameter Data.xlsx";

% Initialize a matrix to store tables for each combination of angles
tableMatrix = cell(6,6);

% Define the range to read (adjusting based on numRows)
range = sprintf('A1:L12');  % Adjust columns as needed

for i = 1:6
    for j = 1:6
        % Calculate the B and E values based on i and j
        B_value = (i - 1) * 10;  % B(10*(i-1))
        E_value = (j - 1) * 10;  % E(10*(j-1))

        % Create the worksheet name in the format 'B<value>E<value>'
        worksheetName = sprintf('B%dE%d', B_value, E_value);

        % Read the table from the specific worksheet
        tableMatrix{i, j} = readtable(filename, 'Sheet', worksheetName, 'Range', range);
    end
end

%% First 6 Figures: Create a Scatter Plot of Mean Reachable GCI, GMI, and Reachability (mean with respect to DR) Across All Btheta, Etheta Combinations

% First, Initialize a Bunch of Matrices to Populate with the Mean Values
meanCOGCIMatrix = zeros(6, 6);
meanANGGCIMatrix = zeros(6, 6);
meanCOGMIMatrix = zeros(6, 6);
meanANGGMIMatrix = zeros(6, 6);
meanCOReachabilityMatrix = zeros(6, 6);
meanANGReachabilityMatrix = zeros(6, 6);

% Now, populate the initialized matrices
for i = 1:6
    for j = 1:6
        % Calculate the B and E values based on i and j
        B_value = (i - 1) * 10;  % B(10*(i-1))
        E_value = (j - 1) * 10;  % E(10*(j-1))

        % Create the worksheet name in the format 'B<value>E<value>'
        worksheetName = sprintf('B%dE%d', B_value, E_value);

        % Compute Means of Each of the Indexes
        tableOfInterest = tableMatrix{i,j};
        meanCOGCI = mean(tableOfInterest{:, 7}, 'omitnan');  % Column 7 is CO GCI
        meanANGGCI = mean(tableOfInterest{:, 8}, 'omitnan'); % Column 8 is ANG GCI
        meanCOGMI = mean(tableOfInterest{:, 9}, 'omitnan');  % Column 9 is CO GMI
        meanANGGMI = mean(tableOfInterest{:, 10}, 'omitnan'); % Column 10 is ANG GMI
        meanCOReachability = mean(tableOfInterest{:, 11}, 'omitnan');  % Column 11 is CO Reachability
        meanANGReachability = mean(tableOfInterest{:, 12}, 'omitnan'); % Column 12 is ANG Reachability

        % Append Mean Values to the Appropriate Matrix
        meanCOGCIMatrix(i,j) = meanCOGCI;
        meanANGGCIMatrix(i,j) = meanANGGCI;
        meanCOGMIMatrix(i,j) = meanCOGMI;
        meanANGGMIMatrix(i,j) = meanANGGMI;
        meanCOReachabilityMatrix(i,j) = meanCOReachability;
        meanANGReachabilityMatrix(i,j) = meanANGReachability;  % Fixed indexing
    end
end

%% Generate Scatter Plots for Each of the Mean Matrices

% Create a grid of Btheta and Etheta values
[Btheta, Etheta] = meshgrid(0:10:50, 0:10:50);

% Create a new figure for the scatter plots
figure;

% Define the matrices and titles for each scatter plot
matrices = {meanCOGCIMatrix, meanANGGCIMatrix, meanCOGMIMatrix, meanANGGMIMatrix, meanCOReachabilityMatrix, meanANGReachabilityMatrix};
titles = {'Constant Orientation Mean GCI', 'Angular Mean GCI', 'Constant Orientation Mean GMI', 'Angular Mean GMI', 'Constant Orientation Mean Reachability', 'Angular Mean Reachability'};
colorbarlabels = {'Mean GCI', 'Mean GCI', 'Mean GMI', 'Mean GMI', 'Mean Reachability (%)', 'Mean Reachability (%)'};
% Define a custom colormap that goes from red to green
cmap = [1.0 0 0; 
    1.0 0.25 0;
    1.0 0.5 0;
    1.0 0.75 0;
    1.0 1.0 0;
    0.75 1.0 0;
    0.5 1.0 0;
    0.25 1.0 0;
    0 1.0 0;
    0 1.0 0.25;
    0 1.0 0.5;
    0 1.0 0.75;
    0 1.0 1.0;
    0 0.75 1.0;
    0 0.5 1.0;
    0 0.25 1.0;
    0 0 1.0];
    
% Loop to create scatter plots for each matrix
for k = 1:6
    subplot(2, 3, k);  % Create a 2x3 grid for the 6 scatter plots
    
    % Get the current matrix to plot
    currentMatrix = matrices{k};
    
    % Create the scatter plot
    scatter(Btheta(:), Etheta(:), 100, currentMatrix(:), 'filled');
    
    % Add labels, title, and color bar
    xlabel('Btheta, degrees');
    ylabel('Etheta, degrees');
    title(titles{k});
    
    % Set the colormap to your figure
    colormap(cmap);
    
    cb = colorbar; % Get colorbar handle
    ylabel(cb, colorbarlabels{k});
end

% Set a title for the entire figure
sgtitle('Scatter Plots of Mean Values for GCI, GMI, and Reachability');

%% Second Figure with Subplots: Basically Last Figure, but 3D and Doesn't Include Means but Just Performance Specs at Every Diameter Ratio

% Initialize Tensors for Storing Each Performance Parameter Values

COGCITensor = zeros(6,6,11);
ANGGCITensor = zeros(6,6,11);
COGMITensor = zeros(6,6,11);
ANGGMITensor = zeros(6,6,11);
COReachabilityTensor = zeros(6,6,11);
ANGReachabilityTensor = zeros(6,6,11);

% Now, populate the initialized tensors
for i = 1:6
    for j = 1:6
        for k = 1:11
            % Calculate B, E, and DR values based on i, j, and k
            B_value = (i - 1) * 10;
            E_value = (j - 1) * 10;
            DR_value = (k-1)*0.1 + 0.5;

            % Create the worksheet name in the format 'B<value>E<value>'
            worksheetName = sprintf('B%dE%d', B_value, E_value);

            % Update Tensor Values
            tableOfInterest = tableMatrix{i,j};
            COGCITensor(i,j,k) = tableOfInterest{k,7};
            ANGGCITensor(i,j,k) = tableOfInterest{k,8};
            COGMITensor(i,j,k) = tableOfInterest{k,9};
            ANGGMITensor(i,j,k) = tableOfInterest{k,10};
            COReachabilityTensor(i,j,k) = tableOfInterest{k,11};
            ANGReachabilityTensor(i,j,k) = tableOfInterest{k,12};
        end
    end
end


% Create the grid:
[Btheta, Etheta, DR] = meshgrid(0:10:50, 0:10:50, 0.5:0.1:1.5);

% Reshape vectors and tensors for scatter plotting:
Btheta = Btheta(:);
Etheta = Etheta(:);
DR = DR(:);
COGCITensor = COGCITensor(:);
ANGGCITensor = ANGGCITensor(:);
COGMITensor = COGMITensor(:);
ANGGMITensor = ANGGMITensor(:);
COReachabilityTensor = COReachabilityTensor(:);
ANGReachabilityTensor = ANGReachabilityTensor(:);

% Define Matrices, Titles, and Labels for Each Scatter Plot
matrices = {COGCITensor, ANGGCITensor, COGMITensor, ANGGMITensor, COReachabilityTensor, ANGReachabilityTensor};
titles = {'Constant Orientation GCI', 'Angular GCI', 'Constant Orientation GMI', 'Angular GMI', 'Constant Orientation Reachability', 'Angular Reachability'};
colorbarlabels = {'GCI', 'GCI', 'GMI', 'GMI', 'Reachability (%)', 'Reachability (%)'};


% Create a new figure:
figure;

% Loop to create scatter plots for each matrix
for k = 1:6
    subplot(2, 3, k);  % Create a 2x3 grid for the 6 scatter plots
    
    % Get the current matrix to plot
    currentMatrix = matrices{k};
    
    % Create the scatter plot
    scatter3(Btheta(:), Etheta(:), DR, 24, currentMatrix(:), 'filled');
    
    % Add labels, title, and color bar
    xlabel('Btheta, degrees');
    ylabel('Etheta, degrees');
    zlabel('Diameter Ratio')
    title(titles{k});
    
    % Set the colormap to your figure
    colormap(cmap);
    
    cb = colorbar; % Get colorbar handle
    ylabel(cb, colorbarlabels{k});

    % Other Miscellaneous Plot Qualities
    alpha color
    xlim([0 50]);
    ylim([0 50]);
    zlim([0.5 1.5]);

end

% Set a title for the entire figure
sgtitle('Scatter Plots of Values for GCI, GMI, and Reachability');





%% Third Figure with Subplots: A Bunch of Variations with Respect to Diameter Ratio

figure;

% Initialize arrays to store results for plotting
diameterRatios = [];  % To store the diameter ratios
minIdealHeights = []; % To store the corresponding minimum ideal heights
Btheta_values = [];   % To store the corresponding Btheta values
Etheta_values = [];   % To store the corresponding Etheta values

% Loop through the tableMatrix to calculate the minimum ideal height and diameter ratio
for i = 1:6
    for j = 1:6
        % Calculate the B and E values based on i and j
        B_value = (i - 1) * 10;  % B(10*(i-1))
        E_value = (j - 1) * 10;  % E(10*(j-1))

        % Create the worksheet name in the format 'B<value>E<value>'
        worksheetName = sprintf('B%dE%d', B_value, E_value);

        % Extract the table for this Btheta, Etheta combination
        tableOfInterest = tableMatrix{i,j};

        % Find the minimum ideal height (column 2) and the corresponding indices
        minHeight = min(tableOfInterest{:, 2});  % Minimum value in column 2 (ideal height)
        minIdx = find(tableOfInterest{:, 2} == minHeight);  % Find all indices where the minimum occurs

        % Calculate the average diameter ratio for all these indices
        correspondingDiameterRatios = tableOfInterest{minIdx, 1};  % Diameter ratios for these indices
        avgDiameterRatio = mean(correspondingDiameterRatios);  % Average diameter ratio

        % Store the results
        diameterRatios = [diameterRatios; avgDiameterRatio];
        minIdealHeights = [minIdealHeights; minHeight];
        Btheta_values = [Btheta_values; B_value];
        Etheta_values = [Etheta_values; E_value];
    end
end

% Now that we have the data, let's plot it

% Now, Analyze the Location of Minimum Ideal Height With Respect to Btheta and Etheta
subplot(3, 3, 1); % 1st subplot
% Scatter plot of Diameter Ratio vs Btheta (or Etheta) based on Minimum Ideal Height
scatter(Btheta_values, Etheta_values, 100, diameterRatios, 'filled');
xlabel('Btheta');
ylabel('Etheta');
title('Approximate Diameter Ratio at Which Minimum Ideal Height is Achieved');
colorbar; % Color scale for the points

% Alternatively, create a histogram of diameter ratios corresponding to the minimum ideal height
% figure;
% histogram(diameterRatios, 10);  % Number of bins is 10, you can adjust this
% xlabel('Diameter Ratio');
% ylabel('Frequency');
% title('Histogram of Diameter Ratios (Corresponding to Minimum Ideal Height)');

%% Now, Analyze the Location of Maximum CO Reachability With Respect to Btheta and Etheta

% Initialize arrays to store results for plotting
diameterRatios = [];  % To store the diameter ratios
maxCOReachabilities = []; % To store the corresponding minimum ideal heights
Btheta_values = [];   % To store the corresponding Btheta values
Etheta_values = [];   % To store the corresponding Etheta values

% Loop through the tableMatrix to calculate the minimum ideal height and diameter ratio
for i = 1:6
    for j = 1:6
        % Calculate the B and E values based on i and j
        B_value = (i - 1) * 10;  % B(10*(i-1))
        E_value = (j - 1) * 10;  % E(10*(j-1))

        % Create the worksheet name in the format 'B<value>E<value>'
        worksheetName = sprintf('B%dE%d', B_value, E_value);

        % Extract the table for this Btheta, Etheta combination
        tableOfInterest = tableMatrix{i,j};

        % Find the minimum ideal height (column 2) and the corresponding indices
        maxCOR = max(tableOfInterest{:, 11});  % Maximum Value in Column 11 (CO Reachability)
        maxIdx = find(tableOfInterest{:, 11} == maxCOR);  % Find all indices where the maximum occurs

        % Calculate the average diameter ratio for all these indices
        correspondingDiameterRatios = tableOfInterest{maxIdx, 1};  % Diameter ratios for these indices
        avgDiameterRatio = mean(correspondingDiameterRatios);  % Average diameter ratio

        % Store the results
        diameterRatios = [diameterRatios; avgDiameterRatio];
        maxCOReachabilities = [maxCOReachabilities; maxCOR];
        Btheta_values = [Btheta_values; B_value];
        Etheta_values = [Etheta_values; E_value];
    end
end

subplot(3, 3, 2); % 2nd subplot
% Scatter plot of Diameter Ratio vs Btheta (or Etheta) based on Maximum CO Reachability
scatter(Btheta_values, Etheta_values, 100, diameterRatios, 'filled');
xlabel('Btheta');
ylabel('Etheta');
title('Approximate Diameter Ratio at Which Maximum CO Reachability is Achieved');
colorbar; % Color scale for the points

%% Now, Analyze the Location of Maximum ANG Reachability With Respect to Btheta and Etheta

% % % Initialize arrays to store results for plotting
% diameterRatios = [];  % To store the diameter ratios
% maxANGReachabilities = []; % To store the corresponding maximum reachabilities
% Btheta_values = [];   % To store the corresponding Btheta values
% Etheta_values = [];   % To store the corresponding Etheta values
% 
% % % Loop through the tableMatrix to calculate the maximum angular
% % % reachabilities and corresponding diameter ratios
% for i = 1:6
%     for j = 1:6
%         % Calculate the B and E values based on i and j
%         B_value = (i - 1) * 10;  % B(10*(i-1))
%         E_value = (j - 1) * 10;  % E(10*(j-1))
% 
%         % Create the worksheet name in the format 'B<value>E<value>'
%         worksheetName = sprintf('B%dE%d', B_value, E_value);
% 
%         % Extract the table for this Btheta, Etheta combination
%         tableOfInterest = tableMatrix{i,j};
% 
%         % Find the minimum ideal height (column 2) and the corresponding indices
%         maxANGR = max(tableOfInterest{:, 12});  % Maximum Value in Column 12 (ANG Reachability)
%         maxIdx = find(tableOfInterest{:, 12} == maxANGR);  % Find all indices where the maximum occurs
% 
%         % Calculate the average diameter ratio for all these indices
%         correspondingDiameterRatios = tableOfInterest{maxIdx, 1};  % Diameter ratios for these indices
%         avgDiameterRatio = mean(correspondingDiameterRatios);  % Average diameter ratio
% 
%         % Store the results
%         diameterRatios = [diameterRatios; avgDiameterRatio];
%         maxANGReachabilities = [maxCOReachabilities; maxANGR];
%         Btheta_values = [Btheta_values; B_value];
%         Etheta_values = [Etheta_values; E_value];
%     end
% end
% 
% subplot(3, 3, 3); % 3rd subplot
% % Scatter plot of Diameter Ratio vs Btheta (or Etheta) based on Maximum ANG Reachability
% scatter(Btheta_values, Etheta_values, 100, diameterRatios, 'filled');
% xlabel('Btheta');
% ylabel('Etheta');
% title('Approximate Diameter Ratio at Which Maximum ANG Reachability is Achieved');
% colorbar; % Color scale for the points

%% Now, Analyze the Location of Maximum CO GCI With Respect to Btheta and Etheta

% Initialize arrays to store results for plotting
diameterRatios = [];  % To store the diameter ratios
maxCOGCIs = []; % To store the corresponding minimum ideal heights
Btheta_values = [];   % To store the corresponding Btheta values
Etheta_values = [];   % To store the corresponding Etheta values

% Loop through the tableMatrix to calculate the minimum ideal height and diameter ratio
for i = 1:6
    for j = 1:6
        % Calculate the B and E values based on i and j
        B_value = (i - 1) * 10;  % B(10*(i-1))
        E_value = (j - 1) * 10;  % E(10*(j-1))

        % Create the worksheet name in the format 'B<value>E<value>'
        worksheetName = sprintf('B%dE%d', B_value, E_value);

        % Extract the table for this Btheta, Etheta combination
        tableOfInterest = tableMatrix{i,j};

        % Find the minimum ideal height (column 2) and the corresponding indices
        maxCOGCI = max(tableOfInterest{:, 7});  % Maximum Value in Column 11 (CO Reachability)
        maxIdx = find(tableOfInterest{:, 7} == maxCOGCI);  % Find all indices where the maximum occurs

        % Calculate the average diameter ratio for all these indices
        correspondingDiameterRatios = tableOfInterest{maxIdx, 1};  % Diameter ratios for these indices
        avgDiameterRatio = mean(correspondingDiameterRatios);  % Average diameter ratio

        % Store the results
        diameterRatios = [diameterRatios; avgDiameterRatio];
        maxCOGCIs = [maxCOGCIs; maxCOGCI];
        Btheta_values = [Btheta_values; B_value];
        Etheta_values = [Etheta_values; E_value];
    end
end

subplot(3, 3, 3); % 3rd subplot
% Scatter plot of Diameter Ratio vs Btheta (or Etheta) based on Maximum CO GCI
scatter(Btheta_values, Etheta_values, 100, diameterRatios, 'filled');
xlabel('Btheta');
ylabel('Etheta');
title('Approximate Diameter Ratio at Which Maximum CO GCI is Achieved');
colorbar; % Color scale for the points

%% Now, Analyze the Location of Maximum ANG GCI With Respect to Btheta and Etheta

% Initialize arrays to store results for plotting
diameterRatios = [];  % To store the diameter ratios
maxANGGCIs = []; % To store the corresponding minimum ideal heights
Btheta_values = [];   % To store the corresponding Btheta values
Etheta_values = [];   % To store the corresponding Etheta values

% Loop through the tableMatrix to calculate the minimum ideal height and diameter ratio
for i = 1:6
    for j = 1:6
        % Calculate the B and E values based on i and j
        B_value = (i - 1) * 10;  % B(10*(i-1))
        E_value = (j - 1) * 10;  % E(10*(j-1))

        % Create the worksheet name in the format 'B<value>E<value>'
        worksheetName = sprintf('B%dE%d', B_value, E_value);

        % Extract the table for this Btheta, Etheta combination
        tableOfInterest = tableMatrix{i,j};

        % Find the minimum ideal height (column 2) and the corresponding indices
        maxANGGCI = max(tableOfInterest{:, 8});  % Maximum Value in Column 11 (CO Reachability)
        maxIdx = find(tableOfInterest{:, 8} == maxANGGCI);  % Find all indices where the maximum occurs

        % Calculate the average diameter ratio for all these indices
        correspondingDiameterRatios = tableOfInterest{maxIdx, 1};  % Diameter ratios for these indices
        avgDiameterRatio = mean(correspondingDiameterRatios);  % Average diameter ratio

        % Store the results
        diameterRatios = [diameterRatios; avgDiameterRatio];
        maxANGGCIs = [maxANGGCIs; maxANGGCI];
        Btheta_values = [Btheta_values; B_value];
        Etheta_values = [Etheta_values; E_value];
    end
end

subplot(3, 3, 4); % 4th subplot
% Scatter plot of Diameter Ratio vs Btheta (or Etheta) based on Maximum ANG GCI
scatter(Btheta_values, Etheta_values, 100, diameterRatios, 'filled');
xlabel('Btheta');
ylabel('Etheta');
title('Approximate Diameter Ratio at Which Maximum ANG GCI is Achieved');
colorbar; % Color scale for the points

%% Now, Analyze the Location of Maximum CO GMI With Respect to Btheta and Etheta

% Initialize arrays to store results for plotting
diameterRatios = [];  % To store the diameter ratios
maxCOGMIs = []; % To store the corresponding minimum ideal heights
Btheta_values = [];   % To store the corresponding Btheta values
Etheta_values = [];   % To store the corresponding Etheta values

% Loop through the tableMatrix to calculate the minimum ideal height and diameter ratio
for i = 1:6
    for j = 1:6
        % Calculate the B and E values based on i and j
        B_value = (i - 1) * 10;  % B(10*(i-1))
        E_value = (j - 1) * 10;  % E(10*(j-1))

        % Create the worksheet name in the format 'B<value>E<value>'
        worksheetName = sprintf('B%dE%d', B_value, E_value);

        % Extract the table for this Btheta, Etheta combination
        tableOfInterest = tableMatrix{i,j};

        % Find the minimum ideal height (column 2) and the corresponding indices
        maxCOGMI = max(tableOfInterest{:, 9});  % Maximum Value in Column 11 (CO Reachability)
        maxIdx = find(tableOfInterest{:, 9} == maxCOGMI);  % Find all indices where the maximum occurs

        % Calculate the average diameter ratio for all these indices
        correspondingDiameterRatios = tableOfInterest{maxIdx, 1};  % Diameter ratios for these indices
        avgDiameterRatio = mean(correspondingDiameterRatios);  % Average diameter ratio

        % Store the results
        diameterRatios = [diameterRatios; avgDiameterRatio];
        maxCOGMIs = [maxCOGMIs; maxCOGMI];
        Btheta_values = [Btheta_values; B_value];
        Etheta_values = [Etheta_values; E_value];
    end
end

subplot(3, 3, 5); % 5th subplot
% Scatter plot of Diameter Ratio vs Btheta (or Etheta) based on Maximum CO GMI
scatter(Btheta_values, Etheta_values, 100, diameterRatios, 'filled');
xlabel('Btheta');
ylabel('Etheta');
title('Approximate Diameter Ratio at Which Maximum CO GMI is Achieved');
colorbar; % Color scale for the points

%% Now, Analyze the Location of Maximum ANG GMI With Respect to Btheta and Etheta

% Initialize arrays to store results for plotting
diameterRatios = [];  % To store the diameter ratios
maxANGGMIs = []; % To store the corresponding minimum ideal heights
Btheta_values = [];   % To store the corresponding Btheta values
Etheta_values = [];   % To store the corresponding Etheta values

% Loop through the tableMatrix to calculate the minimum ideal height and diameter ratio
for i = 1:6
    for j = 1:6
        % Calculate the B and E values based on i and j
        B_value = (i - 1) * 10;  % B(10*(i-1))
        E_value = (j - 1) * 10;  % E(10*(j-1))

        % Create the worksheet name in the format 'B<value>E<value>'
        worksheetName = sprintf('B%dE%d', B_value, E_value);

        % Extract the table for this Btheta, Etheta combination
        tableOfInterest = tableMatrix{i,j};

        % Find the minimum ideal height (column 2) and the corresponding indices
        maxANGGMI = max(tableOfInterest{:, 9});  % Maximum Value in Column 11 (CO Reachability)
        maxIdx = find(tableOfInterest{:, 9} == maxANGGMI);  % Find all indices where the maximum occurs

        % Calculate the average diameter ratio for all these indices
        correspondingDiameterRatios = tableOfInterest{maxIdx, 1};  % Diameter ratios for these indices
        avgDiameterRatio = mean(correspondingDiameterRatios);  % Average diameter ratio

        % Store the results
        diameterRatios = [diameterRatios; avgDiameterRatio];
        maxANGGMIs = [maxANGGMIs; maxANGGMI];
        Btheta_values = [Btheta_values; B_value];
        Etheta_values = [Etheta_values; E_value];
    end
end

subplot(3, 3, 6); % 6th subplot
% Scatter plot of Diameter Ratio vs Btheta (or Etheta) based on Maximum ANG GMI
scatter(Btheta_values, Etheta_values, 100, diameterRatios, 'filled');
xlabel('Btheta');
ylabel('Etheta');
title('Approximate Diameter Ratio at Which Maximum ANG GMI is Achieved');
colorbar; % Color scale for the points
