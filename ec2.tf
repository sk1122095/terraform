# ============================================================
# Ubuntu AMI ID取得
# ============================================================
# Ubuntu 24.04 の最新AMI IDを SSM Parameter Store から取得する。
#
# resource ではなく data を使っている理由:
# AMIを新規作成するのではなく、AWS側にある既存情報を参照するため。
data "aws_ssm_parameter" "ubuntu_ami" {
  name = "/aws/service/canonical/ubuntu/server/24.04/stable/current/amd64/hvm/ebs-gp3/ami-id"
}

# ============================================================
# EC2 Web Server 1 作成
# ============================================================
# 1台目のWebサーバー。
# public_subnet_1a に配置する。
#
# 起動時に user_data で nginx をインストールし、
# ホスト名を表示する簡単なWebページを作成する。
resource "aws_instance" "web_server_1" {
  ami           = data.aws_ssm_parameter.ubuntu_ami.value
  instance_type = "t2.micro"

  subnet_id              = aws_subnet.public_subnet_1a.id
  vpc_security_group_ids = [aws_security_group.web_sg.id]
  key_name               = "my-app-keypair"
  iam_instance_profile   = aws_iam_instance_profile.ec2_ssm_profile.name

  tags = {
    Name = "my-app-iac-ec2"
  }

  # user_dataを変更した場合、EC2を作り直して反映する。
  # 学習中は分かりやすいが、EC2が再作成される点に注意。
  user_data_replace_on_change = true

  # EC2初回起動時に実行されるスクリプト。
  # my-appをインストールし、index.htmlにホスト名を書き込む。
  # ALBでアクセスしたときに、どちらのEC2へ振り分けられたか確認できる。

  user_data = <<-EOF
#!/bin/bash
set -eux

# 基本パッケージ
apt-get update -y
apt-get install -y ca-certificates curl gnupg git snapd

# Session Manager 用 SSM Agent
snap install amazon-ssm-agent --classic || true
systemctl enable snap.amazon-ssm-agent.amazon-ssm-agent.service || true
systemctl start snap.amazon-ssm-agent.amazon-ssm-agent.service || true

# Docker公式リポジトリ設定
install -m 0755 -d /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
chmod a+r /etc/apt/keyrings/docker.asc

echo \
  "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/ubuntu \
  $(. /etc/os-release && echo "$VERSION_CODENAME") stable" \
  > /etc/apt/sources.list.d/docker.list

apt-get update -y

# Docker / Docker Compose インストール
apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin

systemctl enable docker
systemctl start docker

# アプリ配置
cd /opt
rm -rf my-app
git clone https://github.com/sk1122095/my-app.git
cd my-app

# Docker Compose起動
docker compose up -d
EOF

}

# ============================================================
# EC2 Web Server 2 作成
# ============================================================
# 2台目のWebサーバー。
# public_subnet_1c に配置する。
#
# 1台目とは別AZに配置することで、ALBの振り分け確認ができる。
resource "aws_instance" "web_server_2" {
  ami           = data.aws_ssm_parameter.ubuntu_ami.value
  instance_type = "t2.micro"

  subnet_id              = aws_subnet.public_subnet_1c.id
  vpc_security_group_ids = [aws_security_group.web_sg.id]
  key_name               = "my-app-keypair"
  iam_instance_profile   = aws_iam_instance_profile.ec2_ssm_profile.name

  tags = {
    Name = "my-app-iac-ec2-2"
  }

  # user_data変更時にEC2を作り直して反映する。
  user_data_replace_on_change = true

  # 1台目と同じく my-appを自動セットアップする。

  user_data = <<-EOF
#!/bin/bash
set -eux

# 基本パッケージ
apt-get update -y
apt-get install -y ca-certificates curl gnupg git snapd

# Session Manager 用 SSM Agent
snap install amazon-ssm-agent --classic || true
systemctl enable snap.amazon-ssm-agent.amazon-ssm-agent.service || true
systemctl start snap.amazon-ssm-agent.amazon-ssm-agent.service || true

# Docker公式リポジトリ設定
install -m 0755 -d /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
chmod a+r /etc/apt/keyrings/docker.asc

echo \
  "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/ubuntu \
  $(. /etc/os-release && echo "$VERSION_CODENAME") stable" \
  > /etc/apt/sources.list.d/docker.list

apt-get update -y

# Docker / Docker Compose インストール
apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin

systemctl enable docker
systemctl start docker

# アプリ配置
cd /opt
rm -rf my-app
git clone https://github.com/sk1122095/my-app.git
cd my-app

# Docker Compose起動
docker compose up -d
EOF
}
