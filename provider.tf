# ============================================================
# AWS Provider設定
# ============================================================
# TerraformがAWSを操作するための設定。
# AWS CLIで作成済みの profile「kasai-admin-CLI」を使い、
# 東京リージョン ap-northeast-1 にリソースを作成する。
provider "aws" {
  profile = "kasai-admin-CLI"
  region  = "ap-northeast-1"
}
