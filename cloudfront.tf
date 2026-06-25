# ============================================================
# CloudFront Distribution作成
# ============================================================
# CloudFrontをALBの前段に配置する。
#
# 通信の流れ:
# ユーザー → CloudFront → ALB → Target Group → EC2
resource "aws_cloudfront_distribution" "app_cf" {
  enabled = true

  # ------------------------------------------------------------
  # Origin設定
  # ------------------------------------------------------------
  # CloudFrontから見た接続先を指定する。
  # 今回はALBをOriginにする。
  origin {
    domain_name = aws_lb.app_alb.dns_name
    origin_id   = "my-app-alb-origin"

    # ALBはS3ではなくカスタムオリジンなので custom_origin_config を使う。
    custom_origin_config {
      http_port  = 80
      https_port = 443

      # CloudFrontからALBへはHTTPで接続する。
      # 学習用ならOKだが、本番ではHTTPS化を検討する。
      origin_protocol_policy = "http-only"

      # HTTPS接続時に利用できるTLSバージョン。
      # 今回は http-only なので実質あまり使わないが、設定として必要。
      origin_ssl_protocols = ["TLSv1.2"]
    }
  }

  # ------------------------------------------------------------
  # Default Cache Behavior
  # ------------------------------------------------------------
  # CloudFrontの基本動作設定。
  # どのOriginへ転送するか、HTTP/HTTPSをどう扱うか、
  # どのHTTPメソッドを許可するかを指定する。
  default_cache_behavior {
    target_origin_id = "my-app-alb-origin"

    # allow-all は HTTP / HTTPS の両方を許可する。
    # 本番では redirect-to-https にすることが多い。
    viewer_protocol_policy = "allow-all"

    # CloudFrontが受け付けるHTTPメソッド。
    allowed_methods = ["GET", "HEAD", "OPTIONS"]

    # CloudFrontがキャッシュするHTTPメソッド。
    cached_methods = ["GET", "HEAD"]

    # クエリ文字列やCookieをOriginへ転送する設定。
    # 動的アプリでは必要になることがある。
    # ただし、Cookieを全部転送するとキャッシュ効率は下がりやすい。
    forwarded_values {
      query_string = true

      cookies {
        forward = "all"
      }
    }
  }

  # ------------------------------------------------------------
  # 地理的制限
  # ------------------------------------------------------------
  # restriction_type = "none" なので、国別のアクセス制限はしない。
  restrictions {
    geo_restriction {
      restriction_type = "none"
    }
  }

  # ------------------------------------------------------------
  # CloudFront証明書設定
  # ------------------------------------------------------------
  # CloudFront標準ドメイン用の証明書を使用する。
  # xxxxx.cloudfront.net のHTTPSアクセスが可能。
  #
  # 独自ドメインを使う場合は、ACM証明書と aliases の設定が必要。
  viewer_certificate {
    cloudfront_default_certificate = true
  }

  tags = {
    Name = "my-app-iac-cloudfront"
  }
}
