variable "aws_region" {
  description = "AWS Region"
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Project name"
  type        = string
  default     = "LUCAS-TERRAFORM-TEST"
}

#CodePipeline name

variable "codepipeline_name" {
  description = "Pipeline name"
  type        = string
  default     = "LUCAS-TERRAFORM-TEST-QA"
}

#CodeBuild project name
variable "codebuild_project_name" {
  description = "CodeBuild project name"
  type        = string
  default     = "LUCAS-TERRAFORM-TEST-QA"
}

# Repository name
variable "repo_name" {
  description = "Repository name"
  type        = string
  default     = "lucas-terraform-test-qa"
}

variable "bucket_name" {
  description = "Bucket name"
  type        = string
  default     = "lucas-terraform-test-qa"
}

variable "project_tag" {
  description = "Project tag"
  type        = string
  default     = "MiddlewareAWS"
}

variable "image_tag" {
  description = "Image tag"
  type        = string
  default     = "latest"
}

variable "aws_account_id" {
  description = "AWS account id"
  type        = string
  default     = ""
}

variable "environment" {
  description = "Environment"
  type        = string
  default     = "QA"
}
