# ============================================================
# VPC作成
# ============================================================
# AWS上に my-app 用の専用ネットワークを作成する。
# CIDR 10.10.0.0/16 は、このVPC全体で使えるIPアドレス範囲。
resource "aws_vpc" "my_app_iac_vpc" {
  cidr_block = "10.10.0.0/16"

  tags = {
    Name = "my-app-iac-vpc"
  }
}

# ============================================================
# Public Subnet 作成 ap-northeast-1a
# ============================================================
# VPC内にパブリックサブネットを作成する。
# ap-northeast-1a に配置する1つ目のサブネット。
#
# map_public_ip_on_launch = true により、
# このサブネットでEC2を起動すると自動でパブリックIPが付与される。
resource "aws_subnet" "public_subnet_1a" {
  vpc_id                  = aws_vpc.my_app_iac_vpc.id
  cidr_block              = "10.10.1.0/24"
  availability_zone       = "ap-northeast-1a"
  map_public_ip_on_launch = true

  tags = {
    Name = "my-app-public-subnet-1a"
  }
}

# ============================================================
# Public Subnet 作成 ap-northeast-1c
# ============================================================
# ALBをマルチAZ構成にするため、別AZにもサブネットを作成する。
# ap-northeast-1c に配置する2つ目のサブネット。
resource "aws_subnet" "public_subnet_1c" {
  vpc_id                  = aws_vpc.my_app_iac_vpc.id
  cidr_block              = "10.10.2.0/24"
  availability_zone       = "ap-northeast-1c"
  map_public_ip_on_launch = true

  tags = {
    Name = "my-app-public-subnet-1c"
  }
}

# ============================================================
# Internet Gateway作成
# ============================================================
# VPCをインターネットに接続するための出入口。
# これだけでは通信できず、Route Tableでルート設定も必要。
resource "aws_internet_gateway" "main_igw" {
  vpc_id = aws_vpc.my_app_iac_vpc.id

  tags = {
    Name = "my-app-igw"
  }
}

# ============================================================
# Public Route Table作成
# ============================================================
# パブリックサブネットからインターネットへ通信するためのルートテーブル。
#
# 0.0.0.0/0 は「すべてのIPv4アドレス宛て」という意味。
# VPC外への通信を Internet Gateway に向ける。
resource "aws_route_table" "public_rt" {
  vpc_id = aws_vpc.my_app_iac_vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.main_igw.id
  }

  tags = {
    Name = "my-app-public-rt"
  }
}

# ============================================================
# Route Table Association 1a
# ============================================================
# public_subnet_1a に public_rt を関連付ける。
# これにより、1a側のサブネットがインターネットへ出られるようになる。
resource "aws_route_table_association" "public_subnet_1a_assoc" {
  subnet_id      = aws_subnet.public_subnet_1a.id
  route_table_id = aws_route_table.public_rt.id
}

# ============================================================
# Route Table Association 1c
# ============================================================
# public_subnet_1c にも同じ public_rt を関連付ける。
# これにより、1c側のサブネットもインターネットへ出られるようになる。
resource "aws_route_table_association" "public_subnet_1c_assoc" {
  subnet_id      = aws_subnet.public_subnet_1c.id
  route_table_id = aws_route_table.public_rt.id
}
