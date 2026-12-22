locals {
  region        = get_env("AWS_REGION")
  stage         = get_env("AWS_STAGE")
  account_id    = get_env("AWS_ACCOUNT_ID", "")
  bucket_suffix = local.account_id == "" ? "" : "-${local.account_id}"
  stages = {
    local = {
      name = "Local"
    }
    test = {
      name = "Testing"
    }
    staging = {
      name = "Staging"
    },
    prod = {
      name = "Production"
    }
  }
  service_name   = "tvo-mcp-gateway"
  parameter_path = "/tvo/security-scan"
  # Bucket de state por region y cuenta, como el resto de los componentes: staging (us-east-1) y
  # produccion (us-east-2) nunca comparten state. El state de produccion vivia en el bucket fijo
  # tvo-mcp-tfstate-gateway y se copia a tvo-mcp-gateway-us-east-2-<cuenta> antes del primer apply.
  service_bucket = "${local.service_name}-${local.region}${local.bucket_suffix}"
  tags_file_path = "${get_terragrunt_dir()}/common_tags.json"
  log_retention  = 7
  common_tags = merge(
    { Project = "Titvo" },
    fileexists(local.tags_file_path) ? jsondecode(file(local.tags_file_path)) : {}
  )
}
