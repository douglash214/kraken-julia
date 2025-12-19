function data = read_yaml(filename)
% READ_YAML Read and parse a YAML file
%   data = read_yaml(filename) reads a YAML file and returns a MATLAB structure
%
%   Input:
%       filename - Path to the YAML file
%
%   Output:
%       data - MATLAB structure containing the parsed YAML data
%
%   Example:
%       data = read_yaml('config.yaml');
%
%   Note: This function handles basic YAML structures including:
%         - Key-value pairs
%         - Nested structures
%         - Lists/arrays
%         - Comments (ignored)
%         - Basic data types (strings, numbers, booleans)

    % Check if file exists
    if ~exist(filename, 'file')
        error('File not found: %s', filename);
    end

    % Read the file
    fid = fopen(filename, 'r');
    if fid == -1
        error('Cannot open file: %s', filename);
    end

    % Read all lines
    lines = {};
    while ~feof(fid)
        line = fgetl(fid);
        if ischar(line)
            lines{end+1} = line;
        end
    end
    fclose(fid);

    % Parse the YAML content
    data = parse_yaml_lines(lines);
end

function data = parse_yaml_lines(lines)
    % Initialize output structure
    data = struct();

    % Stack to handle nested structures
    stack = {data};
    indent_stack = [0];
    key_stack = {};

    i = 1;
    while i <= length(lines)
        line = lines{i};

        % Skip empty lines and comments
        trimmed = strtrim(line);
        if isempty(trimmed) || startsWith(trimmed, '#')
            i = i + 1;
            continue;
        end

        % Get indentation level
        indent = get_indent(line);

        % Handle indent changes (pop stack if needed)
        while length(indent_stack) > 1 && indent < indent_stack(end)
            stack(end) = [];
            indent_stack(end) = [];
            key_stack(end) = [];
        end

        % Check if line contains a key-value pair
        if contains(trimmed, ':')
            % Split by first colon
            colon_idx = strfind(trimmed, ':');
            key = strtrim(trimmed(1:colon_idx(1)-1));
            value_str = strtrim(trimmed(colon_idx(1)+1:end));

            % Remove quotes from key if present
            key = remove_quotes(key);

            % Make key a valid MATLAB field name
            key = make_valid_fieldname(key);

            if isempty(value_str)
                % Empty value might indicate nested structure
                % Peek at next line to see if it's indented
                if i < length(lines)
                    next_indent = get_indent(lines{i+1});
                    if next_indent > indent
                        % Create nested structure
                        stack{end}.(key) = struct();
                        stack{end+1} = stack{end}.(key);
                        indent_stack(end+1) = next_indent;
                        key_stack{end+1} = key;
                    else
                        % Empty value
                        stack{end}.(key) = [];
                    end
                else
                    % Empty value at end of file
                    stack{end}.(key) = [];
                end
            elseif startsWith(value_str, '-')
                % Start of a list
                list_items = {};
                list_items{1} = parse_value(strtrim(value_str(2:end)));

                % Look for more list items
                j = i + 1;
                while j <= length(lines)
                    next_line = lines{j};
                    next_trimmed = strtrim(next_line);
                    next_indent = get_indent(next_line);

                    if next_indent == indent && startsWith(next_trimmed, '-')
                        list_items{end+1} = parse_value(strtrim(next_trimmed(2:end)));
                        i = j;
                        j = j + 1;
                    else
                        break;
                    end
                end

                stack{end}.(key) = list_items;
            else
                % Regular value
                stack{end}.(key) = parse_value(value_str);
            end
        elseif startsWith(trimmed, '-')
            % List item at current level
            % This handles lists that are not associated with a key
            if ~isempty(key_stack)
                parent_key = key_stack{end};
                if ~isfield(stack{end-1}, parent_key)
                    stack{end-1}.(parent_key) = {};
                end
                item_value = parse_value(strtrim(trimmed(2:end)));
                if iscell(stack{end-1}.(parent_key))
                    stack{end-1}.(parent_key){end+1} = item_value;
                else
                    stack{end-1}.(parent_key) = {stack{end-1}.(parent_key), item_value};
                end
            end
        end

        i = i + 1;
    end

    data = stack{1};
end

function indent = get_indent(line)
    % Get the indentation level of a line (number of leading spaces)
    indent = 0;
    for i = 1:length(line)
        if line(i) == ' '
            indent = indent + 1;
        elseif line(i) == sprintf('\t')
            indent = indent + 4; % Count tab as 4 spaces
        else
            break;
        end
    end
end

function value = parse_value(str)
    % Parse a value string to appropriate MATLAB type
    str = strtrim(str);

    % Remove trailing comments
    comment_idx = strfind(str, '#');
    if ~isempty(comment_idx)
        str = strtrim(str(1:comment_idx(1)-1));
    end

    % Check for empty
    if isempty(str)
        value = [];
        return;
    end

    % Check for null
    if strcmpi(str, 'null') || strcmpi(str, '~')
        value = [];
        return;
    end

    % Check for boolean
    if strcmpi(str, 'true')
        value = true;
        return;
    elseif strcmpi(str, 'false')
        value = false;
        return;
    end

    % Check for quoted string
    if (startsWith(str, '"') && endsWith(str, '"')) || ...
       (startsWith(str, '''') && endsWith(str, ''''))
        value = str(2:end-1);
        return;
    end

    % Try to parse as number
    num = str2double(str);
    if ~isnan(num)
        value = num;
        return;
    end

    % Otherwise, treat as string
    value = str;
end

function str = remove_quotes(str)
    % Remove surrounding quotes from a string
    if (startsWith(str, '"') && endsWith(str, '"')) || ...
       (startsWith(str, '''') && endsWith(str, ''''))
        str = str(2:end-1);
    end
end

function fieldname = make_valid_fieldname(str)
    % Convert a string to a valid MATLAB field name
    % Replace invalid characters with underscores
    fieldname = regexprep(str, '[^a-zA-Z0-9_]', '_');

    % Ensure it starts with a letter
    if ~isempty(fieldname) && ~isletter(fieldname(1))
        fieldname = ['x' fieldname];
    end

    % Ensure it's not empty
    if isempty(fieldname)
        fieldname = 'field';
    end
end
