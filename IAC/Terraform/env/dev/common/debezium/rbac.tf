resource "kubernetes_role" "debezium_engineer_access" {
  metadata {
    name      = "debezium-engineer-access"
    namespace = "debezium"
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

resource "kubernetes_role_binding" "debezium_engineer_access_binding" {
  metadata {
    name      = "debezium-engineer-access-binding"
    namespace = "debezium"
  }

  role_ref {
    api_group = "rbac.authorization.k8s.io"
    kind      = "Role"
    name      = kubernetes_role.debezium_engineer_access.metadata[0].name
  }

  subject {
    kind      = "Group"
    name      = "eng7@rahul.com"
    api_group = "rbac.authorization.k8s.io"
  }
}