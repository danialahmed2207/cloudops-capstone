# Bootstrap: legt den S3-Bucket fuer den Terraform Remote State an.
# Einmalig ausfuehren VOR dem ersten "terraform init" im Ordner infra/.
#
# Dieser Ordner nutzt bewusst lokalen State (kein backend-Block):
# Der Bucket kann sich nicht selbst hosten. Die lokale terraform.tfstate
# hier NICHT committen (ist per .gitignore ausgeschlossen) und nicht loeschen –
# sonst "vergisst" Terraform den Bucket und ein erneutes apply scheitert,
# weil der Name schon vergeben ist.

terraform {
  required_version = ">= 1.10"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Project   = var.project
      ManagedBy = "terraform"
      Purpose   = "terraform-remote-state"
    }
  }
}

variable "aws_region" {
  description = "AWS-Region fuer den State-Bucket"
  type        = string
  default     = "eu-central-1"
}

variable "project" {
  description = "Projektname (Tags)"
  type        = string
  default     = "cloudops-capstone"
}

# Muss exakt dem bucket-Namen in infra/backend.tf entsprechen.
# S3-Bucketnamen sind global eindeutig – bei Kollision hier aendern
# UND in infra/backend.tf nachziehen.
variable "state_bucket_name" {
  description = "Global eindeutiger Name des State-Buckets (siehe infra/backend.tf)"
  type        = string
  default     = "cloudops-capstone-tfstate-danial-2026"
}

resource "aws_s3_bucket" "tfstate" {
  bucket = var.state_bucket_name
}

# Versionierung: alte State-Staende bleiben wiederherstellbar
resource "aws_s3_bucket_versioning" "tfstate" {
  bucket = aws_s3_bucket.tfstate.id

  versioning_configuration {
    status = "Enabled"
  }
}

# State verschluesselt ablegen (enthaelt sensible Infra-Daten)
resource "aws_s3_bucket_server_side_encryption_configuration" "tfstate" {
  bucket = aws_s3_bucket.tfstate.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

# State-Bucket darf niemals oeffentlich werden
resource "aws_s3_bucket_public_access_block" "tfstate" {
  bucket = aws_s3_bucket.tfstate.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

output "state_bucket_name" {
  description = "Name des angelegten State-Buckets"
  value       = aws_s3_bucket.tfstate.bucket
}
