# MATLAB YAML Reader

A lightweight YAML file reader for MATLAB that parses YAML files into MATLAB structures.

## Features

- Parse YAML files into MATLAB structures
- Support for key-value pairs
- Support for nested structures
- Support for lists/arrays
- Support for basic data types (strings, numbers, booleans, null)
- Handles comments (automatically ignored)
- Automatic data type conversion

## Usage

### Basic Usage

```matlab
% Read a YAML file
data = read_yaml('config.yaml');

% Access the data
fprintf('Name: %s\n', data.name);
fprintf('Value: %d\n', data.some_value);
```

### Example

Run the example script to see the YAML reader in action:

```matlab
example_usage
```

This will read `example_config.yaml` and display the parsed data structure.

## Function Reference

### read_yaml(filename)

Reads and parses a YAML file.

**Input:**
- `filename` - Path to the YAML file (string)

**Output:**
- `data` - MATLAB structure containing the parsed YAML data

**Example:**
```matlab
config = read_yaml('my_config.yaml');
```

## Supported YAML Features

### Key-Value Pairs
```yaml
name: John Doe
age: 30
active: true
```

### Nested Structures
```yaml
person:
  name: John Doe
  address:
    street: 123 Main St
    city: Boston
```

### Lists/Arrays
```yaml
fruits:
  - apple
  - banana
  - orange

numbers:
  - 1
  - 2
  - 3
```

### Data Types
- **Strings**: `name: "John"` or `name: John`
- **Numbers**: `age: 30` or `price: 19.99`
- **Booleans**: `active: true` or `enabled: false`
- **Null**: `value: null` or `value: ~`

### Comments
```yaml
# This is a comment
name: John  # This is also a comment
```

## Limitations

This is a basic YAML parser that handles common YAML structures. It may not support:
- Complex YAML features (anchors, aliases, tags)
- Multi-line strings with special formatting
- Very deeply nested structures
- All edge cases of the full YAML specification

For complex YAML parsing needs, consider using:
- MATLAB's built-in `jsondecode()` with YAML-to-JSON conversion
- Third-party YAML libraries like yamlmatlab

## Files

- `read_yaml.m` - Main YAML reader function
- `example_config.yaml` - Example YAML configuration file
- `example_usage.m` - Example script demonstrating usage
- `README.md` - This documentation file

## License

This code is provided as-is for educational and practical purposes.
