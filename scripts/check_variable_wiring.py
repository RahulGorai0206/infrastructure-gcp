#!/usr/bin/env python3
import os
import sys
import re
import glob

# Ensure python-hcl2 is installed
try:
    import hcl2
except ImportError:
    print("::error title=Missing Dependency::python-hcl2 is required. Please install it.")
    sys.exit(1)

def get_hcl_content(directory):
    """
    Parses all .tf files in the directory using python-hcl2 and returns a 
    consolidated dictionary of resources/variables/modules.
    """
    combined = {
        "variable": [],
        "module": []
    }
    
    # We glob for .tf files. Note: hcl2.load accepts a file object.
    tf_files = glob.glob(os.path.join(directory, "*.tf"))
    
    for file_path in tf_files:
        try:
            with open(file_path, 'r') as f:
                data = hcl2.load(f)
                
            # Merge supported blocks into combined dict
            for key in ["variable", "module"]:
                if key in data:
                    # hcl2 returns a list of dicts for blocks, e.g. [{'name': body}, ...]
                    combined[key].extend(data[key])
        except Exception as e:
            # Parser errors can happen on complex/valid HCL features not supported by the lib
            # We log debug but don't crash, as we only care about variable/module structure
            # print(f"DEBUG: Failed to parse {file_path}: {e}")
            pass
            
    return combined

def extract_keys_from_type_string(type_str):
    """
    Extracts keys from a Terraform type string like 'map(object({ ... }))'.
    Leverages hcl2.loads by wrapping the inner content in a dummy structure.
    """
    # Convert to string in case it's not
    type_str = str(type_str)
    
    # Locate 'object({' structure
    idx = type_str.find("object")
    if idx == -1:
        return set()
    
    # Find the opening brace after 'object'
    start_brace = type_str.find("{", idx)
    if start_brace == -1:
        return set()
    
    # Extract balanced content inside the object definition
    count = 1
    content = ""
    i = start_brace + 1
    
    while i < len(type_str):
        char = type_str[i]
        if char == '{':
            count += 1
        elif char == '}':
            count -= 1
        
        if count == 0:
            break
        
        content += char
        i += 1
        
    if not content:
        return set()
        
    # Wrap extracted content in a dummy map to make it valid HCL for parsing
    # content looks like: key = string, key2 = number
    dummy_hcl = f'dummy = {{ {content} }}'
    
    try:
        parsed = hcl2.loads(dummy_hcl)
        if 'dummy' in parsed:
            val = parsed['dummy']
            # Handle list-of-dicts return style of hcl2 if duplicate keys exist or structure varies
            if isinstance(val, dict):
                return set(val.keys())
            elif isinstance(val, list):
                keys = set()
                for item in val:
                    if isinstance(item, dict):
                        keys.update(item.keys())
                return keys
    except Exception:
        # If parsing fails, we can't extract keys
        pass
        
    return set()

def check_directory(directory):
    variables_tf_path = os.path.join(directory, "variables.tf")
    if not os.path.exists(variables_tf_path):
        return False

    # Fully parse directory content
    data = get_hcl_content(directory)
    
    # 1. Find variable "cloud_run" definition
    cloud_run_def = None
    # Data['variable'] is a list of dicts: [{'cloud_run': body}, {'other': body}]
    for var_entry in data.get("variable", []):
        if "cloud_run" in var_entry:
            cloud_run_def = var_entry["cloud_run"]
            break
    
    if not cloud_run_def:
        return False
        
    # Extract keys from type definition
    var_type = cloud_run_def.get("type", "")
    defined_keys = extract_keys_from_type_string(var_type)
    
    if not defined_keys:
        return False

    # 2. Find usage in modules
    used_keys = set()
    found_consumer = False
    
    for mod_entry in data.get("module", []):
        # mod_entry is {module_name: module_body}
        for mod_name, mod_args in mod_entry.items():
            
            # Check if this module iterates over var.cloud_run
            # hcl2 tends to preserve expressions as strings, potentially wrapped in ${}
            for_each = str(mod_args.get("for_each", ""))
            
            is_consumer = "var.cloud_run" in for_each
            
            if is_consumer:
                found_consumer = True
                
                # Check arguments passed to module
                for arg_name, arg_val in mod_args.items():
                    val_str = str(arg_val)
                    
                    # Check for bare usage: passing the whole object
                    # Regex checks for 'each.value' NOT followed by '.' or '['
                    if re.search(r'each\.value(?![.\[])', val_str):
                        # If the whole object is passed, we assume explicit wiring isn't needed/checked here
                        return False 
                    
                    # Check for key access: each.value.KEY
                    for match in re.finditer(r'each\.value\.([a-zA-Z0-9_]+)', val_str):
                        used_keys.add(match.group(1))
                        
                    # Check for key access: each.value["KEY"]
                    for match in re.finditer(r'each\.value\["([a-zA-Z0-9_]+)"\]', val_str):
                        used_keys.add(match.group(1))

    if not found_consumer:
        # If no module consumes the variable, tflint handles that.
        return False

    missing_keys = defined_keys - used_keys
    
    if missing_keys:
        missing_str = ', '.join(sorted(missing_keys))
        message = f"Missing wiring for 'cloud_run' keys: {missing_str}"
        print(f"⚠️  {directory}")
        print(f"   {message}")
        print("-" * 40)
        
        # Emit GitHub Actions error annotation
        target_file = os.path.join(directory, "cloud_run.tf")
        if not os.path.exists(target_file):
            target_file = variables_tf_path
            
        print(f"::error file={target_file},title=Missing Variable Wiring::{message}")
        return True
        
    return False

def main():
    if len(sys.argv) < 2:
        print("Usage: check_variable_wiring.py <root_directory_or_stack_path>")
        sys.exit(1)
        
    path_arg = sys.argv[1]
    issues_found = False
    
    if os.path.isfile(path_arg):
        pass
    elif os.path.exists(os.path.join(path_arg, "variables.tf")):
        print(f"Scanning stack: {path_arg}")
        print("=" * 60)
        if check_directory(path_arg):
            issues_found = True
    else:
        print(f"Scanning recursively in: {path_arg}")
        print("=" * 60)
        for root, dirs, files in os.walk(path_arg):
            if ".terraform" in root or ".git" in root:
                continue
            if "variables.tf" in files:
                if check_directory(root):
                    issues_found = True

    if issues_found:
        sys.exit(1)
    else:
        sys.exit(0)

if __name__ == "__main__":
    main()