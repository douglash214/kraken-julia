% Example script demonstrating how to use the read_yaml function

% Clear workspace
clear;
clc;

fprintf('=== MATLAB YAML Reader Example ===\n\n');

% Read the YAML file
try
    data = read_yaml('example_config.yaml');
    fprintf('Successfully loaded YAML file!\n\n');

    % Display the loaded data
    fprintf('--- Parsed Data Structure ---\n');
    disp(data);

    % Access specific fields
    fprintf('\n--- Accessing Specific Fields ---\n');
    fprintf('Application Name: %s\n', data.name);
    fprintf('Version: %s\n', data.version);
    fprintf('Debug Mode: %d\n', data.debug);
    fprintf('Max Iterations: %d\n', data.max_iterations);

    % Access nested fields
    fprintf('\n--- Database Configuration ---\n');
    fprintf('Host: %s\n', data.database.host);
    fprintf('Port: %d\n', data.database.port);
    fprintf('Username: %s\n', data.database.username);

    % Access arrays/lists
    fprintf('\n--- Features List ---\n');
    for i = 1:length(data.features)
        fprintf('  %d. %s\n', i, data.features{i});
    end

    % Access numeric arrays
    fprintf('\n--- Coordinates ---\n');
    fprintf('Coordinates: [');
    for i = 1:length(data.coordinates)
        fprintf('%.1f', data.coordinates{i});
        if i < length(data.coordinates)
            fprintf(', ');
        end
    end
    fprintf(']\n');

    % Access nested arrays
    fprintf('\n--- Server Ports ---\n');
    fprintf('Server: %s\n', data.server.hostname);
    fprintf('SSL Enabled: %d\n', data.server.ssl_enabled);
    fprintf('Ports: ');
    for i = 1:length(data.server.ports)
        fprintf('%d ', data.server.ports{i});
    end
    fprintf('\n');

catch ME
    fprintf('Error reading YAML file: %s\n', ME.message);
end

fprintf('\n=== Example Complete ===\n');
