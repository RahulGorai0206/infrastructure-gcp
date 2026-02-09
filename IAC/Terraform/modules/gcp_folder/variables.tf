variable "display_name" {
  type        = string
  description = "The display name of the folder."
}

variable "parent" {
  type        = string
  description = "The parent resource of the folder."
}

variable "iam_members_bindings" {
  type        = map(list(string))
  description = "A map of IAM roles to a list of members."
  default     = {}
}
