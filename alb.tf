# ============================================================
# Target Group作成
# ============================================================
# ALBが通信を振り分ける先のグループ。
# このTarget GroupにEC2を登録する。
#
# 今回の my-app は Docker Compose で frontend を
# EC2ホストの 8080 番ポートに公開している。
#
# 通信の流れ:
# CloudFront / Browser
# ↓
# ALB:80
# ↓
# Target Group
# ↓
# EC2:8080
resource "aws_lb_target_group" "web_tg" {
  name     = "my-app-web-tg-8080"
  port     = 8080
  protocol = "HTTP"
  vpc_id   = aws_vpc.my_app_iac_vpc.id

  # ヘルスチェック設定。
  # traffic-port は Target Group で指定した port 8080 を使うという意味。
  health_check {
    path = "/"
    port = "traffic-port"
  }

  lifecycle {
    create_before_destroy = true
  }

  tags = {
    Name = "my-app-web-tg-8080"
  }
}

# ============================================================
# Target GroupへEC2 1台目を登録
# ============================================================
# web_server_1 を Target Group に登録する。
# ALBからこのEC2の8080番ポートへ通信が流れる。
resource "aws_lb_target_group_attachment" "web1" {
  target_group_arn = aws_lb_target_group.web_tg.arn
  target_id        = aws_instance.web_server_1.id
  port             = 8080
}

# ============================================================
# Target GroupへEC2 2台目を登録
# ============================================================
# web_server_2 も Target Group に登録する。
# これでALBが2台のEC2へ振り分けられる。
resource "aws_lb_target_group_attachment" "web2" {
  target_group_arn = aws_lb_target_group.web_tg.arn
  target_id        = aws_instance.web_server_2.id
  port             = 8080
}

# ============================================================
# Application Load Balancer作成
# ============================================================
# インターネット向けのALBを作成する。
#
# internal = false:
# 外部公開用のALBにする。
#
# load_balancer_type = "application":
# HTTP/HTTPS向けのApplication Load Balancerを作成する。
#
# subnets:
# 1aと1cの2つのパブリックサブネットに配置する。
resource "aws_lb" "app_alb" {
  name               = "my-app-iac-alb"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [aws_security_group.alb_sg.id]

  subnets = [
    aws_subnet.public_subnet_1a.id,
    aws_subnet.public_subnet_1c.id
  ]

  tags = {
    Name = "my-app-iac-alb"
  }
}

# ============================================================
# ALB Listener作成
# ============================================================
# ALBの80番ポートでHTTP通信を待ち受ける設定。
# 通信が来たらTarget Groupへ転送する。
#
# 注意:
# ALB自体は80番で受ける。
# ALBからEC2へはTarget Group経由で8080番へ転送する。
resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.app_alb.arn
  port              = 80
  protocol          = "HTTP"

  # デフォルトアクション。
  # 受け取ったHTTPリクエストを web_tg に転送する。
  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.web_tg.arn
  }
}