# ============================================================
# EC2用 Security Group作成
# ============================================================
# EC2インスタンスに適用するセキュリティグループ。
#
# 現在は、ALBからEC2の8080番ポートへの通信のみ許可する。
# SSH 22番はSession Manager接続に移行したため閉じている。
resource "aws_security_group" "web_sg" {
  name        = "my-app-web-sg"
  description = "web Security Group"
  vpc_id      = aws_vpc.my_app_iac_vpc.id

  # ALBからEC2の8080番ポートへの通信を許可。
  # my-app の frontend コンテナが EC2ホストの8080番で公開されているため。
  ingress {
    from_port       = 8080
    to_port         = 8080
    protocol        = "tcp"
    security_groups = [aws_security_group.alb_sg.id]
  }

  # SSH通信を許可
  # Session Managerで接続できるようになったため、SSH 22番は閉じる。
  # 必要になった場合だけコメントアウトを解除する。
  #
  # ingress {
  #   from_port   = 22
  #   to_port     = 22
  #   protocol    = "tcp"
  #   cidr_blocks = ["0.0.0.0/0"]
  # }

  # EC2から外部への通信をすべて許可。
  # apt update、Dockerインストール、GitHub clone、Docker image取得などで必要。
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "my-app-web-sg"
  }
}


# ============================================================
# ALB用 Security Group作成
# ============================================================
# Application Load Balancer に適用するセキュリティグループ。
# 外部からALBの80番HTTPアクセスを許可する。
resource "aws_security_group" "alb_sg" {
  name        = "my-app-alb-sg"
  description = "ALB Security Group"
  vpc_id      = aws_vpc.my_app_iac_vpc.id

  # 外部からALBへのHTTPアクセスを許可。
  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # ALBからターゲットのEC2へ通信するため、アウトバウンドを許可。
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "my-app-alb-sg"
  }
}