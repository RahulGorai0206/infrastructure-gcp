resource "kubernetes_role" "snowflake_engineer_access" {
  metadata {
    name      = "snowflake-engineer-access"
    namespace = kubernetes_namespace.kafka_connect_snowflake.metadata[0].name
  }

  rule {
    api_groups = [""]
    resources  = ["pods", "secrets", "configmaps"]
    verbs      = ["get", "list", "watch", "create", "update", "patch", "delete"]
  }

  rule {
    api_groups = ["apps"]
    resources  = ["deployments", "statefulsets"]
    verbs      = ["get", "list", "watch", "create", "update", "patch", "delete"]
  }

  rule {
    api_groups = [""]
    resources  = ["pods/exec"]
    verbs      = ["create"]
  }

  rule {
    api_groups = [""]
    resources  = ["pods/portforward"]
    verbs      = ["create"]
  }
}

resource "kubernetes_role_binding" "snowflake_engineer_access_binding" {
  metadata {
    name      = "snowflake-engineer-access-binding"
    namespace = kubernetes_namespace.kafka_connect_snowflake.metadata[0].name
  }

  role_ref {
    api_group = "rbac.authorization.k8s.io"
    kind      = "Role"
    name      = kubernetes_role.snowflake_engineer_access.metadata[0].name
  }

  subject {
    kind      = "Group"
    name      = "eng7@rahul.com"
    api_group = "rbac.authorization.k8s.io"
  }
}