# Database Forwarding Script

Connect to GCP Cloud SQL instances via SSH tunnel through a forwarding VM.

## Prerequisites

- `gcloud` CLI installed and authenticated
  ```bash
  brew install --cask google-cloud-sdk
  ```
- Access to the `db-forwarding-vm` in the target project

### Setting Up Projects

Create gcloud configurations for each project:

```bash
# Development
gcloud config configurations create rbn-development
gcloud config set project rbn-development --configuration rbn-development

# Production EU
gcloud config configurations create rahul-production-eu
gcloud config set project rahul-production-eu --configuration rahul-production-eu

# Production US
gcloud config configurations create rahul-production-us
gcloud config set project rahul-production-us --configuration rahul-production-us
```

## Usage

### Option 1: Quick Connect (Know the database name)

```bash
./db_forwarding.sh -p <PROJECT_ID> -db <INSTANCE_NAME> -t <reader|writer>
```

**Examples:**
```bash
# Connect to a reader endpoint (replica)
./db_forwarding.sh -p rbn-development -db dev-us-east4-mysql-01-replica -t reader

# Connect to a writer endpoint (master)
./db_forwarding.sh -p rbn-development -db dev-us-east4-mysql-01 -t writer
```

### Option 2: Interactive Mode (Browse instances)

```bash
./db_forwarding.sh
```

This will guide you through:
1. Project selection
2. Instance selection (with reader endpoints shown as tree)
3. Endpoint selection (reader or writer)
4. Security warning confirmation
5. Connection details display
6. SSH tunnel creation

## Command Line Options

```
-p, --project     GCP project ID
-db, --database   Database instance name (requires -t flag)
-t, --type        Endpoint type: 'reader' or 'writer' (required when -db is used)
-h, --help        Show usage information
```

## ⚠️ CRITICAL SECURITY WARNING

**Database grants are CUMULATIVE and there is NO way to separate read access from write access at the database level.**

### If you intend to perform READ-ONLY operations, you MUST:

- ✅ **Verify and validate your SQL commands before executing**
- ✅ **Double-check that you are connected to a READER endpoint (if available)**
- ✅ **Review your commands carefully to ensure they are read-only**

**Be especially careful with:** `UPDATE`, `DELETE`, `INSERT`, `DROP`, `ALTER`, `TRUNCATE`

## Connection Details

After running the script, you'll get:

- **Connection Type**: reader endpoint or writer endpoint
- **DbHost**: The Cloud SQL instance IP address
- **Local Port**: `5433` (PostgreSQL) or `3307` (MySQL)
- **Host**: `127.0.0.1`
- **Username**: Your GCP email
- **Password**: Auto-generated IAM token

## Connection Strings

### PostgreSQL
```bash
PGPASSWORD="<token>" psql -h 127.0.0.1 -p 5433 -U <email> -d postgres
```

### MySQL
```bash
mysql -h 127.0.0.1 --user=<username> --enable-cleartext-plugin --password="<token>" -P 3307
```

## Usage Steps

1. Run the script (creates SSH tunnel in foreground)
2. Open a new terminal (keep tunnel running)
3. Use the connection string from the script
4. Press **Ctrl-C** to close the tunnel when done

## Adjustments to DBeaver

Ensure that SSL is enabled in DBeaver, and that "Verify server certificate" (and everything else on the SSL tab) is unchecked.

## Troubleshooting

- **Not authenticated**: `gcloud auth login`
- **No projects found**: Create configurations using commands in "Setting Up Projects" section
- **Port in use**: Kill existing process on port 5433 (PostgreSQL) or 3307 (MySQL)
- **Database instance not found**: Verify instance name and ensure it's in RUNNABLE state
