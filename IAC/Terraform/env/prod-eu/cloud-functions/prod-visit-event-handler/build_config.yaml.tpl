options:
  logging: CLOUD_LOGGING_ONLY
projectId: ${project_id}
steps:
  - name: us-east4-docker.pkg.dev/serverless-runtimes/utilities/gcs-fetcher:public-image-next
    args:
    - --type=ZipArchive
    - --location=${google_function_source}
    - --timeout_gcs=false
  - name: gcr.io/cloud-builders/gcloud
    entrypoint: sh
    args:
    - '-c'
    - |
      cat << EOF > project.toml
      [[build.env]]
      name = "GOOGLE_FUNCTION_TARGET"
      value = "${google_function_target_value}"
      [[build.env]]
      name = "GOOGLE_RUNTIME_VERSION"
      value = "${node_version}"
      [[build.env]]
      name = "GOOGLE_VENDOR_NPM_DEPENDENCIES"
      value =  "true"
      [[build.env]]
      name = "GOOGLE_NODE_RUN_SCRIPTS"
      value =  ""
      [[build.env]]
      name = "YARN_IGNORE_SCRIPTS"
      value = "true"
      EOF
  - name: 'gcr.io/cloud-builders/gcloud'
    entrypoint: sh
    args:
    - '-c'
    - |
      ls -a
  - name: gcr.io/k8s-skaffold/pack
    entrypoint: pack
    args:
    - build
    - ${google_function_container_image}
    - --builder
    - gcr.io/buildpacks/builder:latest
    - --network
    - cloudbuild
images:
  - ${google_function_container_image}
