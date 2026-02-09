resource "helm_release" "datadog" {
  name       = "datadog"
  repository = "https://helm.datadoghq.com"
  chart      = "datadog"
  version    = "3.137.2"
  namespace  = "default"

  create_namespace = false

  values = [
    file("datadog-values.yaml")
  ]
}
