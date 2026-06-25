# ============================================================
# Output
# ============================================================
# terraform apply 後に CloudFront のドメイン名を表示する。
# 表示された xxxxx.cloudfront.net にアクセスして動作確認する。
output "cloudfront_domain_name" {
  value = aws_cloudfront_distribution.app_cf.domain_name
}
