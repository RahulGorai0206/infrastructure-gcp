# Terraform Dependency Mapper

This tool analyzes a Terraform monorepo to build a dependency graph of modules. It supports:
- **Explicit Dependencies**: `module "name" { source = "..." }`
- **Remote State Dependencies**: `data "terraform_remote_state" "name" { ... }`
- **Variable Resolution**: Resolves variables used in remote state configuration by parsing `terraform.tfvars` and `*.auto.tfvars`.

## Usage

### Generate Dependency Graph
```bash
python3 scripts/tf_dep_map.py --graph-output graph.json
```

### Find Affected Modules from Changed Files
```bash
python3 scripts/tf_dep_map.py --files path/to/file1.tf path/to/file2.tf
```

### Output for GitHub Actions Matrix
```bash
python3 scripts/tf_dep_map.py --files path/to/file1.tf --output matrix
```

## Testing

A verification script is included to test the tool against known scenarios in the repository:

```bash
python3 scripts/verify_dep_map.py
```

This script verifies:
- Direct module dependencies
- Remote state dependencies (with variable resolution)
- Leaf node changes
- Shared module changes

