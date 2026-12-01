terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.0, < 7.0"
    }
  }
}

variable "aws_region" {
  description = "AWS region used by the provider."
  type        = string
  default     = "ap-south-1"
}

variable "role_name" {
  description = "Name of the SageMaker execution role."
  type        = string
  default     = "ceis-lab2-sagemaker-execution"
}

variable "notebook_instance_name" {
  description = "Name of the SageMaker notebook instance."
  type        = string
  default     = "ceis-lab2-notebook"
}

variable "notebook_instance_type" {
  description = "Compute instance type for the SageMaker notebook."
  type        = string
  default     = "ml.t3.medium"
}

variable "notebook_volume_size_gb" {
  description = "EBS storage size for the SageMaker notebook, in GiB."
  type        = number
  default     = 5

  validation {
    condition     = var.notebook_volume_size_gb >= 5 && var.notebook_volume_size_gb <= 16384
    error_message = "Notebook storage must be between 5 and 16384 GiB."
  }
}

provider "aws" {
  region = var.aws_region
}

data "aws_partition" "current" {}

resource "aws_iam_role" "sagemaker_execution" {
  name = var.role_name

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = {
        Service = "sagemaker.amazonaws.com"
      }
      Action = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_role_policy_attachment" "sagemaker_full_access" {
  role       = aws_iam_role.sagemaker_execution.name
  policy_arn = "arn:${data.aws_partition.current.partition}:iam::aws:policy/AmazonSageMakerFullAccess"
}

resource "aws_sagemaker_notebook_instance" "lab2" {
  name                   = var.notebook_instance_name
  instance_type          = var.notebook_instance_type
  role_arn               = aws_iam_role.sagemaker_execution.arn
  volume_size            = var.notebook_volume_size_gb
  direct_internet_access = "Enabled"

  tags = {
    Name = var.notebook_instance_name
    Lab  = "Experiment-02"
  }

  depends_on = [aws_iam_role_policy_attachment.sagemaker_full_access]
}

output "sagemaker_execution_role_arn" {
  value = aws_iam_role.sagemaker_execution.arn
}

output "sagemaker_notebook_instance_name" {
  value = aws_sagemaker_notebook_instance.lab2.name
}

output "sagemaker_notebook_instance_url" {
  value = aws_sagemaker_notebook_instance.lab2.url
}
