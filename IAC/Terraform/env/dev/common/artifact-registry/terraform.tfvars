/******************************************
  Details of COMMON Artifact Repository
 *****************************************/

project_id = "rbn-development"

repo = {
  base-images = {
    repo_name   = "base-images"
    region      = "us-east4"
    format      = "DOCKER"
    description = "For Base Docker Images"
    labels = {
      environment = "dev",
      purpose     = "base-image",
      region      = "us-east4"
    }
    immutable_tags = false,
    cleanup_policies = {
      "policy_1" = {
        action = "DELETE",
        condition = {
          tag_state  = "UNTAGGED",
          older_than = "7d"
        }
      },
      "policy_2" = {
        action = "DELETE",
        condition = {
          tag_state    = "TAGGED",
          tag_prefixes = ["main", "master"]
          older_than   = "30d"
        }
      },
      "policy_3" = {
        action = "KEEP",
        condition = {
          tag_state    = "TAGGED",
          tag_prefixes = ["dev", "staging", "production", "v"]
        }
      }
    }
  },
  repo_03 = {
    repo_name   = "dev-us-east4-cloud-function-images-gar"
    region      = "us-east4"
    format      = "DOCKER"
    description = "For Docker Images"
    labels = {
      environment = "dev",
      purpose     = "cloud-function",
      region      = "us-east4"
    }
    immutable_tags = false,
    cleanup_policies = {
      "policy_1" = {
        action = "DELETE",
        condition = {
          tag_state  = "UNTAGGED",
          older_than = "7d"
        }
      },
      "policy_2" = {
        action = "DELETE",
        condition = {
          tag_state    = "TAGGED",
          tag_prefixes = ["main", "master"]
          older_than   = "30d"
        }
      },
      "policy_3" = {
        action = "KEEP",
        condition = {
          tag_state    = "TAGGED",
          tag_prefixes = ["dev", "staging", "production", "v"]
        }
      }
    }
  },
  repo_04 = {
    repo_name   = "dataflow-images-gar"
    region      = "us-east4"
    format      = "DOCKER"
    description = "For Docker Images"
    labels = {
      environment = "dev",
      purpose     = "dataflow",
      region      = "us-east4"
    }
    immutable_tags = false,
    cleanup_policies = {
      "policy_1" = {
        action = "DELETE",
        condition = {
          tag_state  = "UNTAGGED",
          older_than = "7d"
        }
      },
      "policy_2" = {
        action = "DELETE",
        condition = {
          tag_state    = "TAGGED",
          tag_prefixes = ["main", "master"]
          older_than   = "30d"
        }
      },
      "policy_3" = {
        action = "KEEP",
        condition = {
          tag_state    = "TAGGED",
          tag_prefixes = ["dev", "staging", "production", "v"]
        }
      }
    }
  },
  repo_05 = {
    repo_name   = "debezium-kafka-gar"
    region      = "us-east4"
    format      = "DOCKER"
    description = "For Docker Images"
    labels = {
      environment = "dev",
      purpose     = "debezium-kafka",
      region      = "us-east4"
    }
    immutable_tags = false,
    cleanup_policies = {
      "policy_1" = {
        action = "DELETE",
        condition = {
          tag_state  = "UNTAGGED",
          older_than = "7d"
        }
      },
      "policy_2" = {
        action = "DELETE",
        condition = {
          tag_state    = "TAGGED",
          tag_prefixes = ["main", "master"]
          older_than   = "30d"
        }
      },
      "policy_3" = {
        action = "KEEP",
        condition = {
          tag_state    = "TAGGED",
          tag_prefixes = ["dev", "staging", "production", "v"]
        }
      }
    }
  },
  repo_06 = {
    repo_name   = "kafka-snowflake-gar"
    region      = "us-east4"
    format      = "DOCKER"
    description = "For Snowflake Debezium Docker Images"
    labels = {
      environment = "dev",
      purpose     = "kafka-snowflake",
      region      = "us-east4"
    }
    immutable_tags = false,
    cleanup_policies = {
      "policy_1" = {
        action = "DELETE",
        condition = {
          tag_state  = "UNTAGGED",
          older_than = "7d"
        }
      },
      "policy_2" = {
        action = "DELETE",
        condition = {
          tag_state    = "TAGGED",
          tag_prefixes = ["main", "master"]
          older_than   = "30d"
        }
      },
      "policy_3" = {
        action = "KEEP",
        condition = {
          tag_state    = "TAGGED",
          tag_prefixes = ["dev", "staging", "production", "v"]
        }
      }
    }
  },
  "php" = {
    repo_name   = "php"
    region      = "us-east4"
    format      = "DOCKER"
    description = "For php Docker Images"
    labels = {
      environment = "dev"
      purpose     = "mirrored-base-image"
      region      = "us-east4"
      external    = "true"
    }
    immutable_tags = false
    cleanup_policies = {
      "policy_1" = {
        action = "DELETE"
        condition = {
          tag_state  = "UNTAGGED"
          older_than = "7d"
        }
      }
    }
  },
  "node" = {
    repo_name   = "node"
    region      = "us-east4"
    format      = "DOCKER"
    description = "For node Docker Images"
    labels = {
      environment = "dev"
      purpose     = "mirrored-base-image"
      region      = "us-east4"
      external    = "true"
    }
    immutable_tags = false
    cleanup_policies = {
      "policy_1" = {
        action = "DELETE"
        condition = {
          tag_state  = "UNTAGGED"
          older_than = "7d"
        }
      }
    }
  },
  "debian" = {
    repo_name   = "debian"
    region      = "us-east4"
    format      = "DOCKER"
    description = "For debian Docker Images"
    labels = {
      environment = "dev"
      purpose     = "mirrored-base-image"
      region      = "us-east4"
      external    = "true"
    }
    immutable_tags = false
    cleanup_policies = {
      "policy_1" = {
        action = "DELETE"
        condition = {
          tag_state  = "UNTAGGED"
          older_than = "7d"
        }
      }
    }
  },
  "golang" = {
    repo_name   = "golang"
    region      = "us-east4"
    format      = "DOCKER"
    description = "For golang Docker Images"
    labels = {
      environment = "dev"
      purpose     = "mirrored-base-image"
      region      = "us-east4"
      external    = "true"
    }
    immutable_tags = false
    cleanup_policies = {
      "policy_1" = {
        action = "DELETE"
        condition = {
          tag_state  = "UNTAGGED"
          older_than = "7d"
        }
      }
    }
  },
  "gradle" = {
    repo_name   = "gradle"
    region      = "us-east4"
    format      = "DOCKER"
    description = "For gradle Docker Images"
    labels = {
      environment = "dev"
      purpose     = "mirrored-base-image"
      region      = "us-east4"
      external    = "true"
    }
    immutable_tags = false
    cleanup_policies = {
      "policy_1" = {
        action = "DELETE"
        condition = {
          tag_state  = "UNTAGGED"
          older_than = "7d"
        }
      }
    }
  },
  "adoptopenjdk-openjdk8" = {
    repo_name   = "adoptopenjdk"
    region      = "us-east4"
    format      = "DOCKER"
    description = "For adoptopenjdk/openjdk8 Docker Images"
    labels = {
      environment = "dev"
      purpose     = "mirrored-base-image"
      region      = "us-east4"
      external    = "true"
    }
    immutable_tags = false
    cleanup_policies = {
      "policy_1" = {
        action = "DELETE"
        condition = {
          tag_state  = "UNTAGGED"
          older_than = "7d"
        }
      }
    }
  },
  "nginx" = {
    repo_name   = "nginx"
    region      = "us-east4"
    format      = "DOCKER"
    description = "For nginx Docker Images"
    labels = {
      environment = "dev"
      purpose     = "mirrored-base-image"
      region      = "us-east4"
      external    = "true"
    }
    immutable_tags = false
    cleanup_policies = {
      "policy_1" = {
        action = "DELETE"
        condition = {
          tag_state  = "UNTAGGED"
          older_than = "7d"
        }
      }
    }
  },
  "mysql" = {
    repo_name   = "mysql"
    region      = "us-east4"
    format      = "DOCKER"
    description = "For mysql Docker Images"
    labels = {
      environment = "dev"
      purpose     = "mirrored-base-image"
      region      = "us-east4"
      external    = "true"
    }
    immutable_tags = false
    cleanup_policies = {
      "policy_1" = {
        action = "DELETE"
        condition = {
          tag_state  = "UNTAGGED"
          older_than = "7d"
        }
      }
    }
  },
  "postgres" = {
    repo_name   = "postgres"
    region      = "us-east4"
    format      = "DOCKER"
    description = "For postgres Docker Images"
    labels = {
      environment = "dev"
      purpose     = "mirrored-base-image"
      region      = "us-east4"
      external    = "true"
    }
    immutable_tags = false
    cleanup_policies = {
      "policy_1" = {
        action = "DELETE"
        condition = {
          tag_state  = "UNTAGGED"
          older_than = "7d"
        }
      }
    }
  },
  "roribio16-alpine-sqs" = {
    repo_name   = "roribio16"
    region      = "us-east4"
    format      = "DOCKER"
    description = "For roribio16/alpine-sqs Docker Images"
    labels = {
      environment = "dev"
      purpose     = "mirrored-base-image"
      region      = "us-east4"
      external    = "true"
    }
    immutable_tags = false
    cleanup_policies = {
      "policy_1" = {
        action = "DELETE"
        condition = {
          tag_state  = "UNTAGGED"
          older_than = "7d"
        }
      }
    }
  },
  "localstack-localstack" = {
    repo_name   = "localstack"
    region      = "us-east4"
    format      = "DOCKER"
    description = "For localstack/localstack Docker Images"
    labels = {
      environment = "dev"
      purpose     = "mirrored-base-image"
      region      = "us-east4"
      external    = "true"
    }
    immutable_tags = false
    cleanup_policies = {
      "policy_1" = {
        action = "DELETE"
        condition = {
          tag_state  = "UNTAGGED"
          older_than = "7d"
        }
      }
    }
  },
  "mdillon-postgis" = {
    repo_name   = "mdillon"
    region      = "us-east4"
    format      = "DOCKER"
    description = "For mdillon/postgis Docker Images"
    labels = {
      environment = "dev"
      purpose     = "mirrored-base-image"
      region      = "us-east4"
      external    = "true"
    }
    immutable_tags = false
    cleanup_policies = {
      "policy_1" = {
        action = "DELETE"
        condition = {
          tag_state  = "UNTAGGED"
          older_than = "7d"
        }
      }
    }
  },
  "scality-s3server" = {
    repo_name   = "scality"
    region      = "us-east4"
    format      = "DOCKER"
    description = "For scality/s3server Docker Images"
    labels = {
      environment = "dev"
      purpose     = "mirrored-base-image"
      region      = "us-east4"
      external    = "true"
    }
    immutable_tags = false
    cleanup_policies = {
      "policy_1" = {
        action = "DELETE"
        condition = {
          tag_state  = "UNTAGGED"
          older_than = "7d"
        }
      }
    }
  },
  "dwmkerr-dynamodb" = {
    repo_name   = "dwmkerr"
    region      = "us-east4"
    format      = "DOCKER"
    description = "For dwmkerr/dynamodb Docker Images"
    labels = {
      environment = "dev"
      purpose     = "mirrored-base-image"
      region      = "us-east4"
      external    = "true"
    }
    immutable_tags = false
    cleanup_policies = {
      "policy_1" = {
        action = "DELETE"
        condition = {
          tag_state  = "UNTAGGED"
          older_than = "7d"
        }
      }
    }
  },
  "amazon-dynamodb-local" = {
    repo_name   = "amazon"
    region      = "us-east4"
    format      = "DOCKER"
    description = "For amazon/dynamodb-local Docker Images"
    labels = {
      environment = "dev"
      purpose     = "mirrored-base-image"
      region      = "us-east4"
      external    = "true"
    }
    immutable_tags = false
    cleanup_policies = {
      "policy_1" = {
        action = "DELETE"
        condition = {
          tag_state  = "UNTAGGED"
          older_than = "7d"
        }
      }
    }
  },
  "redis" = {
    repo_name   = "redis"
    region      = "us-east4"
    format      = "DOCKER"
    description = "For redis Docker Images"
    labels = {
      environment = "dev"
      purpose     = "mirrored-base-image"
      region      = "us-east4"
      external    = "true"
    }
    immutable_tags = false
    cleanup_policies = {
      "policy_1" = {
        action = "DELETE"
        condition = {
          tag_state  = "UNTAGGED"
          older_than = "7d"
        }
      }
    }
  },
  "rust" = {
    repo_name   = "rust"
    region      = "us-east4"
    format      = "DOCKER"
    description = "For rust Docker Images"
    labels = {
      environment = "dev"
      purpose     = "mirrored-base-image"
      region      = "us-east4"
      external    = "true"
    }
    immutable_tags = false
    cleanup_policies = {
      "policy_1" = {
        action = "DELETE"
        condition = {
          tag_state  = "UNTAGGED"
          older_than = "7d"
        }
      }
    }
  },
  "swaggerapi-swagger-codegen-cli" = {
    repo_name   = "swaggerapi"
    region      = "us-east4"
    format      = "DOCKER"
    description = "For swaggerapi/swagger-codegen-cli Docker Images"
    labels = {
      environment = "dev"
      purpose     = "mirrored-base-image"
      region      = "us-east4"
      external    = "true"
    }
    immutable_tags = false
    cleanup_policies = {
      "policy_1" = {
        action = "DELETE"
        condition = {
          tag_state  = "UNTAGGED"
          older_than = "7d"
        }
      }
    }
  },
  "frolvlad-alpine-glibc" = {
    repo_name   = "frolvlad"
    region      = "us-east4"
    format      = "DOCKER"
    description = "For frolvlad/alpine-glibc Docker Images"
    labels = {
      environment = "dev"
      purpose     = "mirrored-base-image"
      region      = "us-east4"
      external    = "true"
    }
    immutable_tags = false
    cleanup_policies = {
      "policy_1" = {
        action = "DELETE"
        condition = {
          tag_state  = "UNTAGGED"
          older_than = "7d"
        }
      }
    }
  }
  "gcr-io-datadoghq-agent" = {
    repo_name   = "gcr.io/datadoghq"
    region      = "us-east4"
    format      = "DOCKER"
    description = "For gcr.io/datadoghq/agent Docker Images"
    labels = {
      environment = "dev"
      purpose     = "mirrored-base-image"
      region      = "us-east4"
      external    = "true"
    }
    immutable_tags = false
    cleanup_policies = {
      "policy_1" = {
        action = "DELETE"
        condition = {
          tag_state  = "UNTAGGED"
          older_than = "7d"
        }
      }
    }
  },
  "buildkite-puppeteer" = {
    repo_name   = "buildkite"
    region      = "us-east4"
    format      = "DOCKER"
    description = "For buildkite/puppeteer Docker Images"
    labels = {
      environment = "dev"
      purpose     = "mirrored-base-image"
      region      = "us-east4"
      external    = "true"
    }
    immutable_tags = false
    cleanup_policies = {
      "policy_1" = {
        action = "DELETE"
        condition = {
          tag_state  = "UNTAGGED"
          older_than = "7d"
        }
      }
    }
  },
  "ubuntu" = {
    repo_name   = "ubuntu"
    region      = "us-east4"
    format      = "DOCKER"
    description = "For ubuntu Docker Images"
    labels = {
      environment = "dev"
      purpose     = "mirrored-base-image"
      region      = "us-east4"
      external    = "true"
    }
    immutable_tags = false
    cleanup_policies = {
      "policy_1" = {
        action = "DELETE"
        condition = {
          tag_state  = "UNTAGGED"
          older_than = "7d"
        }
      }
    }
  },
  "python" = {
    repo_name   = "python"
    region      = "us-east4"
    format      = "DOCKER"
    description = "For python Docker Images"
    labels = {
      environment = "dev"
      purpose     = "mirrored-base-image"
      region      = "us-east4"
      external    = "true"
    }
    immutable_tags = false
    cleanup_policies = {
      "policy_1" = {
        action = "DELETE"
        condition = {
          tag_state  = "UNTAGGED"
          older_than = "7d"
        }
      }
    }
  },
  "ghcr-io-eventstore-eventstore" = {
    repo_name   = "ghcr.io/eventstore"
    region      = "us-east4"
    format      = "DOCKER"
    description = "For ghcr.io/eventstore/eventstore Docker Images"
    labels = {
      environment = "dev"
      purpose     = "mirrored-base-image"
      region      = "us-east4"
      external    = "true"
    }
    immutable_tags = false
    cleanup_policies = {
      "policy_1" = {
        action = "DELETE"
        condition = {
          tag_state  = "UNTAGGED"
          older_than = "7d"
        }
      }
    }
  },
  "quay-io-squarespace-pgbedrock" = {
    repo_name   = "quay.io/squarespace"
    region      = "us-east4"
    format      = "DOCKER"
    description = "For quay.io/squarespace/pgbedrock Docker Images"
    labels = {
      environment = "dev"
      purpose     = "mirrored-base-image"
      region      = "us-east4"
      external    = "true"
    }
    immutable_tags = false
    cleanup_policies = {
      "policy_1" = {
        action = "DELETE"
        condition = {
          tag_state  = "UNTAGGED"
          older_than = "7d"
        }
      }
    }
  },
  "ghcr-io-apollographql-router" = {
    repo_name   = "ghcr.io/apollographql"
    region      = "us-east4"
    format      = "DOCKER"
    description = "For ghcr.io/apollographql/router Docker Images"
    labels = {
      environment = "dev"
      purpose     = "mirrored-base-image"
      region      = "us-east4"
      external    = "true"
    }
    immutable_tags = false
    cleanup_policies = {
      "policy_1" = {
        action = "DELETE"
        condition = {
          tag_state  = "UNTAGGED"
          older_than = "7d"
        }
      }
    }
  },
  "gcr-io-distroless-cc-debian11" = {
    repo_name   = "gcr.io/distroless"
    region      = "us-east4"
    format      = "DOCKER"
    description = "For gcr.io/distroless/cc-debian11 Docker Images"
    labels = {
      environment = "dev"
      purpose     = "mirrored-base-image"
      region      = "us-east4"
      external    = "true"
    }
    immutable_tags = false
    cleanup_policies = {
      "policy_1" = {
        action = "DELETE"
        condition = {
          tag_state  = "UNTAGGED"
          older_than = "7d"
        }
      }
    }
  },
  "gcr-io-astral-sh-uv" = {
    repo_name   = "gcr.io/astral"
    region      = "us-east4"
    format      = "DOCKER"
    description = "For gcr.io/astral-sh/uv Docker Images"
    labels = {
      environment = "dev"
      purpose     = "mirrored-base-image"
      region      = "us-east4"
      external    = "true"
    }
    immutable_tags = false
    cleanup_policies = {
      "policy_1" = {
        action = "DELETE"
        condition = {
          tag_state  = "UNTAGGED"
          older_than = "7d"
        }
      }
    }
  },
  "hashicorp-terraform" = {
    repo_name   = "hashicorp"
    region      = "us-east4"
    format      = "DOCKER"
    description = "For hashicorp/terraform Docker Images"
    labels = {
      environment = "dev"
      purpose     = "mirrored-base-image"
      region      = "us-east4"
      external    = "true"
    }
    immutable_tags = false
    cleanup_policies = {
      "policy_1" = {
        action = "DELETE"
        condition = {
          tag_state  = "UNTAGGED"
          older_than = "7d"
        }
      }
    }
  },
  "oittaa-gcp-storage-emulator" = {
    repo_name   = "oittaa"
    region      = "us-east4"
    format      = "DOCKER"
    description = "For oittaa/gcp-storage-emulator Docker Images"
    labels = {
      environment = "dev"
      purpose     = "mirrored-base-image"
      region      = "us-east4"
      external    = "true"
    }
    immutable_tags = false
    cleanup_policies = {
      "policy_1" = {
        action = "DELETE"
        condition = {
          tag_state  = "UNTAGGED"
          older_than = "7d"
        }
      }
    }
  },
  "mockserver-mockserver" = {
    repo_name   = "mockserver"
    region      = "us-east4"
    format      = "DOCKER"
    description = "For mockserver/mockserver Docker Images"
    labels = {
      environment = "dev"
      purpose     = "mirrored-base-image"
      region      = "us-east4"
      external    = "true"
    }
    immutable_tags = false
    cleanup_policies = {
      "policy_1" = {
        action = "DELETE"
        condition = {
          tag_state  = "UNTAGGED"
          older_than = "7d"
        }
      }
    }
  },
  "fabiocicerchia-nginx-lua" = {
    repo_name   = "fabiocicerchia"
    region      = "us-east4"
    format      = "DOCKER"
    description = "For fabiocicerchia/nginx-lua Docker Images"
    labels = {
      environment = "dev"
      purpose     = "mirrored-base-image"
      region      = "us-east4"
      external    = "true"
    }
    immutable_tags = false
    cleanup_policies = {
      "policy_1" = {
        action = "DELETE"
        condition = {
          tag_state  = "UNTAGGED"
          older_than = "7d"
        }
      }
    }
  },
  "dunglas-frankenphp" = {
    repo_name   = "dunglas"
    region      = "us-east4"
    format      = "DOCKER"
    description = "For dunglas/frankenphp Docker Images"
    labels = {
      environment = "dev"
      purpose     = "mirrored-base-image"
      region      = "us-east4"
      external    = "true"
    }
    immutable_tags = false
    cleanup_policies = {
      "policy_1" = {
        action = "DELETE"
        condition = {
          tag_state  = "UNTAGGED"
          older_than = "7d"
        }
      }
    }
  },
  "litestream-litestream" = {
    repo_name   = "litestream"
    region      = "us-east4"
    format      = "DOCKER"
    description = "For litestream/litestream Docker Images"
    labels = {
      environment = "dev"
      purpose     = "mirrored-base-image"
      region      = "us-east4"
      external    = "true"
    }
    immutable_tags = false
    cleanup_policies = {
      "policy_1" = {
        action = "DELETE"
        condition = {
          tag_state  = "UNTAGGED"
          older_than = "7d"
        }
      }
    }
  },
  "docker" = {
    repo_name   = "docker"
    region      = "us-east4"
    format      = "DOCKER"
    description = "For docker Docker Images"
    labels = {
      environment = "dev"
      purpose     = "mirrored-base-image"
      region      = "us-east4"
      external    = "true"
    }
    immutable_tags = false
    cleanup_policies = {
      "policy_1" = {
        action = "DELETE"
        condition = {
          tag_state  = "UNTAGGED"
          older_than = "7d"
        }
      }
    }
  }
  "adobe-s3mock" = {
    repo_name   = "adobe"
    region      = "us-east4"
    format      = "DOCKER"
    description = "For adobe/s3mock Docker Images"
    labels = {
      environment = "dev"
      purpose     = "mirrored-base-image"
      region      = "us-east4"
      external    = "true"
    }
    immutable_tags = false
    cleanup_policies = {
      "policy_1" = {
        action = "DELETE"
        condition = {
          tag_state  = "UNTAGGED"
          older_than = "7d"
        }
      }
    }
  },
  "fsouza-fake-gcs-server" = {
    repo_name   = "fsouza"
    region      = "us-east4"
    format      = "DOCKER"
    description = "For fsouza/fake-gcs-server Docker Images"
    labels = {
      environment = "dev"
      purpose     = "mirrored-base-image"
      region      = "us-east4"
      external    = "true"
    }
    immutable_tags = false
    cleanup_policies = {
      "policy_1" = {
        action = "DELETE"
        condition = {
          tag_state  = "UNTAGGED"
          older_than = "7d"
        }
      }
    }
  },
  "rahulsights" = {
    repo_name   = "rahulsights"
    region      = "us-east4"
    format      = "PYTHON"
    description = "For rahulsights Python package"
    labels = {
      environment = "dev"
      purpose     = "python-package"
      region      = "us-east4"
    }
    immutable_tags   = false
    cleanup_policies = {}
  }
  "gha-dev-runner" = {
    repo_name   = "gha-dev-runner"
    region      = "us-east4"
    format      = "DOCKER"
    description = "For self-hosted GHA runners for dev repos"
    labels = {
      environment = "dev"
      purpose     = "gha-self-hosted-runner"
      region      = "us-east4"
    }
    immutable_tags = false
    cleanup_policies = {
      "policy_1" = {
        action = "DELETE"
        condition = {
          tag_state  = "UNTAGGED"
          older_than = "7d"
        }
      }
    }
  },
}
