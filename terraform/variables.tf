variable "do_token" {
  description = "DigitalOcean API token used by OpenTofu."
  type        = string
  sensitive   = true
}

variable "github_token" {
  description = "GitHub token that can add a deploy key to the devops repo (fine-grained PAT: Administration + Contents read/write on that repo)."
  type        = string
  sensitive   = true
}

variable "github_owner" {
  description = "GitHub user or org that owns the devops repo."
  type        = string
}

variable "github_repo" {
  description = "Name of this repo on GitHub."
  type        = string
  default     = "devops"
}

variable "name" {
  description = "Name used for the cluster, VPC, load balancer and DO project."
  type        = string
  default     = "side-projects"
}

variable "region" {
  description = "DigitalOcean region. fra1 (Frankfurt) is the closest DOKS region to Israel."
  type        = string
  default     = "fra1"
}

variable "node_size" {
  type    = string
  default = "s-2vcpu-4gb"
}

variable "min_nodes" {
  type    = number
  default = 1
}

variable "max_nodes" {
  type    = number
  default = 3
}

variable "domains" {
  description = "DNS zones hosted in Cloudflare. Their records are set in dns.tf (local.hosts, local.records)."
  type        = list(string)
  default = [
    "leeransetton.com",
    "sqloutputtojson.com",
    "gamadanak.com",
  ]
}

variable "flux_ssh_key_file" {
  description = "Path to the private SSH key Flux uses for the repo (public key at the same path + .pub). Create with: ssh-keygen -t ed25519 -N \"\" -f <path>"
  type        = string
}

variable "sops_age_key_file" {
  description = "Path to the age private key file Flux uses to decrypt *.sops.yaml secrets."
  type        = string
}


variable "cloudflare_api_token" {
  description = "Cloudflare API token (custom: Zone Edit, Zone Settings Edit, DNS Edit on all zones of the account)."
  type        = string
  sensitive   = true
}

variable "cloudflare_account_id" {
  description = "Cloudflare account that owns the zones."
  type        = string
}

variable "spaces_access_id" {
  description = "Spaces access key ID used to manage buckets (can be the same key as in backend.hcl)."
  type        = string
  sensitive   = true
}

variable "spaces_secret_key" {
  description = "Spaces secret key matching spaces_access_id."
  type        = string
  sensitive   = true
}
