
# ============================================================
# STATUSPULSE - IAM CONFIGURATION
# ============================================================
# Managed resources:
# 1. ECS Task Execution Role
# 2. ECS Task Role
# 3. GitHub Actions Deployment Role
#
# Existing infrastructure:
# - GitHub OIDC Provider
# - VPC, RDS and Secrets Manager: Safae
# - ECR, ECS and ALB: Rihab
# ============================================================


# ------------------------------------------------------------
# 1. DATA SOURCES
# ------------------------------------------------------------

data "aws_caller_identity" "current" {}

data "aws_partition" "current" {}

# Reuse existing GitHub OIDC provider.

data "aws_iam_openid_connect_provider" "github" {
  arn = "arn:aws:iam::969567512982:oidc-provider/token.actions.githubusercontent.com"
}


# ------------------------------------------------------------
# 2. ECS TASK EXECUTION ROLE
# ------------------------------------------------------------

data "aws_iam_policy_document" "ecs_execution_assume" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["ecs-tasks.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "ecs_execution_role" {
  name               = "${var.project_name}-ecs-execution-role"
  assume_role_policy = data.aws_iam_policy_document.ecs_execution_assume.json

  description = "Allows ECS to pull images, retrieve secrets and send logs."

  tags = {
    Name = "${var.project_name}-ecs-execution-role"
  }
}


# ------------------------------------------------------------
# 3. ECS EXECUTION ROLE - ECR AND CLOUDWATCH
# ------------------------------------------------------------

resource "aws_iam_role_policy_attachment" "ecs_execution_basic" {
  role       = aws_iam_role.ecs_execution_role.name
  policy_arn = "arn:${data.aws_partition.current.partition}:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"
}


# ------------------------------------------------------------
# 4. ECS EXECUTION ROLE - RDS SECRET ACCESS
# ------------------------------------------------------------

data "aws_iam_policy_document" "ecs_secret_access" {
  dynamic "statement" {
    for_each = var.rds_secret_arn != "" ? [var.rds_secret_arn] : []

    content {
      sid    = "ReadRDSSecret"
      effect = "Allow"

      actions = [
        "secretsmanager:GetSecretValue"
      ]

      resources = [statement.value]
    }
  }
}

resource "aws_iam_role_policy" "ecs_secret_access" {
  name   = "${var.project_name}-ecs-secret-access"
  role   = aws_iam_role.ecs_execution_role.id
  policy = data.aws_iam_policy_document.ecs_secret_access.json
}


# ------------------------------------------------------------
# 5. ECS TASK ROLE
# ------------------------------------------------------------

data "aws_iam_policy_document" "ecs_task_assume" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["ecs-tasks.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "ecs_task_role" {
  name               = "${var.project_name}-ecs-task-role"
  assume_role_policy = data.aws_iam_policy_document.ecs_task_assume.json

  description = "IAM role assumed by the StatusPulse application."

  tags = {
    Name = "${var.project_name}-ecs-task-role"
  }
}


# ------------------------------------------------------------
# 6. GITHUB ACTIONS TRUST POLICY
# ------------------------------------------------------------

data "aws_iam_policy_document" "github_assume_role" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type = "Federated"

      identifiers = [
        data.aws_iam_openid_connect_provider.github.arn
      ]
    }

    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:aud"

      values = ["sts.amazonaws.com"]
    }

    # Authorize the build job on main and the deploy job
    # using the GitHub Environment aws-prod.

    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:sub"

      values = [
        "repo:${var.github_repository}:ref:refs/heads/${var.github_branch}",
        "repo:${var.github_repository}:environment:aws-prod"
      ]
    }
  }
}


# ------------------------------------------------------------
# 7. GITHUB ACTIONS DEPLOYMENT ROLE
# ------------------------------------------------------------

resource "aws_iam_role" "github_actions_role" {
  name               = "${var.project_name}-github-actions-role"
  assume_role_policy = data.aws_iam_policy_document.github_assume_role.json

  description = "Allows GitHub Actions to deploy StatusPulse."

  tags = {
    Name = "${var.project_name}-github-actions-role"
  }
}


# ------------------------------------------------------------
# 8. GITHUB ACTIONS DEPLOYMENT POLICY
# ------------------------------------------------------------

data "aws_iam_policy_document" "github_deployment" {

  # ECR authentication

  statement {
    sid    = "ECRAuthentication"
    effect = "Allow"

    actions = [
      "ecr:GetAuthorizationToken"
    ]

    resources = ["*"]
  }

  # Push and pull images from StatusPulse repositories.

  statement {
    sid    = "ECRPushPull"
    effect = "Allow"

    actions = [
      "ecr:BatchCheckLayerAvailability",
      "ecr:CompleteLayerUpload",
      "ecr:InitiateLayerUpload",
      "ecr:PutImage",
      "ecr:UploadLayerPart",
      "ecr:BatchGetImage",
      "ecr:GetDownloadUrlForLayer"
    ]

    resources = [
      "arn:${data.aws_partition.current.partition}:ecr:${var.aws_region}:${data.aws_caller_identity.current.account_id}:repository/statuspulse-*"
    ]
  }

  # Register and inspect ECS task definitions.

  statement {
    sid    = "ECSTaskDefinitionManagement"
    effect = "Allow"

    actions = [
      "ecs:DescribeTaskDefinition",
      "ecs:RegisterTaskDefinition"
    ]

    resources = ["*"]
  }

  # Manage only services in the StatusPulse cluster.

  statement {
    sid    = "ECSServiceManagement"
    effect = "Allow"

    actions = [
      "ecs:DescribeServices",
      "ecs:UpdateService"
    ]

    resources = [
      "arn:${data.aws_partition.current.partition}:ecs:${var.aws_region}:${data.aws_caller_identity.current.account_id}:service/statuspulse-cluster/*"
    ]
  }

  # Allow GitHub Actions to pass only the two ECS roles.

  statement {
    sid    = "PassECSTaskRoles"
    effect = "Allow"

    actions = [
      "iam:PassRole"
    ]

    resources = [
      aws_iam_role.ecs_execution_role.arn,
      aws_iam_role.ecs_task_role.arn
    ]

    condition {
      test     = "StringEquals"
      variable = "iam:PassedToService"

      values = ["ecs-tasks.amazonaws.com"]
    }
  }
}


resource "aws_iam_role_policy" "github_deployment" {
  name   = "${var.project_name}-github-deployment-policy"
  role   = aws_iam_role.github_actions_role.id
  policy = data.aws_iam_policy_document.github_deployment.json
}
