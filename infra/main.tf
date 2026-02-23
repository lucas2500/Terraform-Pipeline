provider "aws" {
  region = var.aws_region
}

# S3
resource "aws_s3_bucket" "pipeline_artifacts" {
  bucket        = var.bucket_name
  force_destroy = true
}

#Codepipeline role
resource "aws_iam_role" "pipeline_role" {
  name = "AWSCodePipelineServiceRole-${var.aws_region}-${var.project_name}-${var.environment}"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action    = "sts:AssumeRole"
      Effect    = "Allow"
      Principal = { Service = "codepipeline.amazonaws.com" }
    }]
  })
}

# CodePipeline policy
resource "aws_iam_role_policy" "pipeline_policy" {
  role = aws_iam_role.pipeline_role.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "s3:*",
          "codebuild:StartBuild",
          "codebuild:BatchGetBuilds",
          "codestar-connections:UseConnection"
        ]
        Resource = ["*"]
      }
    ]
  })
}

# CodeBuild role
resource "aws_iam_role" "codebuild_role" {
  name = "codebuild-${var.project_name}${var.environment}-service-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action    = "sts:AssumeRole"
      Effect    = "Allow"
      Principal = { Service = "codebuild.amazonaws.com" }
    }]
  })
}

# CodeBuild policy
resource "aws_iam_role_policy" "codebuild_policy" {
  role = aws_iam_role.codebuild_role.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "logs:*",
          "s3:*",
          "ecr:*"
        ]
        Resource = ["*"]
      }
    ]
  })
}

# ECR
resource "aws_ecr_repository" "ecr_repository" {
  name                 = var.repo_name
  image_tag_mutability = "MUTABLE"

  image_scanning_configuration {
    scan_on_push = false
  }

  encryption_configuration {
    encryption_type = "AES256"
  }

  tags = {
    Projeto = var.project_tag
  }
}

# CodeBuild
resource "aws_codebuild_project" "docker_builder" {
  name          = var.codebuild_project_name
  service_role  = aws_iam_role.codebuild_role.arn
  build_timeout = 600

  artifacts {
    type = "CODEPIPELINE"
  }

  environment {
    compute_type    = "BUILD_GENERAL1_SMALL"
    image           = "aws/codebuild/amazonlinux2-x86_64-standard:5.0"
    type            = "LINUX_CONTAINER"
    privileged_mode = true

    environment_variable {
      name  = "REPO_URL"
      value = aws_ecr_repository.ecr_repository.repository_url
    }

    environment_variable {
      name  = "REPO_NAME"
      value = var.repo_name
    }

    environment_variable {
      name  = "IMAGE_TAG"
      value = var.image_tag
    }

    environment_variable {
      name  = "AWS_DEFAULT_REGION"
      value = var.aws_region
    }

    environment_variable {
      name  = "AWS_ACCOUNT_ID"
      value = var.aws_account_id
    }
  }

  source {
    type      = "CODEPIPELINE"
    buildspec = "infra/buildspec.yml"
  }

  tags = {
    Projeto = var.project_tag
  }
}

# Final Pipeline
resource "aws_codepipeline" "main_pipeline" {
  name     = var.codepipeline_name
  role_arn = aws_iam_role.pipeline_role.arn

  artifact_store {
    location = aws_s3_bucket.pipeline_artifacts.bucket
    type     = "S3"
  }

  # Download source
  stage {
    name = "Source"
    action {
      name             = "Source"
      category         = "Source"
      owner            = "AWS"
      provider         = "CodeStarSourceConnection"
      version          = "1"
      output_artifacts = ["source_output"]

      configuration = {
        ConnectionArn    = "to do"
        FullRepositoryId = "to do"
        BranchName       = "to do"
      }
    }
  }

  # Build code
  stage {
    name = "Build"
    action {
      name             = "Build"
      category         = "Build"
      owner            = "AWS"
      provider         = "CodeBuild"
      version          = "1"
      input_artifacts  = ["source_output"]
      output_artifacts = ["ECR-Image"]

      configuration = {
        ProjectName = aws_codebuild_project.docker_builder.name
      }
    }
  }

  tags = {
    Projeto = var.project_tag
  }
}

# output "repository_url" {
#   value       = aws_ecr_repository.lucas_integracoes_test_repo.repository_url
#   description = "Repo URL"
# }
