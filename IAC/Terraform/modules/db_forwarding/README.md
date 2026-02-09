# Database Forwarding Application

This Terraform configuration deploys a secure database forwarding VM for accessing Cloud SQL databases from management VMs in GCP.

## 🎯 Purpose

The database forwarding application provides a secure SSH tunnel gateway for accessing private Cloud SQL databases from management VMs. Since Cloud SQL instances are private by default, this VM acts as an intermediary gateway that allows management VMs to establish encrypted SSH tunnels for database connectivity through the private network.

## 🏗️ Architecture

```
┌─────────────────┐    ┌──────────────────┐    ┌─────────────────┐
│  Management VM  │───▶│  DB Forwarding   │───▶│   Cloud SQL     │
│                 │    │       VM         │    │   (Private)     │
│                 │    │  (SSH Tunnel)    │    │                 │
└─────────────────┘    └──────────────────┘    └─────────────────┘
```

## 📋 Prerequisites

- Terraform >= 1.0
- Google Cloud Provider >= 5.0
- GCP Project with appropriate permissions
- Existing VPC network and subnetwork

## 🚀 Quick Start

1. **Initialize Terraform**:
   ```bash
   terraform init
   ```

2. **Plan the deployment**:
   ```bash
   terraform plan
   ```

3. **Apply the configuration**:
   ```bash
   terraform apply
   ```

## 🔧 Configuration

### Required Variables

| Variable | Description | Type | Default |
|----------|-------------|------|---------|
| `project_id` | GCP Project ID | `string` | - |

### Optional Variables

| Variable | Description | Type | Default |
|----------|-------------|------|---------|
| `vm_name` | VM instance name | `string` | `"db-forwarding-vm"` |
| `vm_description` | VM description | `string` | `"Database Forwarding VM"` |
| `machine_type` | VM machine type | `string` | `"e2-standard-2"` |
| `zone` | GCP zone | `string` | `"us-east4-a"` |
| `disk_size` | Boot disk size (GB) | `number` | `100` |
| `network_ip` | VM internal IP | `string` | `"10.1.0.6"` |
| `database_ports` | Database ports to allow | `list(string)` | `["3306", "5432"]` |

## 🛡️ Security Features

- **Private Network Only**: VM has no external IP address
- **IAP-Only SSH Access**: SSH restricted to Google IAP IPs (`35.235.240.0/20`)
- **Shielded VM**: Secure boot, vTPM, and integrity monitoring enabled
- **Minimal IAM**: Service account has only required Cloud SQL permissions
- **Network Isolation**: Private VPC with specific firewall rules

## 📊 Outputs

The module provides comprehensive outputs for integration:

### VM Information
```hcl
output "db_forwarding_vm_info" {
  value = {
    name         = "dev-db-forwarding-vm"
    id           = "projects/rbn-development/zones/us-east4-a/instances/dev-db-forwarding-vm"
    internal_ip  = "10.1.1.6"
    external_ip  = null
    zone         = "us-east4-a"
  }
}
```

### Service Account Information
```hcl
output "db_forwarding_service_account" {
  value = {
    email = "db-forwarding-sa@rbn-development.iam.gserviceaccount.com"
    name  = "projects/rbn-development/serviceAccounts/db-forwarding-sa@rbn-development.iam.gserviceaccount.com"
  }
}
```

## 🔐 Access Methods

### SSH via IAP (Identity-Aware Proxy)

1. **Enable IAP for the VM**:
   ```bash
   gcloud compute instances add-iam-policy-binding dev-db-forwarding-vm \
     --zone=us-east4-a \
     --member=user:your-email@domain.com \
     --role=roles/iap.tunnelResourceAccessor
   ```

2. **Connect via SSH**:
   ```bash
   gcloud compute ssh dev-db-forwarding-vm --zone=us-east4-a --tunnel-through-iap
   ```

### Database Tunneling

1. **Create SSH tunnel**:
   ```bash
   gcloud compute ssh dev-db-forwarding-vm \
     --zone=us-east4-a \
     --tunnel-through-iap \
     -- -L 3306:CLOUD_SQL_IP:3306 -N
   ```

2. **Connect to database**:
   ```bash
   mysql -h 127.0.0.1 -P 3306 -u username -p
   ```

## 🏷️ Resource Labels

All resources are tagged with:
- `environment`: "development"
- `purpose`: "db-forwarding"
- `goog-terraform-provisioned`: "true"
- `managed-by`: "terraform"

## 🔄 Lifecycle Management

### Updates
- VM configuration changes require recreation
- Disk changes are preserved (auto_delete = false)
- Firewall rules can be updated without VM recreation

### Backup
- Boot disk is persistent and not auto-deleted
- Consider snapshotting for backup purposes

## 🚨 Troubleshooting

### Common Issues

1. **IAP Access Denied**:
   - Ensure IAP is enabled for the project
   - Check IAM permissions for `roles/iap.tunnelResourceAccessor`

2. **SSH Connection Failed**:
   - Verify firewall rules are applied
   - Check VM is running and accessible

3. **Database Connection Failed**:
   - Verify Cloud SQL instance is running
   - Check network connectivity between VM and Cloud SQL

### Debug Commands

```bash
# Check VM status
gcloud compute instances describe dev-db-forwarding-vm --zone=us-east4-a

# Check firewall rules
gcloud compute firewall-rules list --filter="name~db-forwarding"

# Check service account permissions
gcloud projects get-iam-policy rbn-development
```

## 📚 Additional Resources

- [GCP IAP Documentation](https://cloud.google.com/iap/docs/)
- [Cloud SQL Connection Methods](https://cloud.google.com/sql/docs/mysql/connect-overview)
- [Terraform Google Provider](https://registry.terraform.io/providers/hashicorp/google/latest/docs)

## 🤝 Contributing

1. Follow Terraform best practices
2. Update documentation for any changes
3. Test in development environment first
4. Use meaningful commit messages

## 📄 License

This configuration is part of the Rahul infrastructure and follows company policies.