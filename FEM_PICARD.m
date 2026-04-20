%% EVOLUTIONARY RESCUE SIMULATION - CORRECTED VERSION
clear; close all; clc;

%% PARAMETERS
n_realizations = 100;
T_max = 100;
dt = 0.1;

initial_pop = 100;
growth_rate = 0.05;
decline_start = 50;
decline_rate = -0.1;

mutation_rate = 0.01;
beta = 0.2;
V_threat = 10;

%% STORAGE
crisis_times = nan(n_realizations, 1);
fitness_values = zeros(n_realizations, 1);
establishment = zeros(n_realizations, 1);
extinction_times = nan(n_realizations, 1);

fprintf('Running %d realizations...\n', n_realizations);

for r = 1:n_realizations
    V = initial_pop;
    t = 0;
    crisis = false;
    
    % PRE-CRISIS
    while t < T_max && ~crisis
        if t < decline_start
            V = V * (1 + growth_rate * dt);
        else
            V = V * (1 + decline_rate * dt);
        end
        
        if V < V_threat
            crisis = true;
            crisis_times(r) = t;
            V_at_crisis = V;
            break;
        end
        t = t + dt;
    end
    
    if ~crisis
        continue;
    end
    
    % MUTANTS
    N_mut = round(mutation_rate * V_at_crisis);
    if N_mut < 1
        N_mut = 1;
    end
    
    mutant_fitness = exprnd(beta, N_mut, 1);
    X_max = max(mutant_fitness);
    fitness_values(r) = X_max;
    
    % ADJUSTED: Make establishment harder
    lambda_mutant = X_max - 0.15; % Subtract baseline cost
    
    % POST-CRISIS
    V_mutant = V_at_crisis * 0.1; % 10% survive as mutants
    t_post = crisis_times(r);
    extinct = false;
    
    while t_post < T_max && ~extinct
        V_mutant = V_mutant * (1 + lambda_mutant * dt);
        
        if V_mutant < 0.01
            extinct = true;
            extinction_times(r) = t_post;
            establishment(r) = 0;
            break;
        end
        t_post = t_post + dt;
    end
    
    if ~extinct
        establishment(r) = 1;
        extinction_times(r) = T_max;
    end
    
    if mod(r, 10) == 0
        fprintf(' Realization %d/%d\n', r, n_realizations);
    end
end

%% RESULTS SUMMARY
fprintf('\n=== RESULTS ===\n');
fprintf('Crises occurred: %d/%d\n', sum(~isnan(crisis_times)), n_realizations);
fprintf('Mean crisis time: %.2f\n', nanmean(crisis_times));
fprintf('Mean fitness: %.4f\n', mean(fitness_values(fitness_values>0)));
fprintf('Establishment prob: %.3f\n', mean(establishment));

%% POLISHED FIGURE - COPY AND PASTE AFTER YOUR SIMULATION
figure('Position', [100, 100, 1200, 800]);

% 1.1 Crisis times
subplot(2,3,1);
crisis_data = crisis_times(~isnan(crisis_times));
if ~isempty(crisis_data)
    histogram(crisis_data, 20, 'FaceColor', [0.3 0.6 0.9]);
    xlabel('Crisis time');
    ylabel('Frequency');
    title('(a) Crisis Times');
else
    text(0.5, 0.5, 'No crises');
    title('(a) Crisis Times');
end
grid on;

% 1.2 Fitness distribution
subplot(2,3,2);
fdat = fitness_values(fitness_values>0);
if ~isempty(fdat)
    histogram(fdat, 20, 'Normalization', 'pdf', 'FaceColor', [0.3 0.6 0.9]);
    hold on;
    x = linspace(0, max(fdat)*1.2, 100);
    mu = beta * log(mean(mutation_rate * V_threat));
    gumbel = (1/beta) * exp(-(x - mu)/beta) .* exp(-exp(-(x - mu)/beta));
    plot(x, gumbel, 'r-', 'LineWidth', 2);
    xlabel('Fitness X_{max}');
    ylabel('PDF');
    title('(b) Fittest Mutant Fitness');
    legend('Sim', 'Gumbel');
end
grid on;

% 1.3 Establishment outcomes
subplot(2,3,3);
bar([sum(establishment==0), sum(establishment==1)], 'FaceColor', [0.5 0.7 0.3]);
set(gca, 'XTickLabel', {'Extinct', 'Established'});
ylabel('Count');
title('(c) Outcomes');
grid on;

% 1.4 Extinction times
subplot(2,3,4);
ext_idx = ~isnan(extinction_times) & extinction_times < T_max;
if sum(ext_idx) > 0
    histogram(extinction_times(ext_idx) - crisis_times(ext_idx), 20, 'FaceColor', [0.3 0.6 0.9]);
    xlabel('Time to extinction');
    ylabel('Frequency');
    title('(d) Extinction Times');
else
    text(0.5, 0.5, 'No extinctions');
    title('(d) Extinction Times');
end
grid on;

% 1.5 Fitness vs establishment
subplot(2,3,5);
if sum(fitness_values>0) > 0
    plot(fitness_values, establishment, 'o', 'MarkerSize', 6, 'Color', [0.5 0.7 0.3]);
    xlabel('Fitness X_{max}');
    ylabel('Establishment');
    title('(e) Fitness vs Outcome');
    ylim([-0.1 1.1]);
else
    text(0.5, 0.5, 'No data');
    title('(e) Fitness vs Outcome');
end
grid on;

% 1.6 Sample trajectory
subplot(2,3,6);
t_sample = 0:dt:T_max;
V_sample = initial_pop * exp(growth_rate * t_sample);
decline_idx = t_sample > decline_start;
V_sample(decline_idx) = V_sample(decline_idx) .* ...
    exp(decline_rate * (t_sample(decline_idx) - decline_start));
plot(t_sample, V_sample, 'b-', 'LineWidth', 2);
hold on;
plot([0, T_max], [V_threat, V_threat], 'r--', 'LineWidth', 1.5);
xlabel('Time');
ylabel('Population');
title('(f) Sample Trajectory');
legend('Population', 'V_{threat}');
set(gca, 'YScale', 'log');
grid on;

sgtitle('Evolutionary Rescue Simulation Results');

%% STEP 1: ADD SPATIAL GRID - CORRECTED
clear; close all; clc;

%% SPATIAL PARAMETERS
R = 10.0;
N_elements = 50;
N_nodes = N_elements + 1;
r_nodes = linspace(0, R, N_nodes)';

%% ORIGINAL PARAMETERS
n_realizations = 100;
T_max = 100;
dt = 0.1;

initial_pop = 100;
growth_rate = 0.05;
decline_start = 50;
decline_rate = -0.1;

mutation_rate = 0.01;
beta = 0.2;
V_threat = 10;

%% STORAGE
crisis_times = nan(n_realizations, 1);
fitness_values = zeros(n_realizations, 1);
establishment = zeros(n_realizations, 1);
extinction_times = nan(n_realizations, 1);

fprintf('Running %d realizations with spatial grid...\n', n_realizations);

for r = 1:n_realizations
    %% INITIALIZE WITH CORRECT TOTAL POPULATION
    % Create Gaussian profile
    gaussian_profile = exp(-r_nodes.^2 / 2);
    % Normalize so total = initial_pop
    V = initial_pop * gaussian_profile / sum(gaussian_profile);
    V_total = sum(V);
    
    t = 0;
    crisis = false;
    
    % Store first realization's profile for plotting
    if r == 1
        initial_profile = V;
    end
    
    %% PRE-CRISIS
    while t < T_max && ~crisis
        if t < decline_start
            V = V * (1 + growth_rate * dt);
        else
            V = V * (1 + decline_rate * dt);
        end
        
        V_total = sum(V);
        
        if V_total < V_threat
            crisis = true;
            crisis_times(r) = t;
            V_at_crisis = V_total;
            V_profile = V; % Save spatial profile at crisis
            break;
        end
        t = t + dt;
    end
    
    if ~crisis
        continue;
    end
    
    %% MUTANTS
    N_mut = round(mutation_rate * V_at_crisis);
    if N_mut < 1
        N_mut = 1;
    end
    
    mutant_fitness = exprnd(beta, N_mut, 1);
    X_max = max(mutant_fitness);
    fitness_values(r) = X_max;
    lambda_mutant = X_max - 0.15;
    
    %% POST-CRISIS
    V_mutant = V_profile * 0.1; % 10% of each spatial point mutates
    t_post = crisis_times(r);
    extinct = false;
    
    while t_post < T_max && ~extinct
        V_mutant = V_mutant * (1 + lambda_mutant * dt);
        V_mutant_total = sum(V_mutant);
        
        if V_mutant_total < 0.01
            extinct = true;
            extinction_times(r) = t_post;
            establishment(r) = 0;
            break;
        end
        t_post = t_post + dt;
    end
    
    if ~extinct
        establishment(r) = 1;
        extinction_times(r) = T_max;
    end
    
    if mod(r, 10) == 0
        fprintf(' Realization %d/%d\n', r, n_realizations);
    end
end

%% RESULTS
fprintf('\n=== RESULTS ===\n');
fprintf('Crises occurred: %d/%d\n', sum(~isnan(crisis_times)), n_realizations);
fprintf('Mean crisis time: %.2f\n', nanmean(crisis_times));
fprintf('Mean fitness: %.4f\n', mean(fitness_values(fitness_values>0)));
fprintf('Establishment prob: %.3f\n', mean(establishment));

%% FIGURES
figure('Position', [100, 100, 1400, 900]);

% 1.1 Crisis times
subplot(2,4,1);
histogram(crisis_times(~isnan(crisis_times)), 20);
xlabel('Crisis time'); ylabel('Frequency'); 
title('Crisis Times'); grid on;

% 1.2 Fitness distribution
subplot(2,4,2);
fdat = fitness_values(fitness_values>0);
if ~isempty(fdat)
    histogram(fdat, 20, 'Normalization', 'pdf'); hold on;
    x = linspace(0, max(fdat)*1.2, 100);
    mu = beta * log(mean(mutation_rate * V_threat));
    gumbel = (1/beta) * exp(-(x - mu)/beta) .* exp(-exp(-(x - mu)/beta));
    plot(x, gumbel, 'r-', 'LineWidth', 2);
    xlabel('Fitness X_{max}'); ylabel('PDF'); 
    title('Fittest Mutant Fitness');
    legend('Sim', 'Gumbel', 'Location', 'best');
end
grid on;

% 1.3 Establishment outcomes
subplot(2,4,3);
bar([sum(establishment==0), sum(establishment==1)]);
set(gca, 'XTickLabel', {'Extinct', 'Established'});
ylabel('Count'); title('Outcomes'); grid on;

% 1.4 Extinction times
subplot(2,4,4);
ext_idx = ~isnan(extinction_times) & extinction_times < T_max;
if sum(ext_idx) > 0
    histogram(extinction_times(ext_idx) - crisis_times(ext_idx), 20);
    xlabel('Time to extinction'); ylabel('Frequency'); 
    title('Extinction Times');
else
    text(0.5, 0.5, 'No extinctions', 'HorizontalAlignment', 'center');
    title('Extinction Times');
end
grid on;

% 1.5 Fitness vs establishment
subplot(2,4,5);
if sum(fitness_values>0) > 0
    plot(fitness_values, establishment, 'bo', 'MarkerSize', 6);
    xlabel('Fitness X_{max}'); ylabel('Establishment (0/1)'); 
    title('Fitness vs Outcome');
    ylim([-0.1, 1.1]);
else
    text(0.5, 0.5, 'No data', 'HorizontalAlignment', 'center');
    title('Fitness vs Outcome');
end
grid on;

% 1.6 Sample trajectory (total population)
subplot(2,4,6);
t_sample = 0:dt:T_max;
V_sample = initial_pop * exp(growth_rate * t_sample);
decline_idx = t_sample > decline_start;
V_sample(decline_idx) = V_sample(decline_idx) .* ...
    exp(decline_rate * (t_sample(decline_idx) - decline_start));
plot(t_sample, V_sample, 'b-', 'LineWidth', 2); hold on;
plot([0, T_max], [V_threat, V_threat], 'r--', 'LineWidth', 1.5);
xlabel('Time'); ylabel('Total Population'); 
title('Sample Trajectory');
legend('Population', 'V_{threat}', 'Location', 'best');
set(gca, 'YScale', 'log'); grid on;

% 1.7 Initial spatial profile
subplot(2,4,7);
if exist('initial_profile', 'var')
    plot(r_nodes, initial_profile, 'g-', 'LineWidth', 2);
    xlabel('Radius r'); ylabel('Density');
    title('Initial Spatial Profile');
    grid on;
else
    text(0.5, 0.5, 'No data', 'HorizontalAlignment', 'center');
    title('Initial Spatial Profile');
end

% 1.8 Spatial profile at crisis (from last realization with crisis)
subplot(2,4,8);
if exist('V_profile', 'var')
    plot(r_nodes, V_profile, 'b-', 'LineWidth', 2);
    xlabel('Radius r'); ylabel('Density');
    title('Spatial Profile at Crisis');
    grid on;
else
    text(0.5, 0.5, 'No crisis data', 'HorizontalAlignment', 'center');
    title('Spatial Profile at Crisis');
end

sgtitle('Step 1: Adding Spatial Grid - Corrected');

%% STEP 2: ADD FEM MATRICES - CORRECTED NORMALIZATION
clear; close all; clc;

%% SPATIAL PARAMETERS
R = 10.0;
N_elements = 50;
N_nodes = N_elements + 1;
r_nodes = linspace(0, R, N_nodes)';

%% FEM MATRICES
M = zeros(N_nodes, N_nodes);
K = zeros(N_nodes, N_nodes);

for e = 1:N_elements
    n1 = e; n2 = e+1;
    r1 = r_nodes(n1); r2 = r_nodes(n2);
    le = r2 - r1;
    
    M_local = (le/6) * [2*r1 + r2, r1 + r2; r1 + r2, r1 + 2*r2];
    r_avg = (r1 + r2)/2;
    K_local = (1/le) * r_avg * [1, -1; -1, 1];
    
    M([n1 n2], [n1 n2]) = M([n1 n2], [n1 n2]) + M_local;
    K([n1 n2], [n1 n2]) = K([n1 n2], [n1 n2]) + K_local;
end

M_total = 2*pi * M;

%% PARAMETERS
n_realizations = 100;
T_max = 100;
dt = 0.1;

initial_pop = 100;
growth_rate = 0.05;
decline_start = 50;
decline_rate = -0.1;

mutation_rate = 0.01;
beta = 0.2;
V_threat = 10;

%% STORAGE
crisis_times = nan(n_realizations, 1);
fitness_values = zeros(n_realizations, 1);
establishment = zeros(n_realizations, 1);
extinction_times = nan(n_realizations, 1);

fprintf('Running %d realizations...\n', n_realizations);

for r = 1:n_realizations
    %% CORRECTED INITIALIZATION
    gaussian_profile = exp(-r_nodes.^2 / 2);
    V = gaussian_profile;
    current_total = sum(M_total * V);
    V = V * (initial_pop / current_total);
    
    % Verify (optional - remove after testing)
    if r == 1
        V_total_check = sum(M_total * V);
        fprintf('Realization 1 initial total: %.2f\n', V_total_check);
    end
    
    t = 0;
    crisis = false;
    
    if r == 1
        initial_profile = V;
    end
    
    %% PRE-CRISIS
    while t < T_max && ~crisis
        if t < decline_start
            V = V * (1 + growth_rate * dt);
        else
            V = V * (1 + decline_rate * dt);
        end
        
        V_total = sum(M_total * V);
        
        if V_total < V_threat
            crisis = true;
            crisis_times(r) = t;
            V_at_crisis = V_total;
            V_profile = V;
            break;
        end
        t = t + dt;
    end
    
    if ~crisis
        continue;
    end
    
    %% MUTANTS
    N_mut = round(mutation_rate * V_at_crisis);
    if N_mut < 1
        N_mut = 1;
    end
    
    mutant_fitness = exprnd(beta, N_mut, 1);
    X_max = max(mutant_fitness);
    fitness_values(r) = X_max;
    lambda_mutant = X_max - 0.15;
    
    %% POST-CRISIS
    V_mutant = V_profile * 0.1;
    t_post = crisis_times(r);
    extinct = false;
    
    while t_post < T_max && ~extinct
        V_mutant = V_mutant * (1 + lambda_mutant * dt);
        V_mutant_total = sum(M_total * V_mutant);
        
        if V_mutant_total < 0.01
            extinct = true;
            extinction_times(r) = t_post;
            establishment(r) = 0;
            break;
        end
        t_post = t_post + dt;
    end
    
    if ~extinct
        establishment(r) = 1;
        extinction_times(r) = T_max;
    end
    
    if mod(r, 10) == 0
        fprintf(' Realization %d/%d\n', r, n_realizations);
    end
end

%% RESULTS
fprintf('\n=== RESULTS ===\n');
fprintf('Crises occurred: %d/%d\n', sum(~isnan(crisis_times)), n_realizations);
fprintf('Mean crisis time: %.2f\n', nanmean(crisis_times));
fprintf('Mean fitness: %.4f\n', mean(fitness_values(fitness_values>0)));
fprintf('Establishment prob: %.3f\n', mean(establishment));

%% FIGURES (same as before)
figure('Position', [100, 100, 1400, 900]);

% 1.1 Crisis times
subplot(2,4,1);
histogram(crisis_times(~isnan(crisis_times)), 20);
xlabel('Crisis time'); ylabel('Frequency'); 
title('Crisis Times'); grid on;

% 1.2 Fitness distribution
subplot(2,4,2);
fdat = fitness_values(fitness_values>0);
if ~isempty(fdat)
    histogram(fdat, 20, 'Normalization', 'pdf'); hold on;
    x = linspace(0, max(fdat)*1.2, 100);
    mu = beta * log(mean(mutation_rate * V_threat));
    gumbel = (1/beta) * exp(-(x - mu)/beta) .* exp(-exp(-(x - mu)/beta));
    plot(x, gumbel, 'r-', 'LineWidth', 2);
    xlabel('Fitness X_{max}'); ylabel('PDF'); 
    title('Fittest Mutant Fitness');
    legend('Sim', 'Gumbel', 'Location', 'best');
end
grid on;

% 1.3 Establishment outcomes
subplot(2,4,3);
bar([sum(establishment==0), sum(establishment==1)]);
set(gca, 'XTickLabel', {'Extinct', 'Established'});
ylabel('Count'); title('Outcomes'); grid on;

% 1.4 Extinction times
subplot(2,4,4);
ext_idx = ~isnan(extinction_times) & extinction_times < T_max;
if sum(ext_idx) > 0
    histogram(extinction_times(ext_idx) - crisis_times(ext_idx), 20);
    xlabel('Time to extinction'); ylabel('Frequency'); 
    title('Extinction Times');
else
    text(0.5, 0.5, 'No extinctions', 'HorizontalAlignment', 'center');
    title('Extinction Times');
end
grid on;

% 1.5 Fitness vs establishment
subplot(2,4,5);
if sum(fitness_values>0) > 0
    plot(fitness_values, establishment, 'bo', 'MarkerSize', 6);
    xlabel('Fitness X_{max}'); ylabel('Establishment (0/1)'); 
    title('Fitness vs Outcome');
    ylim([-0.1, 1.1]);
else
    text(0.5, 0.5, 'No data', 'HorizontalAlignment', 'center');
    title('Fitness vs Outcome');
end
grid on;

% 1.6 Sample trajectory
subplot(2,4,6);
t_sample = 0:dt:T_max;
V_sample = initial_pop * exp(growth_rate * t_sample);
decline_idx = t_sample > decline_start;
V_sample(decline_idx) = V_sample(decline_idx) .* ...
    exp(decline_rate * (t_sample(decline_idx) - decline_start));
plot(t_sample, V_sample, 'b-', 'LineWidth', 2); hold on;
plot([0, T_max], [V_threat, V_threat], 'r--', 'LineWidth', 1.5);
xlabel('Time'); ylabel('Total Population'); 
title('Sample Trajectory');
legend('Population', 'V_{threat}', 'Location', 'best');
set(gca, 'YScale', 'log'); grid on;

% 1.7 Initial spatial profile
subplot(2,4,7);
if exist('initial_profile', 'var')
    plot(r_nodes, initial_profile, 'g-', 'LineWidth', 2);
    xlabel('Radius r'); ylabel('Density');
    title('Initial Spatial Profile');
    grid on;
else
    text(0.5, 0.5, 'No data', 'HorizontalAlignment', 'center');
    title('Initial Spatial Profile');
end

% 1.8 Spatial profile at crisis
subplot(2,4,8);
if exist('V_profile', 'var')
    plot(r_nodes, V_profile, 'b-', 'LineWidth', 2);
    xlabel('Radius r'); ylabel('Density');
    title('Spatial Profile at Crisis');
    grid on;
else
    text(0.5, 0.5, 'No crisis data', 'HorizontalAlignment', 'center');
    title('Spatial Profile at Crisis');
end

sgtitle('Step 2: FEM Matrices - Corrected Normalization');

%% STEP 3: ADD DIFFUSION - Modified sections

%% PARAMETERS (add D)
D = 0.1; % Diffusion coefficient (NEW)
growth_rate = 0.05;
decline_rate = -0.1;
decline_start = 50;

%% PRE-CRISIS LOOP (modified)
while t < T_max && ~crisis
    % Determine current growth rate
    if t < decline_start
        lambda_eff = growth_rate;
    else
        lambda_eff = decline_rate;
    end
    
    % Diffusion-aware update (NEW)
    A = (1/dt)*M + D*K - lambda_eff * M;
    rhs = (1/dt) * M * V;
    V = A \ rhs;
    V = max(V, 0); % Ensure non-negative
    
    V_total = sum(M_total * V);
    
    if V_total < V_threat
        crisis = true;
        crisis_times(r) = t;
        V_at_crisis = V_total;
        V_profile = V;
        break;
    end
    t = t + dt;
end

%% STEP 4: ADD MUTATION TERM WITH PICARD ITERATION
clear; close all; clc;

%% SPATIAL PARAMETERS
R = 10.0;
N_elements = 50;
N_nodes = N_elements + 1;
r_nodes = linspace(0, R, N_nodes)';

%% FEM MATRICES
M = zeros(N_nodes, N_nodes);
K = zeros(N_nodes, N_nodes);

for e = 1:N_elements
    n1 = e; n2 = e+1;
    r1 = r_nodes(n1); r2 = r_nodes(n2);
    le = r2 - r1;
    
    M_local = (le/6) * [2*r1 + r2, r1 + r2; r1 + r2, r1 + 2*r2];
    r_avg = (r1 + r2)/2;
    K_local = (1/le) * r_avg * [1, -1; -1, 1];
    
    M([n1 n2], [n1 n2]) = M([n1 n2], [n1 n2]) + M_local;
    K([n1 n2], [n1 n2]) = K([n1 n2], [n1 n2]) + K_local;
end

M_total = 2*pi * M;

%% PARAMETERS
n_realizations = 100;
T_max = 100;
dt = 0.1;

initial_pop = 100;
growth_rate = 0.05;
decline_start = 50;
decline_rate = -0.1;

D = 0.1; % Diffusion coefficient

% Mutation parameters (NEW)
alpha_normal = 0.001; % Baseline mutation rate
alpha_crisis = 0.1; % Crisis mutation rate
V_threat = 10; % Population threshold for crisis

% EVT parameters
mutation_rate = 0.01; % For mutant generation
beta = 0.2;

% Picard iteration parameters (NEW)
max_picard = 20; % Maximum number of Picard iterations
picard_tol = 1e-6; % Convergence tolerance

%% STORAGE
crisis_times = nan(n_realizations, 1);
fitness_values = zeros(n_realizations, 1);
establishment = zeros(n_realizations, 1);
extinction_times = nan(n_realizations, 1);

fprintf('Running %d realizations with Picard iteration...\n', n_realizations);

for r = 1:n_realizations
    %% INITIALIZE
    gaussian_profile = exp(-r_nodes.^2 / 2);
    V = gaussian_profile;
    current_total = sum(M_total * V);
    V = V * (initial_pop / current_total);
    
    t = 0;
    crisis = false;
    
    if r == 1
        initial_profile = V;
    end
    
    %% PRE-CRISIS WITH PICARD ITERATION
    while t < T_max && ~crisis
        % Determine current growth rate
        if t < decline_start
            lambda_eff = growth_rate;
        else
            lambda_eff = decline_rate;
        end
        
        % Store old solution for Picard
        V_old = V;
        V_guess = V_old; % Initial guess = previous time step
        
        % Picard iteration
        for picard = 1:max_picard
            % Compute total population from guess
            V_total_guess = sum(M_total * V_guess);
            
            % Compute mutation rate (state-dependent)
            if V_total_guess < V_threat
                alpha = alpha_crisis;
            else
                alpha = alpha_normal;
            end
            
            % Solve linear system with current alpha
            A = (1/dt)*M + D*K - lambda_eff * M + alpha * M;
            rhs = (1/dt) * M * V_old;
            V_new = A \ rhs;
            V_new = max(V_new, 0); % Ensure non-negative
            
            % Check convergence
            err = norm(V_new - V_guess) / norm(V_new);
            if err < picard_tol
                V = V_new;
                break;
            end
            V_guess = V_new;
            
            % If last iteration, use whatever we have
            if picard == max_picard
                V = V_new;
            end
        end
        
        % Compute total population
        V_total = sum(M_total * V);
        
        % Check for crisis
        if V_total < V_threat
            crisis = true;
            crisis_times(r) = t;
            V_at_crisis = V_total;
            V_profile = V;
            break;
        end
        t = t + dt;
    end
    
    if ~crisis
        continue;
    end
    
    %% MUTANTS (unchanged)
    N_mut = round(mutation_rate * V_at_crisis);
    if N_mut < 1
        N_mut = 1;
    end
    
    mutant_fitness = exprnd(beta, N_mut, 1);
    X_max = max(mutant_fitness);
    fitness_values(r) = X_max;
    lambda_mutant = X_max - 0.15;
    
    %% POST-CRISIS WITH PICARD ITERATION
    V_mutant = V_profile * 0.1;
    t_post = crisis_times(r);
    extinct = false;
    
    while t_post < T_max && ~extinct
        V_old = V_mutant;
        V_guess = V_old;
        
        % Picard iteration for mutant
        for picard = 1:max_picard
            % Mutation rate for mutant (simplified — could be lower)
            alpha = alpha_crisis * 0.1; % Reduced after crisis
            
            A = (1/dt)*M + D*K - lambda_mutant * M + alpha * M;
            rhs = (1/dt) * M * V_old;
            V_new = A \ rhs;
            V_new = max(V_new, 0);
            
            err = norm(V_new - V_guess) / norm(V_new);
            if err < picard_tol
                V_mutant = V_new;
                break;
            end
            V_guess = V_new;
            
            if picard == max_picard
                V_mutant = V_new;
            end
        end
        
        V_mutant_total = sum(M_total * V_mutant);
        
        if V_mutant_total < 0.01
            extinct = true;
            extinction_times(r) = t_post;
            establishment(r) = 0;
            break;
        end
        t_post = t_post + dt;
    end
    
    if ~extinct
        establishment(r) = 1;
        extinction_times(r) = T_max;
    end
    
    if mod(r, 10) == 0
        fprintf(' Realization %d/%d\n', r, n_realizations);
    end
end

%% RESULTS
fprintf('\n=== RESULTS ===\n');
fprintf('Crises occurred: %d/%d\n', sum(~isnan(crisis_times)), n_realizations);
fprintf('Mean crisis time: %.2f\n', nanmean(crisis_times));
fprintf('Mean fitness: %.4f\n', mean(fitness_values(fitness_values>0)));
fprintf('Establishment prob: %.3f\n', mean(establishment));

%% FIGURES (same 8 subplots)
figure('Position', [100, 100, 1400, 900]);

% 1.1 Crisis times
subplot(2,4,1);
histogram(crisis_times(~isnan(crisis_times)), 20);
xlabel('Crisis time'); ylabel('Frequency'); 
title('Crisis Times'); grid on;

% 1.2 Fitness distribution
subplot(2,4,2);
fdat = fitness_values(fitness_values>0);
if ~isempty(fdat)
    histogram(fdat, 20, 'Normalization', 'pdf'); hold on;
    x = linspace(0, max(fdat)*1.2, 100);
    mu = beta * log(mean(mutation_rate * V_threat));
    gumbel = (1/beta) * exp(-(x - mu)/beta) .* exp(-exp(-(x - mu)/beta));
    plot(x, gumbel, 'r-', 'LineWidth', 2);
    xlabel('Fitness X_{max}'); ylabel('PDF'); 
    title('Fittest Mutant Fitness');
    legend('Sim', 'Gumbel', 'Location', 'best');
end
grid on;

% 1.3 Establishment outcomes
subplot(2,4,3);
bar([sum(establishment==0), sum(establishment==1)]);
set(gca, 'XTickLabel', {'Extinct', 'Established'});
ylabel('Count'); title('Outcomes'); grid on;

% 1.4 Extinction times
subplot(2,4,4);
ext_idx = ~isnan(extinction_times) & extinction_times < T_max;
if sum(ext_idx) > 0
    histogram(extinction_times(ext_idx) - crisis_times(ext_idx), 20);
    xlabel('Time to extinction'); ylabel('Frequency'); 
    title('Extinction Times');
else
    text(0.5, 0.5, 'No extinctions', 'HorizontalAlignment', 'center');
    title('Extinction Times');
end
grid on;

% 1.5 Fitness vs establishment
subplot(2,4,5);
if sum(fitness_values>0) > 0
    plot(fitness_values, establishment, 'bo', 'MarkerSize', 6);
    xlabel('Fitness X_{max}'); ylabel('Establishment (0/1)'); 
    title('Fitness vs Outcome');
    ylim([-0.1, 1.1]);
else
    text(0.5, 0.5, 'No data', 'HorizontalAlignment', 'center');
    title('Fitness vs Outcome');
end
grid on;

% 1.6 Sample trajectory
subplot(2,4,6);
t_sample = 0:dt:T_max;
V_sample = initial_pop * exp(growth_rate * t_sample);
decline_idx = t_sample > decline_start;
V_sample(decline_idx) = V_sample(decline_idx) .* ...
    exp(decline_rate * (t_sample(decline_idx) - decline_start));
plot(t_sample, V_sample, 'b-', 'LineWidth', 2); hold on;
plot([0, T_max], [V_threat, V_threat], 'r--', 'LineWidth', 1.5);
xlabel('Time'); ylabel('Total Population'); 
title('Sample Trajectory');
legend('Population', 'V_{threat}', 'Location', 'best');
set(gca, 'YScale', 'log'); grid on;

% 1.7 Initial spatial profile
subplot(2,4,7);
if exist('initial_profile', 'var')
    plot(r_nodes, initial_profile, 'g-', 'LineWidth', 2);
    xlabel('Radius r'); ylabel('Density');
    title('Initial Spatial Profile');
    grid on;
else
    text(0.5, 0.5, 'No data', 'HorizontalAlignment', 'center');
    title('Initial Spatial Profile');
end

% 1.8 Spatial profile at crisis
subplot(2,4,8);
if exist('V_profile', 'var')
    plot(r_nodes, V_profile, 'b-', 'LineWidth', 2);
    xlabel('Radius r'); ylabel('Density');
    title('Spatial Profile at Crisis');
    grid on;
else
    text(0.5, 0.5, 'No crisis data', 'HorizontalAlignment', 'center');
    title('Spatial Profile at Crisis');
end

sgtitle('Step 4: Mutation with Picard Iteration');

%% STEP 5: PARAMETER EXPLORATION + DETAILED VISUALIZATION
clear; close all; clc;

%% SPATIAL PARAMETERS (fixed)
R = 10.0;
N_elements = 50;
N_nodes = N_elements + 1;
r_nodes = linspace(0, R, N_nodes)';

%% FEM MATRICES (fixed)
M = zeros(N_nodes, N_nodes);
K = zeros(N_nodes, N_nodes);

for e = 1:N_elements
    n1 = e; n2 = e+1;
    r1 = r_nodes(n1); r2 = r_nodes(n2);
    le = r2 - r1;
    
    M_local = (le/6) * [2*r1 + r2, r1 + r2; r1 + r2, r1 + 2*r2];
    r_avg = (r1 + r2)/2;
    K_local = (1/le) * r_avg * [1, -1; -1, 1];
    
    M([n1 n2], [n1 n2]) = M([n1 n2], [n1 n2]) + M_local;
    K([n1 n2], [n1 n2]) = K([n1 n2], [n1 n2]) + K_local;
end

M_total = 2*pi * M;

%% FIXED PARAMETERS (baseline)
initial_pop = 100;
growth_rate = 0.05;
decline_start = 50;
T_max = 150;
dt = 0.1;

mutation_rate = 0.01; % For mutant generation

% Picard parameters
max_picard = 20;
picard_tol = 1e-6;

% Monte Carlo parameters
n_realizations = 50; % For parameter exploration (faster)
n_detail = 100; % For detailed plots (smoother histograms)

%% PARAMETERS TO EXPLORE
D_values = [0.05, 0.1, 0.5, 1.0];
alpha_crisis_values = [0.05, 0.1, 0.2, 0.5];
beta_values = [0.1, 0.2, 0.3, 0.4];
V_threat_values = [5, 10, 20, 40];
decline_rate_values = [-0.05, -0.1, -0.2, -0.3];

% Store results
results = struct();

%% RUN BASELINE FIRST (with detailed output)
fprintf('=== Running Baseline for Detailed Plots ===\n');
baseline_params = struct();
baseline_params.D = 0.1;
baseline_params.alpha_crisis = 0.1;
baseline_params.beta = 0.2;
baseline_params.V_threat = 10;
baseline_params.decline_rate = -0.1;

% Run baseline with detailed output
[baseline_results, raw_data] = run_parameter_set_detailed(...
    baseline_params, n_detail, M, K, M_total, r_nodes, ...
    initial_pop, growth_rate, decline_start, T_max, dt, ...
    mutation_rate, max_picard, picard_tol);

%% ========================================================================
% FIGURE 1: PARAMETER EXPLORATION (5 plots + summary)
%% ========================================================================
figure('Position', [50, 50, 1400, 900]);

param_names = {'D', 'alpha_crisis', 'beta', 'V_threat', 'decline_rate'};
param_values = {D_values, alpha_crisis_values, beta_values, V_threat_values, decline_rate_values};

for p = 1:length(param_names)
    param = param_names{p};
    values = param_values{p};
    
    fprintf('\n=== Exploring %s ===\n', param);
    
    % Storage for this parameter
    results.(param).values = values;
    results.(param).crisis_prob = zeros(size(values));
    results.(param).mean_fitness = zeros(size(values));
    results.(param).establishment_prob = zeros(size(values));
    results.(param).mean_crisis_time = zeros(size(values));
    
    for v = 1:length(values)
        % Create parameter set (baseline + current variation)
        params = baseline_params;
        params.(param) = values(v);
        
        % Run simulations (fast version without storing raw data)
        r = run_parameter_set(params, n_realizations, ...
            M, K, M_total, r_nodes, initial_pop, growth_rate, decline_start, ...
            T_max, dt, mutation_rate, max_picard, picard_tol);
        
        % Store results
        results.(param).crisis_prob(v) = r.crisis_prob;
        results.(param).mean_fitness(v) = r.mean_fitness;
        results.(param).establishment_prob(v) = r.establishment_prob;
        results.(param).mean_crisis_time(v) = r.mean_crisis_time;
        
        fprintf(' %s = %.3f: crisis=%.2f%%, fitness=%.3f, estab=%.2f%%, time=%.1f\n', ...
            param, values(v), r.crisis_prob*100, r.mean_fitness, ...
            r.establishment_prob*100, r.mean_crisis_time);
    end
end

% 1. Effect of D
subplot(2,3,1);
yyaxis left;
plot(results.D.values, results.D.crisis_prob*100, 'bo-', 'LineWidth', 2);
ylabel('Crisis Probability (%)');
yyaxis right;
plot(results.D.values, results.D.mean_fitness, 'rs-', 'LineWidth', 2);
ylabel('Mean Fitness');
xlabel('Diffusion Coefficient D');
title('Effect of Diffusion');
grid on;
legend('Crisis %', 'Fitness', 'Location', 'best');

% 2. Effect of alpha_crisis
subplot(2,3,2);
yyaxis left;
plot(results.alpha_crisis.values, results.alpha_crisis.crisis_prob*100, 'bo-', 'LineWidth', 2);
ylabel('Crisis Probability (%)');
yyaxis right;
plot(results.alpha_crisis.values, results.alpha_crisis.mean_fitness, 'rs-', 'LineWidth', 2);
ylabel('Mean Fitness');
xlabel('Crisis Mutation Rate α_{crisis}');
title('Effect of Mutation Rate');
grid on;

% 3. Effect of beta
subplot(2,3,3);
yyaxis left;
plot(results.beta.values, results.beta.establishment_prob*100, 'go-', 'LineWidth', 2);
ylabel('Establishment Probability (%)');
yyaxis right;
plot(results.beta.values, results.beta.mean_fitness, 'rs-', 'LineWidth', 2);
ylabel('Mean Fitness');
xlabel('Mean Beneficial Effect β');
title('Effect of Fitness Distribution');
grid on;

% 4. Effect of V_threat
subplot(2,3,4);
yyaxis left;
plot(results.V_threat.values, results.V_threat.crisis_prob*100, 'bo-', 'LineWidth', 2);
ylabel('Crisis Probability (%)');
yyaxis right;
plot(results.V_threat.values, results.V_threat.mean_crisis_time, 'ms-', 'LineWidth', 2);
ylabel('Mean Crisis Time');
xlabel('Threat Threshold V_{threat}');
title('Effect of Threshold');
grid on;

% 5. Effect of decline_rate
subplot(2,3,5);
yyaxis left;
plot(abs(results.decline_rate.values), results.decline_rate.crisis_prob*100, 'bo-', 'LineWidth', 2);
ylabel('Crisis Probability (%)');
yyaxis right;
plot(abs(results.decline_rate.values), results.decline_rate.establishment_prob*100, 'rs-', 'LineWidth', 2);
ylabel('Establishment Probability (%)');
xlabel('|Decline Rate|');
title('Effect of Decline Rate');
grid on;

% 6. Summary table
subplot(2,3,6);
axis off;
summary_text = {
    '\bf{Parameter Exploration Summary}';
    '';
    sprintf('Baseline: D=%.2f, α_c=%.2f, β=%.2f, V_th=%.1f, d=%.2f', ...
        baseline_params.D, baseline_params.alpha_crisis, baseline_params.beta, ...
        baseline_params.V_threat, abs(baseline_params.decline_rate));
    '';
    sprintf('Crisis probability: %.1f%%', baseline_results.crisis_prob*100);
    sprintf('Mean fitness: %.3f', baseline_results.mean_fitness);
    sprintf('Establishment prob: %.1f%%', baseline_results.establishment_prob*100);
    sprintf('Mean crisis time: %.1f', baseline_results.mean_crisis_time);
};
text(0.1, 0.9, summary_text, 'VerticalAlignment', 'top', 'FontSize', 11, 'Interpreter', 'latex');

sgtitle('Figure 1: Parameter Exploration');

%% At the end of your Figure 1 code, add:
saveas(gcf, 'Figure1_Results.png');
saveas(gcf, 'Figure1_Results.fig');
fprintf('Figure 1 saved to: %s\n', fullfile(pwd, 'Figure1_Results.png'));

%% ========================================================================
% FIGURE 2: DETAILED 6-PANEL REALIZATION PLOTS (from baseline)
%% ========================================================================
figure('Position', [100, 100, 1400, 900]);

% 2.1 Crisis times histogram
subplot(2,3,1);
histogram(raw_data.crisis_times(~isnan(raw_data.crisis_times)), 20);
xlabel('Crisis time'); ylabel('Frequency'); 
title('Crisis Times'); grid on;

% 2.2 Fitness distribution with Gumbel fit
subplot(2,3,2);
fdat = raw_data.fitness_values(raw_data.fitness_values > 0);
if ~isempty(fdat)
    histogram(fdat, 20, 'Normalization', 'pdf'); hold on;
    x = linspace(0, max(fdat)*1.2, 100);
    mu = baseline_params.beta * log(mean(mutation_rate * baseline_params.V_threat));
    gumbel = (1/baseline_params.beta) * exp(-(x - mu)/baseline_params.beta) .* ...
             exp(-exp(-(x - mu)/baseline_params.beta));
    plot(x, gumbel, 'r-', 'LineWidth', 2);
    xlabel('Fitness X_{max}'); ylabel('PDF'); 
    title('Fittest Mutant Fitness');
    legend('Sim', 'Gumbel', 'Location', 'best');
end
grid on;

% 2.3 Establishment outcomes
subplot(2,3,3);
bar([sum(raw_data.establishment==0), sum(raw_data.establishment==1)]);
set(gca, 'XTickLabel', {'Extinct', 'Established'});
ylabel('Count'); title('Outcomes'); grid on;

% 2.4 Extinction times
subplot(2,3,4);
ext_idx = ~isnan(raw_data.extinction_times) & raw_data.extinction_times < T_max;
if sum(ext_idx) > 0
    histogram(raw_data.extinction_times(ext_idx) - raw_data.crisis_times(ext_idx), 20);
    xlabel('Time to extinction'); ylabel('Frequency'); 
    title('Extinction Times');
else
    text(0.5, 0.5, 'No extinctions', 'HorizontalAlignment', 'center');
    title('Extinction Times');
end
grid on;

% 2.5 Fitness vs establishment
subplot(2,3,5);
if sum(raw_data.fitness_values>0) > 0
    plot(raw_data.fitness_values, raw_data.establishment, 'bo', 'MarkerSize', 6);
    xlabel('Fitness X_{max}'); ylabel('Establishment (0/1)'); 
    title('Fitness vs Outcome');
    ylim([-0.1, 1.1]);
else
    text(0.5, 0.5, 'No data', 'HorizontalAlignment', 'center');
    title('Fitness vs Outcome');
end
grid on;

% 2.6 Sample trajectory
subplot(2,3,6);
t_sample = 0:dt:T_max;
V_sample = initial_pop * exp(growth_rate * t_sample);
decline_idx = t_sample > decline_start;
V_sample(decline_idx) = V_sample(decline_idx) .* ...
    exp(baseline_params.decline_rate * (t_sample(decline_idx) - decline_start));
plot(t_sample, V_sample, 'b-', 'LineWidth', 2); hold on;
plot([0, T_max], [baseline_params.V_threat, baseline_params.V_threat], 'r--', 'LineWidth', 1.5);
xlabel('Time'); ylabel('Total Population'); 
title('Sample Trajectory (Baseline)');
legend('Population', 'V_{threat}', 'Location', 'best');
set(gca, 'YScale', 'log'); grid on;

sgtitle('Figure 2: Detailed Realization Analysis (Baseline Parameters)');

%% ========================================================================
% HELPER FUNCTIONS
%% ========================================================================

function results = run_parameter_set(params, n_realizations, ...
    M, K, M_total, r_nodes, initial_pop, growth_rate, decline_start, ...
    T_max, dt, mutation_rate, max_picard, picard_tol)
    % Fast version - returns only summary statistics
    
    % Extract parameters
    D = params.D;
    alpha_normal = 0.001;
    alpha_crisis = params.alpha_crisis;
    beta = params.beta;
    V_threat = params.V_threat;
    decline_rate = params.decline_rate;
    
    % Storage
    crisis_times = nan(n_realizations, 1);
    fitness_values = zeros(n_realizations, 1);
    establishment = zeros(n_realizations, 1);
    
    for r = 1:n_realizations
        % Initialize
        gaussian_profile = exp(-r_nodes.^2 / 2);
        V = gaussian_profile;
        current_total = sum(M_total * V);
        V = V * (initial_pop / current_total);
        
        t = 0;
        crisis = false;
        
        % Pre-crisis with Picard
        while t < T_max && ~crisis
            if t < decline_start
                lambda_eff = growth_rate;
            else
                lambda_eff = decline_rate;
            end
            
            V_old = V;
            V_guess = V_old;
            
            for picard = 1:max_picard
                V_total_guess = sum(M_total * V_guess);
                
                if V_total_guess < V_threat
                    alpha = alpha_crisis;
                else
                    alpha = alpha_normal;
                end
                
                A = (1/dt)*M + D*K - lambda_eff * M + alpha * M;
                rhs = (1/dt) * M * V_old;
                V_new = A \ rhs;
                V_new = max(V_new, 0);
                
                err = norm(V_new - V_guess) / norm(V_new);
                if err < picard_tol
                    V = V_new;
                    break;
                end
                V_guess = V_new;
                
                if picard == max_picard
                    V = V_new;
                end
            end
            
            V_total = sum(M_total * V);
            
            if V_total < V_threat
                crisis = true;
                crisis_times(r) = t;
                V_at_crisis = V_total;
                break;
            end
            t = t + dt;
        end
        
        if ~crisis
            continue;
        end
        
        % Mutants
        N_mut = round(mutation_rate * V_at_crisis);
        if N_mut < 1
            N_mut = 1;
        end
        
        mutant_fitness = exprnd(beta, N_mut, 1);
        X_max = max(mutant_fitness);
        fitness_values(r) = X_max;
        lambda_mutant = X_max - 0.15;
        
        % Post-crisis (simplified for speed)
        V_mutant = V * 0.1;
        t_post = crisis_times(r);
        extinct = false;
        
        while t_post < T_max && ~extinct
            alpha = alpha_crisis * 0.1;
            A = (1/dt)*M + D*K - lambda_mutant * M + alpha * M;
            rhs = (1/dt) * M * V_mutant;
            V_mutant = A \ rhs;
            V_mutant = max(V_mutant, 0);
            
            V_mutant_total = sum(M_total * V_mutant);
            
            if V_mutant_total < 0.01
                extinct = true;
                establishment(r) = 0;
                break;
            end
            t_post = t_post + dt;
        end
        
        if ~extinct
            establishment(r) = 1;
        end
    end
    
    % Compile results
    results.crisis_prob = sum(~isnan(crisis_times)) / n_realizations;
    results.mean_fitness = mean(fitness_values(fitness_values > 0));
    results.establishment_prob = mean(establishment);
    results.mean_crisis_time = nanmean(crisis_times);
end

function [results, raw_data] = run_parameter_set_detailed(params, n_realizations, ...
    M, K, M_total, r_nodes, initial_pop, growth_rate, decline_start, ...
    T_max, dt, mutation_rate, max_picard, picard_tol)
    % Detailed version - returns raw data for plotting
    
    % Extract parameters
    D = params.D;
    alpha_normal = 0.001;
    alpha_crisis = params.alpha_crisis;
    beta = params.beta;
    V_threat = params.V_threat;
    decline_rate = params.decline_rate;
    
    % Storage
    crisis_times = nan(n_realizations, 1);
    fitness_values = zeros(n_realizations, 1);
    establishment = zeros(n_realizations, 1);
    extinction_times = nan(n_realizations, 1);
    
    for r = 1:n_realizations
        % Initialize
        gaussian_profile = exp(-r_nodes.^2 / 2);
        V = gaussian_profile;
        current_total = sum(M_total * V);
        V = V * (initial_pop / current_total);
        
        t = 0;
        crisis = false;
        
        % Pre-crisis with Picard
        while t < T_max && ~crisis
            if t < decline_start
                lambda_eff = growth_rate;
            else
                lambda_eff = decline_rate;
            end
            
            V_old = V;
            V_guess = V_old;
            
            for picard = 1:max_picard
                V_total_guess = sum(M_total * V_guess);
                
                if V_total_guess < V_threat
                    alpha = alpha_crisis;
                else
                    alpha = alpha_normal;
                end
                
                A = (1/dt)*M + D*K - lambda_eff * M + alpha * M;
                rhs = (1/dt) * M * V_old;
                V_new = A \ rhs;
                V_new = max(V_new, 0);
                
                err = norm(V_new - V_guess) / norm(V_new);
                if err < picard_tol
                    V = V_new;
                    break;
                end
                V_guess = V_new;
                
                if picard == max_picard
                    V = V_new;
                end
            end
            
            V_total = sum(M_total * V);
            
            if V_total < V_threat
                crisis = true;
                crisis_times(r) = t;
                V_at_crisis = V_total;
                break;
            end
            t = t + dt;
        end
        
        if ~crisis
            continue;
        end
        
        % Mutants
        N_mut = round(mutation_rate * V_at_crisis);
        if N_mut < 1
            N_mut = 1;
        end
        
        mutant_fitness = exprnd(beta, N_mut, 1);
        X_max = max(mutant_fitness);
        fitness_values(r) = X_max;
        lambda_mutant = X_max - 0.15;
        
        % Post-crisis
        V_mutant = V * 0.1;
        t_post = crisis_times(r);
        extinct = false;
        
        while t_post < T_max && ~extinct
            alpha = alpha_crisis * 0.1;
            A = (1/dt)*M + D*K - lambda_mutant * M + alpha * M;
            rhs = (1/dt) * M * V_mutant;
            V_mutant = A \ rhs;
            V_mutant = max(V_mutant, 0);
            
            V_mutant_total = sum(M_total * V_mutant);
            
            if V_mutant_total < 0.01
                extinct = true;
                extinction_times(r) = t_post;
                establishment(r) = 0;
                break;
            end
            t_post = t_post + dt;
        end
        
        if ~extinct
            establishment(r) = 1;
            extinction_times(r) = T_max;
        end
    end
    
    % Compile results
    results.crisis_prob = sum(~isnan(crisis_times)) / n_realizations;
    results.mean_fitness = mean(fitness_values(fitness_values > 0));
    results.establishment_prob = mean(establishment);
    results.mean_crisis_time = nanmean(crisis_times);
    
    % Raw data for plotting
    raw_data.crisis_times = crisis_times;
    raw_data.fitness_values = fitness_values;
    raw_data.establishment = establishment;
    raw_data.extinction_times = extinction_times;
end

%% STEP 6: MULTI-STRAIN DYNAMICS
% Tracks sequential variant emergence with progressive attenuation

function [results, raw_data] = step6_multistrain(params, n_realizations, ...
    M, K, M_total, r_nodes, initial_pop, growth_rate, decline_start, ...
    T_max, dt, mutation_rate, max_picard, picard_tol)
    
    % Extract parameters
    D = params.D;
    alpha_normal = 0.001;
    alpha_crisis = params.alpha_crisis;
    beta = params.beta;
    V_threat = params.V_threat;
    decline_rate = params.decline_rate;
    
    % Multi-strain parameters (NEW)
    n_strains = params.n_strains; % Number of strains to track
    lambda_base = params.lambda_base; % Base growth rate for strain 1
    attenuation_factor = params.attenuation_factor; % λ_{i+1} = λ_i * attenuation_factor
    
    % Calculate growth rates for all strains
    lambda = lambda_base * (attenuation_factor).^(0:n_strains-1);
    
    % Storage (expanded for multiple strains)
    crisis_times = nan(n_realizations, 1);
    fitness_values = zeros(n_realizations, n_strains-1); % Fitness for each mutation event
    dominant_strain = zeros(n_realizations, round(T_max/dt)+1); % Which strain dominates at each time
    establishment = zeros(n_realizations, n_strains-1); % Whether each mutant established
    
    fprintf('Running %d realizations with %d strains...\n', n_realizations, n_strains);
    
    for r = 1:n_realizations
        % Initialize with strain 1
        V = cell(n_strains, 1);
        gaussian_profile = exp(-r_nodes.^2 / 2);
        V{1} = gaussian_profile;
        current_total = sum(M_total * V{1});
        V{1} = V{1} * (initial_pop / current_total);
        
        for s = 2:n_strains
            V{s} = zeros(size(r_nodes)); % Other strains start at zero
        end
        
        t = 0;
        time_idx = 1;
        current_strain = 1;
        crisis_occurred = false;
        
        % Pre-crisis with Picard (strain 1 only initially)
        while t < T_max && current_strain < n_strains && ~crisis_occurred
            time_idx = time_idx + 1;
            
            % Determine current growth rate for each strain
            if t < decline_start
                lambda_eff = lambda;
            else
                lambda_eff = lambda + decline_rate; % All strains decline together
            end
            
            % Picard iteration for all active strains
            V_old = V;
            V_guess = V_old;
            
            for picard = 1:max_picard
                % Compute total population from guess
                V_total_guess = 0;
                for s = 1:n_strains
                    V_total_guess = V_total_guess + sum(M_total * V_guess{s});
                end
                
                % Mutation rate (state-dependent)
                if V_total_guess < V_threat
                    alpha = alpha_crisis;
                else
                    alpha = alpha_normal;
                end
                
                % Solve for each strain (coupled through mutation)
                V_new = cell(n_strains, 1);
                
                % Strain 1: loses to mutation, no gain
                A = (1/dt)*M + D*K - lambda_eff(1) * M + alpha * M;
                rhs = (1/dt) * M * V_old{1};
                V_new{1} = A \ rhs;
                V_new{1} = max(V_new{1}, 0);
                
                % Strains 2..n_strains: gain from previous, lose to next
                for s = 2:n_strains
                    A = (1/dt)*M + D*K - lambda_eff(s) * M + alpha * M;
                    rhs = (1/dt) * M * V_old{s} + alpha * M * V_new{s-1}; % Gain from previous strain
                    V_new{s} = A \ rhs;
                    V_new{s} = max(V_new{s}, 0);
                end
                
                % Check convergence
                err = 0;
                for s = 1:n_strains
                    err = err + norm(V_new{s} - V_guess{s});
                end
                err = err / (n_strains * norm(V_new{1}));
                
                if err < picard_tol
                    V = V_new;
                    break;
                end
                V_guess = V_new;
                
                if picard == max_picard
                    V = V_new;
                end
            end
            
            % Compute total population
            V_total = 0;
            for s = 1:n_strains
                V_total = V_total + sum(M_total * V{s});
            end
            
            % Track dominant strain
            max_pop = 0;
            for s = 1:n_strains
                pop_s = sum(M_total * V{s});
                if pop_s > max_pop
                    max_pop = pop_s;
                    dominant_strain(r, time_idx) = s;
                end
            end
            
            % Check for crisis (population drop triggers mutation burst)
            if V_total < V_threat && ~crisis_occurred
                crisis_occurred = true;
                crisis_times(r) = t;
                
                % Generate mutants for NEXT strain
                if current_strain < n_strains
                    V_at_crisis = V_total;
                    N_mut = round(mutation_rate * V_at_crisis);
                    if N_mut < 1
                        N_mut = 1;
                    end
                    
                    mutant_fitness = exprnd(beta, N_mut, 1);
                    X_max = max(mutant_fitness);
                    fitness_values(r, current_strain) = X_max;
                    
                    % Boost the next strain's population
                    lambda_mutant = X_max - 0.15;
                    % Adjust growth rate for next strain
                    lambda(current_strain + 1) = lambda(current_strain + 1) + lambda_mutant;
                    
                    % Move some population to next strain
                    V{current_strain + 1} = V{current_strain} * 0.1;
                    V{current_strain} = V{current_strain} * 0.9;
                    
                    current_strain = current_strain + 1;
                end
            end
            
            t = t + dt;
        end
        
        % Continue until T_max with current strains
        while t < T_max
            time_idx = time_idx + 1;
            
            % Similar dynamics without new mutations
            for picard = 1:max_picard
                % ... (simplified for brevity - same as above but alpha = alpha_normal)
            end
            
            % Track dominant strain
            max_pop = 0;
            for s = 1:n_strains
                pop_s = sum(M_total * V{s});
                if pop_s > max_pop
                    max_pop = pop_s;
                    dominant_strain(r, time_idx) = s;
                end
            end
            
            t = t + dt;
        end
        
        if mod(r, 10) == 0
            fprintf(' Realization %d/%d\n', r, n_realizations);
        end
    end
    
    % Compile results
    results.crisis_prob = sum(~isnan(crisis_times)) / n_realizations;
    results.mean_fitness = mean(fitness_values(fitness_values > 0));
    results.dominant_strain = dominant_strain;
    results.lambda = lambda;
    
    % Raw data for plotting
    raw_data.crisis_times = crisis_times;
    raw_data.fitness_values = fitness_values;
    raw_data.dominant_strain = dominant_strain;
end

%% COMPLETE MULTI-STRAIN SIMULATION - CLEAN VERSION
clear; close all; clc;

%% REBUILD SIMULATION - Step 1: Simple Population Decline
clear; close all; clc;

%% Spatial setup
R = 10.0;
N_elements = 50;
N_nodes = N_elements + 1;
r_nodes = linspace(0, R, N_nodes)';
%% Crisis parameters
V_threat = 30;
crisis_triggered = false;
crisis_time = NaN;
crisis_value = NaN;

%% FEM Matrices
M = zeros(N_nodes, N_nodes);
K = zeros(N_nodes, N_nodes);

for e = 1:N_elements
    n1 = e; n2 = e+1;
    r1 = r_nodes(n1); r2 = r_nodes(n2);
    le = r2 - r1;
    
    M_local = (le/6) * [2*r1 + r2, r1 + r2; r1 + r2, r1 + 2*r2];
    r_avg = (r1 + r2)/2;
    K_local = (1/le) * r_avg * [1, -1; -1, 1];
    
    M([n1 n2], [n1 n2]) = M([n1 n2], [n1 n2]) + M_local;
    K([n1 n2], [n1 n2]) = K([n1 n2], [n1 n2]) + K_local;
end

M_total = 2*pi * M;

%% Simple parameters (no struct)
initial_pop = 100;
growth_rate = 0.05;
decline_rate = -0.2;
decline_start = 30;
T_max = 100;
dt = 0.1;
D = 0; % Start with no diffusion

%% Initialize population
gaussian_profile = exp(-r_nodes.^2 / 2);
current_total = sum(M_total * gaussian_profile);
V = gaussian_profile * (initial_pop / current_total);

%% Storage
max_time_steps = round(T_max/dt) + 1;
V_history = zeros(N_nodes, max_time_steps);
total_history = zeros(1, max_time_steps);

%% Time loop
t = 0;
time_idx = 1;
V_history(:, time_idx) = V;
total_history(time_idx) = sum(M_total * V);

fprintf('Starting simulation...\n');
fprintf('t=%.1f: total=%.2f\n', t, total_history(time_idx));

while t < T_max
    time_idx = time_idx + 1;
    
    % Determine growth rate
    if t < decline_start
        lambda_eff = growth_rate;
    else
        lambda_eff = decline_rate;
    end
    
    % Solve (M/dt - lambda_eff*M) * V_new = (M/dt) * V_old
    A = (1/dt)*M - lambda_eff * M;
    rhs = (1/dt) * M * V;
    V = A \ rhs;
    V = max(V, 0);
    
    % Store
    V_history(:, time_idx) = V;
    total_history(time_idx) = sum(M_total * V);

    % Check for crisis
if ~crisis_triggered && total_history(time_idx) < V_threat
    crisis_triggered = true;
    crisis_time = t;
    crisis_value = total_history(time_idx);
    fprintf('\n>>> CRISIS at t=%.1f, V=%.2f <<<\n\n', t, crisis_value);
    % STEP 4: GENERATE MUTANT
        beta = 0.2;
        N_mut = round(0.01 * crisis_value);
        if N_mut < 1
            N_mut = 1;
        end
        mutant_fitness = exprnd(beta, N_mut, 1);
        X_max = max(mutant_fitness);
        fprintf(' Mutant fitness X_max = %.4f\n', X_max);
        
        % Mutant growth rate (benefit minus cost)
        lambda_mutant = X_max - 0.15;
        fprintf(' Mutant growth rate = %.4f\n', lambda_mutant);
        
        % Create mutant population (10% of parent)
        V_mutant = V * 0.1;
        V_parent = V * 0.9;
        
        % For now, just store values (we'll track both later)
        % You can add this to your storage if desired

end

    t = t + dt;
    
    % Print occasionally
    if mod(time_idx, 20) == 0
        fprintf('t=%.1f: total=%.2f\n', t, total_history(time_idx));
    end
end

%% Results
fprintf('\n=== Step 1 Results ===\n');
fprintf('Initial total: %.2f\n', total_history(1));
fprintf('Final total: %.2f\n', total_history(time_idx));
fprintf('Minimum total: %.2f\n', min(total_history(1:time_idx)));

%% Plot
figure('Position', [100, 100, 1200, 400]);

subplot(1,2,1);
time_axis = (0:time_idx-1)*dt;
plot(time_axis, total_history(1:time_idx), 'b-', 'LineWidth', 2);
xlabel('Time'); ylabel('Total Population');
title('Total Population Over Time');
grid on;

subplot(1,2,2);
imagesc(time_axis, r_nodes, V_history(:, 1:time_idx));
xlabel('Time'); ylabel('Radius');
title('Spatial Evolution');
colorbar;

fprintf('\nDone. Population declined as expected.\n');

%% Step 2: Add Diffusion
% Change D from 0 to a small value
D = 0.01; % Small diffusion coefficient

% Replace the solver line with:
A = (1/dt)*M + D*K - lambda_eff * M;
rhs = (1/dt) * M * V;
V = A \ rhs;
V = max(V, 0);

%% REBUILD SIMULATION - Step 5: Track Parent and Mutant
clear; close all; clc;

%% Spatial setup
R = 10.0;
N_elements = 50;
N_nodes = N_elements + 1;
r_nodes = linspace(0, R, N_nodes)';

%% FEM Matrices
M = zeros(N_nodes, N_nodes);
K = zeros(N_nodes, N_nodes);

for e = 1:N_elements
    n1 = e; n2 = e+1;
    r1 = r_nodes(n1); r2 = r_nodes(n2);
    le = r2 - r1;
    
    M_local = (le/6) * [2*r1 + r2, r1 + r2; r1 + r2, r1 + 2*r2];
    r_avg = (r1 + r2)/2;
    K_local = (1/le) * r_avg * [1, -1; -1, 1];
    
    M([n1 n2], [n1 n2]) = M([n1 n2], [n1 n2]) + M_local;
    K([n1 n2], [n1 n2]) = K([n1 n2], [n1 n2]) + K_local;
end

M_total = 2*pi * M;

%% Parameters
initial_pop = 100;
growth_rate = 0.05;
decline_rate = -0.2;
decline_start = 30;
T_max = 150;
dt = 0.1;
D = 0.01; % Small diffusion

n_strains = 2;
%% Crisis parameters
V_threat = 30;
crisis_triggered = false;
crisis_time = NaN;
crisis_value = NaN;
lambda_mutant = 0; % Will be set at crisis
beta = 0.2;

%% Initialize population
gaussian_profile = exp(-r_nodes.^2 / 2);
current_total = sum(M_total * gaussian_profile);
V_parent = gaussian_profile * (initial_pop / current_total);
V_mutant = zeros(size(r_nodes)); % No mutant initially

%% Storage
max_time_steps = round(T_max/dt) + 1;
V_parent_history = zeros(N_nodes, max_time_steps);
V_mutant_history = zeros(N_nodes, max_time_steps);
total_history = zeros(1, max_time_steps);

%% Time loop
t = 0;
time_idx = 1;
V_parent_history(:, time_idx) = V_parent;
V_mutant_history(:, time_idx) = V_mutant;
total_history(time_idx) = sum(M_total * V_parent) + sum(M_total * V_mutant);

fprintf('Starting simulation...\n');
fprintf('t=%.1f: total=%.2f\n', t, total_history(time_idx));

while t < T_max
    time_idx = time_idx + 1;
    
    % Determine growth rate
    if t < decline_start
        lambda_eff_parent = growth_rate;
    else
        lambda_eff_parent = decline_rate;
    end
    
    % For mutant, use its own growth rate if it exists
    if crisis_triggered
        lambda_eff_mutant = lambda_mutant;
    else
        lambda_eff_mutant = 0; % No mutant yet
    end
    
    % Solve for parent
    A_parent = (1/dt)*M + D*K - lambda_eff_parent * M;
    rhs_parent = (1/dt) * M * V_parent;
    V_parent_new = A_parent \ rhs_parent;
    V_parent_new = max(V_parent_new, 0);
    
    % Solve for mutant
    if crisis_triggered
        A_mutant = (1/dt)*M + D*K - lambda_eff_mutant * M;
        rhs_mutant = (1/dt) * M * V_mutant;
        V_mutant_new = A_mutant \ rhs_mutant;
        V_mutant_new = max(V_mutant_new, 0);
    else
        V_mutant_new = zeros(size(r_nodes));
    end
    
    % Update
    V_parent = V_parent_new;
    V_mutant = V_mutant_new;
    
    % Store
    V_parent_history(:, time_idx) = V_parent;
    V_mutant_history(:, time_idx) = V_mutant;
    total_history(time_idx) = sum(M_total * V_parent) + sum(M_total * V_mutant);
    
    % Check for crisis (only before it's triggered)
    if ~crisis_triggered && total_history(time_idx) < V_threat
        crisis_triggered = true;
        crisis_time = t;
        crisis_value = total_history(time_idx);
        fprintf('\n>>> CRISIS at t=%.1f, V=%.2f <<<\n', t, crisis_value);
        
        % Generate mutant
        N_mut = round(0.01 * crisis_value);
        if N_mut < 1
            N_mut = 1;
        end
        mutant_fitness = exprnd(beta, N_mut, 1);
        X_max = max(mutant_fitness);
        lambda_mutant = X_max - 0.15;
        fprintf(' Mutant fitness X_max = %.4f\n', X_max);
        fprintf(' Mutant growth rate = %.4f\n', lambda_mutant);
        
        % Transfer 10% of parent population to mutant
        V_mutant = V_parent * 0.1;
        V_parent = V_parent * 0.9;
        
        % Store the updated populations for this time step
        V_parent_history(:, time_idx) = V_parent;
        V_mutant_history(:, time_idx) = V_mutant;
        total_history(time_idx) = sum(M_total * V_parent) + sum(M_total * V_mutant);
        
        fprintf(' After transfer: parent=%.2f, mutant=%.2f\n', ...
            sum(M_total * V_parent), sum(M_total * V_mutant));
    end
    
    t = t + dt;
    
    % Print occasionally
    if mod(time_idx, 50) == 0
        fprintf('t=%.1f: parent=%.2f, mutant=%.2f, total=%.2f\n', ...
            t, sum(M_total * V_parent), sum(M_total * V_mutant), total_history(time_idx));
    end
end

%% Results
fprintf('\n=== Final Results ===\n');
fprintf('Crisis at t=%.1f, V=%.2f\n', crisis_time, crisis_value);
fprintf('Mutant growth rate: %.4f\n', lambda_mutant);
fprintf('Final parent: %.2f\n', sum(M_total * V_parent));
fprintf('Final mutant: %.2f\n', sum(M_total * V_mutant));

%% Plot
figure('Position', [100, 100, 1400, 500]);

% Total population
subplot(1,3,1);
time_axis = (0:time_idx-1)*dt;
plot(time_axis, total_history(1:time_idx), 'b-', 'LineWidth', 2);
hold on;
if crisis_triggered
    plot(crisis_time, crisis_value, 'ro', 'MarkerSize', 10, 'LineWidth', 2);
    text(crisis_time, crisis_value, sprintf(' Crisis\nt=%.1f', crisis_time), ...
        'VerticalAlignment', 'bottom');
end
xlabel('Time'); ylabel('Total Population');
title('Total Population Over Time');
grid on;

% Parent evolution
subplot(1,3,2);
imagesc(time_axis, r_nodes, V_parent_history(:, 1:time_idx));
xlabel('Time'); ylabel('Radius');
title('Parent Strain Evolution');
colorbar;

% Mutant evolution
subplot(1,3,3);
imagesc(time_axis, r_nodes, V_mutant_history(:, 1:time_idx));
xlabel('Time'); ylabel('Radius');
title('Mutant Strain Evolution');
colorbar;

sgtitle('Two-Strain Dynamics');

%% Initialize (for multiple strains)
V_strains = cell(n_strains, 1);
gaussian_profile = exp(-r_nodes.^2 / 2);
current_total = sum(M_total * gaussian_profile);
V_strains{1} = gaussian_profile * (initial_pop / current_total);
for s = 2:n_strains
    V_strains{s} = zeros(size(r_nodes));
end
%% FIGURE CODE - MATCHING YOUR VARIABLE NAMES

% First, check if you have multiple realizations or single
if exist('crisis_times', 'var')
    % You have an array of crisis times
    crisis_data = crisis_times(~isnan(crisis_times));
    n_crises = length(crisis_data);
elseif exist('crisis_time', 'var')
    % You have a single crisis time
    crisis_data = crisis_time;
    n_crises = 1;
else
    error('No crisis time variable found. Check your simulation output.');
end

fprintf('Crisis data found: %d crises recorded\n', n_crises);

%% FIGURE - SHOW ONLY WORKING SUBPLOTS
figure('Position', [100, 100, 1200, 800]);

% 1.1 Crisis times
subplot(2,3,1);
if exist('crisis_time', 'var') && ~isnan(crisis_time)
    histogram(crisis_time, 10, 'FaceColor', [0.3 0.6 0.9]);
elseif exist('crisis_times', 'var')
    histogram(crisis_times(~isnan(crisis_times)), 20, 'FaceColor', [0.3 0.6 0.9]);
end
xlabel('Crisis time');
ylabel('Frequency');
title('(a) Crisis Times');
grid on;

% 1.2 Fitness distribution
subplot(2,3,2);
if exist('X_max', 'var')
    histogram(X_max, 20, 'Normalization', 'pdf', 'FaceColor', [0.3 0.6 0.9]);
    xlabel('Fitness X_{max}');
    ylabel('PDF');
    title('(b) Fittest Mutant Fitness');
elseif exist('fitness_values', 'var')
    fdat = fitness_values(fitness_values>0);
    if ~isempty(fdat)
        histogram(fdat, 20, 'Normalization', 'pdf', 'FaceColor', [0.3 0.6 0.9]);
        xlabel('Fitness X_{max}');
        ylabel('PDF');
        title('(b) Fittest Mutant Fitness');
    end
end
grid on;

% 1.3 Sample trajectory
subplot(2,3,3);
t_sample = 0:dt:T_max;
V_sample = initial_pop * exp(growth_rate * t_sample);
decline_idx = t_sample > decline_start;
V_sample(decline_idx) = V_sample(decline_idx) .* ...
    exp(decline_rate * (t_sample(decline_idx) - decline_start));
plot(t_sample, V_sample, 'b-', 'LineWidth', 2);
hold on;
plot([0, T_max], [V_threat, V_threat], 'r--', 'LineWidth', 1.5);
xlabel('Time');
ylabel('Population');
title('(c) Sample Trajectory');
legend('Population', 'V_{threat}');
set(gca, 'YScale', 'log');
grid on;

% 1.4 Spatial profile (if available)
subplot(2,3,4);
if exist('V_profile', 'var')
    plot(r_nodes, V_profile, 'b-', 'LineWidth', 2);
    xlabel('Radius r');
    ylabel('Density');
    title('(d) Spatial Profile at Crisis');
else
    text(0.5, 0.5, 'Spatial data not available');
    title('(d) Spatial Profile');
end
grid on;

% 1.5 Note about missing data
subplot(2,3,5);
axis off;
text(0.1, 0.5, {
    'Note: Establishment and extinction data';
    'were not stored in this simulation.';
    ' ';
    'To add these, modify your simulation';
    'to track establishment flag and';
    'extinction times for mutants.'
}, 'FontSize', 11);
title('(e) Data Note');

% 1.6 Summary stats
subplot(2,3,6);
axis off;
if exist('crisis_time', 'var')
    summary_text = {
        sprintf('Crisis time: %.2f', crisis_time);
        sprintf('Mutant fitness: %.2f', X_max);
        sprintf('V_threat: %.2f', V_threat);
        sprintf('decline_rate: %.2f', decline_rate);
    };
    text(0.1, 0.5, summary_text, 'FontSize', 11);
    title('(f) Summary Statistics');
end

sgtitle('Evolutionary Rescue Simulation (Available Data)');

%% FIGURE 3: SPATIAL EVOLUTION OF PARENT AND MUTANT STRAINS - FIXED
figure('Position', [100, 100, 1400, 500]);

% Define time axis (if not already defined)
if ~exist('time_axis', 'var')
    time_axis = (0:size(V_parent_history,2)-1) * dt;
end

% 3.1 Parent strain spatial evolution
subplot(1,3,1);
imagesc(time_axis, r_nodes, V_parent_history);
xlabel('Time', 'FontSize', 12);
ylabel('Radius r', 'FontSize', 12);
title('(a) Parent Strain Evolution', 'FontSize', 14, 'FontWeight', 'bold');
colorbar;
colormap(hot);
set(gca, 'FontSize', 11);

% Add vertical line at crisis time
hold on;
if exist('crisis_time', 'var') && ~isnan(crisis_time)
    plot([crisis_time, crisis_time], [0, max(r_nodes)], 'c--', 'LineWidth', 1.5);
end

% 3.2 Mutant strain spatial evolution
subplot(1,3,2);
imagesc(time_axis, r_nodes, V_mutant_history);
xlabel('Time', 'FontSize', 12);
ylabel('Radius r', 'FontSize', 12);
title('(b) Mutant Strain Evolution', 'FontSize', 14, 'FontWeight', 'bold');
colorbar;
colormap(hot);
set(gca, 'FontSize', 11);

% Add vertical line at crisis time
hold on;
if exist('crisis_time', 'var') && ~isnan(crisis_time)
    plot([crisis_time, crisis_time], [0, max(r_nodes)], 'c--', 'LineWidth', 1.5);
end

% 3.3 Comparison at final time - FIXED LEGEND
subplot(1,3,3);
final_idx = size(V_parent_history, 2);

% Plot parent
h1 = plot(r_nodes, V_parent_history(:, final_idx), 'b-', 'LineWidth', 2);
hold on;

% Plot mutant
h2 = plot(r_nodes, V_mutant_history(:, final_idx), 'r-', 'LineWidth', 2);

xlabel('Radius r', 'FontSize', 12);
ylabel('Density', 'FontSize', 12);
title('(c) Final Spatial Distribution', 'FontSize', 14, 'FontWeight', 'bold');
grid on;
set(gca, 'FontSize', 11);

% Add legend only if both plots exist
if exist('h1', 'var') && exist('h2', 'var')
    legend([h1, h2], {'Parent', 'Mutant'}, 'Location', 'best');
end

sgtitle('Figure 3: Spatial Evolution of Parent and Mutant Strains', ...
    'FontSize', 16, 'FontWeight', 'bold');

% Save
saveas(gcf, 'Figure3_SpatialEvolution.png');
saveas(gcf, 'Figure3_SpatialEvolution.fig');

%% FIGURE 4: FEM CONVERGENCE - SIMPLE STANDALONE
clear; close all; clc;

% Mesh sizes to test
mesh_sizes = [25, 50, 100, 200, 400];
n_meshes = length(mesh_sizes);

% Pre-allocate
fem_errors = zeros(n_meshes, 1);

% Domain parameters
R = 10.0;
D_test = 0.1;
dt_test = 0.1;

fprintf('Running mesh convergence study...\n');

for m = 1:n_meshes
    N_elements = mesh_sizes(m);
    N_nodes = N_elements + 1;
    r_nodes_test = linspace(0, R, N_nodes)';
    
    % Build FEM matrices
    M_test = zeros(N_nodes, N_nodes);
    K_test = zeros(N_nodes, N_nodes);
    
    for e = 1:N_elements
        n1 = e; n2 = e+1;
        r1 = r_nodes_test(n1); r2 = r_nodes_test(n2);
        le = r2 - r1;
        
        % Local mass matrix
        M_local = (le/6) * [2*r1 + r2, r1 + r2; r1 + r2, r1 + 2*r2];
        
        % Local stiffness matrix
        r_avg = (r1 + r2)/2;
        K_local = (1/le) * r_avg * [1, -1; -1, 1];
        
        % Assemble
        M_test([n1 n2], [n1 n2]) = M_test([n1 n2], [n1 n2]) + M_local;
        K_test([n1 n2], [n1 n2]) = K_test([n1 n2], [n1 n2]) + K_local;
    end
    
    % Analytical Bessel solution
    k1 = 3.8317 / R;
    V_analytical = besselj(0, k1 * r_nodes_test);
    V_analytical = V_analytical / max(V_analytical);
    
    % Solve FEM system
    A = (1/dt_test)*M_test + D_test*K_test;
    rhs = (1/dt_test) * M_test * V_analytical;
    V_fem = A \ rhs;
    V_fem = V_fem / max(V_fem);
    
    % Compute error
    error_norm = sqrt(mean((V_fem - V_analytical).^2));
    fem_errors(m) = error_norm;
    
    fprintf(' Mesh %d: N=%d, error = %.2e\n', m, N_elements, error_norm);
end

% Create figure
figure('Position', [100, 100, 800, 600]);

loglog(mesh_sizes, fem_errors, 'bo-', 'LineWidth', 2, 'MarkerSize', 8);
hold on;
loglog(mesh_sizes, 1./mesh_sizes.^2, 'r--', 'LineWidth', 1.5);

xlabel('Number of Elements');
ylabel('RMS Error');
title('FEM Convergence: Mesh Refinement');
legend('FEM Error', 'O(h^2) Reference', 'Location', 'northeast');
grid on;

% Save
saveas(gcf, 'Figure4_FEMConvergence.png');
fprintf('Figure 4 saved.\n');
%% RUN MULTI-REALIZATION SIMULATION FOR FIGURES 5-7
% This collects the data needed for Figures 5, 6, and 7

clear; close all; clc;

%% Parameters
n_realizations = 100; % Number of Monte Carlo runs
T_max = 150;
dt = 0.1;

% Population parameters
initial_pop = 100;
growth_rate = 0.05;
decline_start = 30;
decline_rate = -0.2;
V_threat = 30;

% Mutation parameters
beta = 0.2;
mutation_rate = 0.01;

% Spatial parameters (if needed for Figure 7)
R = 10.0;
N_elements = 50;
N_nodes = N_elements + 1;
r_nodes = linspace(0, R, N_nodes)';

% Storage
all_crisis_times = nan(n_realizations, 1);
all_fitness = [];
all_establishment = [];
all_extinction_times = [];
all_parent_history = [];
all_mutant_history = [];

fprintf('Running %d realizations...\n', n_realizations);

for r = 1:n_realizations
    % Simple ODE simulation (replace with your full FEM code if needed)
    V = initial_pop;
    t = 0;
    crisis_time = NaN;
    X_max = NaN;
    establishment = 0;
    extinction_time = NaN;
    
    % Pre-crisis
    while t < T_max
        if t < decline_start
            V = V * (1 + growth_rate * dt);
        else
            V = V * (1 + decline_rate * dt);
        end
        
        if V < V_threat
            crisis_time = t;
            
            % Generate mutant
            N_mut = round(mutation_rate * V);
            if N_mut < 1
                N_mut = 1;
            end
            mutant_fitness = exprnd(beta, N_mut, 1);
            X_max = max(mutant_fitness);
            lambda_mutant = X_max - 0.15;
            
            % Track mutant
            V_mutant = V * 0.1;
            t_post = t;
            extinct = false;
            
            while t_post < T_max && ~extinct
                V_mutant = V_mutant * (1 + lambda_mutant * dt);
                if V_mutant < 0.01
                    extinct = true;
                    extinction_time = t_post;
                    establishment = 0;
                elseif t_post >= T_max - dt
                    establishment = 1;
                    extinction_time = T_max;
                end
                t_post = t_post + dt;
            end
            break;
        end
        t = t + dt;
    end
    
    % Store
    all_crisis_times(r) = crisis_time;
    all_fitness = [all_fitness; X_max];
    all_establishment = [all_establishment; establishment];
    all_extinction_times = [all_extinction_times; extinction_time];
    
    if mod(r, 10) == 0
        fprintf(' Realization %d/%d\n', r, n_realizations);
    end
end

% Save data for later use
save('multi_realization_data.mat', 'all_fitness', 'all_establishment', ...
     'all_crisis_times', 'all_extinction_times', 'beta', 'V_threat', ...
     'mutation_rate', 'decline_rate', 'R', 'r_nodes');

fprintf('Data saved. Now run Figures 5-7.\n');

%% FIGURE 5: GUMBEL FIT VALIDATION - CORRECTED VARIABLES
clear; close all; clc;

% Load the data
load('multi_realization_data.mat');

figure('Position', [100, 100, 1200, 800]);

% Remove NaN values
fitness_clean = all_fitness(~isnan(all_fitness));

% 5.1 Histogram with Gumbel fit
subplot(2,3,1);
if ~isempty(fitness_clean)
    histogram(fitness_clean, 30, 'Normalization', 'pdf', ...
        'FaceColor', [0.3 0.6 0.9], 'EdgeColor', 'k');
    hold on;
    
    % Fit Gumbel distribution
    params_gumbel = fitdist(fitness_clean, 'ev');
    x = linspace(min(fitness_clean), max(fitness_clean), 100);
    y = pdf(params_gumbel, x);
    plot(x, y, 'r-', 'LineWidth', 2.5);
    
    xlabel('Fitness X_{max}');
    ylabel('Probability Density');
    title('(a) Gumbel Fit');
    legend('Simulation', 'Gumbel Fit');
end
grid on;

% 5.2 Q-Q Plot
subplot(2,3,2);
if ~isempty(fitness_clean)
    sorted_fitness = sort(fitness_clean);
    n = length(sorted_fitness);
    p = ((1:n) - 0.5) / n;
    theoretical_q = icdf('ev', p, params_gumbel.mu, params_gumbel.sigma);
    
    plot(theoretical_q, sorted_fitness, 'bo', 'MarkerSize', 4);
    hold on;
    plot([min(theoretical_q), max(theoretical_q)], ...
         [min(theoretical_q), max(theoretical_q)], 'r-', 'LineWidth', 2);
    xlabel('Theoretical Quantiles');
    ylabel('Sample Quantiles');
    title('(b) Q-Q Plot');
    grid on;
end

% 5.3 Return Level Plot
subplot(2,3,3);
if ~isempty(fitness_clean)
    return_periods = [2, 5, 10, 20, 50, 100];
    return_levels = icdf('ev', 1 - 1./return_periods, params_gumbel.mu, params_gumbel.sigma);
    semilogx(return_periods, return_levels, 'bo-', 'LineWidth', 2);
    xlabel('Return Period');
    ylabel('Return Level');
    title('(c) Return Levels');
    grid on;
end

% 5.4 Fitness histogram only
subplot(2,3,4);
if ~isempty(fitness_clean)
    histogram(fitness_clean, 30, 'FaceColor', [0.3 0.6 0.9]);
    xlabel('Fitness X_{max}');
    ylabel('Frequency');
    title('(d) Fitness Distribution');
    grid on;
end

% 5.5 Crisis times distribution
subplot(2,3,5);
crisis_clean = all_crisis_times(~isnan(all_crisis_times));
if ~isempty(crisis_clean)
    histogram(crisis_clean, 20, 'FaceColor', [0.3 0.6 0.9]);
    xlabel('Crisis Time');
    ylabel('Frequency');
    title('(e) Crisis Times');
    grid on;
end

% 5.6 Summary
subplot(2,3,6);
axis off;
if ~isempty(fitness_clean)
    text(0.1, 0.5, {
        sprintf('Realizations: %d', length(fitness_clean));
        sprintf('Mean fitness: %.4f', mean(fitness_clean));
        sprintf('Std fitness: %.4f', std(fitness_clean));
        sprintf('Gumbel μ: %.4f', params_gumbel.mu);
        sprintf('Gumbel σ: %.4f', params_gumbel.sigma);
        sprintf('Crises: %d', length(crisis_clean));
    }, 'FontSize', 11);
    title('(f) Summary');
end

sgtitle('Figure 5: Extreme Value Theory Validation');
saveas(gcf, 'Figure5_GumbelFit.png');
%% FIGURE 6: BRANCHING PROCESS VALIDATION
clear; close all; clc;

load('multi_realization_data.mat');

figure('Position', [100, 100, 1200, 800]);

% 6.1 Establishment probability bins
subplot(2,3,1);
fitness_bins = linspace(0, 0.6, 15);
est_prob = zeros(length(fitness_bins)-1, 1);
for b = 1:length(fitness_bins)-1
    idx = all_fitness >= fitness_bins(b) & all_fitness < fitness_bins(b+1);
    if sum(idx) > 0
        est_prob(b) = mean(all_establishment(idx));
    end
end
bar(fitness_bins(1:end-1), est_prob, 'FaceColor', [0.5 0.7 0.3]);
xlabel('Fitness X_{max}');
ylabel('Establishment Probability');
title('(a) Establishment Probability');
ylim([0, 1]);
grid on;

% 6.2 Extinction times
subplot(2,3,2);
ext_times = all_extinction_times(all_extinction_times > 0 & all_extinction_times < 150);
if ~isempty(ext_times)
    histogram(ext_times, 20, 'FaceColor', [0.3 0.6 0.9]);
    xlabel('Time to Extinction');
    ylabel('Frequency');
    title('(b) Extinction Times');
    grid on;
end

% 6.3 Survival curve
subplot(2,3,3);
if ~isempty(ext_times)
    [f, x] = ecdf(ext_times);
    survival = 1 - f;
    stairs(x, survival, 'b-', 'LineWidth', 2);
    xlabel('Time');
    ylabel('Survival Probability');
    title('(c) Survival Curve');
    grid on;
end

% 6.4 Outcome bar chart
subplot(2,3,4);
bar([sum(all_establishment==0), sum(all_establishment==1)], ...
    'FaceColor', [0.5 0.7 0.3]);
set(gca, 'XTickLabel', {'Extinct', 'Established'});
ylabel('Count');
title('(d) Evolutionary Outcomes');
grid on;

% 6.5 Establishment vs fitness scatter
subplot(2,3,5);
plot(all_fitness, all_establishment, 'o', 'MarkerSize', 4, 'Color', [0.3 0.6 0.9]);
xlabel('Fitness X_{max}');
ylabel('Establishment');
title('(e) Fitness vs Outcome');
ylim([-0.1, 1.1]);
grid on;

% 6.6 Summary
subplot(2,3,6);
axis off;
text(0.1, 0.5, {
    sprintf('Total realizations: %d', length(all_fitness));
    sprintf('Establishment rate: %.3f', mean(all_establishment));
    sprintf('Mean extinction time: %.2f', mean(ext_times));
}, 'FontSize', 11);
title('(f) Summary');

sgtitle('Figure 6: Branching Process Validation');
saveas(gcf, 'Figure6_BranchingProcess.png');
%% FIGURE 7: REPRESENTATIVE REALIZATIONS - LEGEND FIXED
clear; close all; clc;

% Load the data
load('multi_realization_data.mat');

figure(7);
clf;
set(gcf, 'Position', [100, 100, 1200, 800]);

% Get indices of different outcome types
extinct_idx = find(all_establishment == 0 & ~isnan(all_fitness));
rescued_idx = find(all_establishment == 1 & ~isnan(all_fitness));
no_crisis_idx = find(isnan(all_crisis_times));

% Select 4 representative realizations
rep_indices = [];

if ~isempty(extinct_idx)
    rep_indices = [rep_indices, extinct_idx(1)];
end
if ~isempty(rescued_idx)
    rep_indices = [rep_indices, rescued_idx(1)];
end
if ~isempty(no_crisis_idx)
    rep_indices = [rep_indices, no_crisis_idx(1)];
end
if length(rep_indices) < 4
    all_valid = find(~isnan(all_fitness));
    remaining = setdiff(all_valid, rep_indices);
    if ~isempty(remaining)
        rep_indices = [rep_indices, remaining(1)];
    end
end
while length(rep_indices) < 4
    rep_indices = [rep_indices, rep_indices(1)];
end

% Parameters
initial_pop = 100;
growth_rate = 0.05;
decline_start = 30;
decline_rate = -0.2;
V_threat = 30;
dt = 0.1;
T_max = 150;
beta = 0.2;
mutation_rate = 0.01;

t_axis = 0:dt:T_max;

for i = 1:4
    r_idx = rep_indices(i);
    subplot(2, 2, i);
    
    % Reconstruct trajectory
    V_total = initial_pop;
    V_parent = V_total;
    V_mutant = 0;
    
    total_traj = zeros(size(t_axis));
    parent_traj = zeros(size(t_axis));
    mutant_traj = zeros(size(t_axis));
    
    crisis_occurred = false;
    crisis_time = all_crisis_times(r_idx);
    X_max = all_fitness(r_idx);
    establishment = all_establishment(r_idx);
    
    for ti = 1:length(t_axis)
        t = t_axis(ti);
        
        if ~crisis_occurred && t < crisis_time
            if t < decline_start
                V_total = V_total * (1 + growth_rate * dt);
            else
                V_total = V_total * (1 + decline_rate * dt);
            end
            V_parent = V_total;
            V_mutant = 0;
        elseif ~crisis_occurred && t >= crisis_time
            crisis_occurred = true;
            lambda_mutant = X_max - 0.15;
            V_mutant = V_parent * 0.1;
            V_parent = V_parent * 0.9;
            V_total = V_parent + V_mutant;
        else
            V_parent = V_parent * (1 + decline_rate * dt);
            if establishment == 1
                V_mutant = V_mutant * (1 + lambda_mutant * dt);
            else
                V_mutant = V_mutant * (1 + lambda_mutant * dt);
                if V_mutant < 0.01
                    V_mutant = 0;
                end
            end
            V_total = V_parent + V_mutant;
        end
        
        total_traj(ti) = max(V_total, 1e-6);
        parent_traj(ti) = max(V_parent, 1e-6);
        mutant_traj(ti) = max(V_mutant, 1e-6);
    end
    
    % Plot with handles for legend
    h1 = semilogy(t_axis, total_traj, 'k-', 'LineWidth', 2);
    hold on;
    h2 = semilogy(t_axis, parent_traj, 'b-', 'LineWidth', 1.5);
    h3 = semilogy(t_axis, mutant_traj, 'r-', 'LineWidth', 1.5);
    
    if ~isnan(crisis_time) && crisis_time > 0
        h4 = plot([crisis_time, crisis_time], [1e-2, max(total_traj)], 'g--', 'LineWidth', 1.5);
    end
    
    xlabel('Time');
    ylabel('Population');
    
    % Title
    if isnan(crisis_time)
        title_str = sprintf('Realization %d: No Crisis', r_idx);
    elseif establishment == 1
        title_str = sprintf('Realization %d: Rescue (X_{max}=%.3f)', r_idx, X_max);
    else
        title_str = sprintf('Realization %d: Extinction (X_{max}=%.3f)', r_idx, X_max);
    end
    title(title_str);
    
    % Legend - using handles only
    if i == 1
        if ~isnan(crisis_time)
            legend([h1, h2, h3, h4], {'Total', 'Parent', 'Mutant', 'Crisis'}, 'Location', 'best');
        else
            legend([h1, h2, h3], {'Total', 'Parent', 'Mutant'}, 'Location', 'best');
        end
    end
    grid on;
    ylim([1e-2, 1e3]);
end

sgtitle('Figure 7: Representative Realizations');
saveas(gcf, 'Figure7_RepresentativeRealizations.png');

