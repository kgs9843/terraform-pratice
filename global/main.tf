provider "aws" {
  region = "ap-northeast-2"
}

# 1. 테라폼 상태 파일(tfstate)을 저장할 S3 버킷 설정
resource "aws_s3_bucket" "terraform_state" {
  # 버킷 이름은 전 세계 AWS 리전에서 고유해야 합니다.
  bucket = "rlarltn-cjwave"

  # 삭제 방지 설정: 실수로 'terraform destroy'를 실행해도 
  # 상태 파일이 들어있는 이 버킷만은 삭제되지 않도록 보호합니다.
  lifecycle {
    prevent_destroy = true
  }
}

# 2. 버킷 버저닝 활성화
# 상태 파일이 수정될 때마다 이전 버전을 보관하여, 
# 파일이 깨지거나 실수로 수정되었을 때 과거 시점으로 복구할 수 있게 합니다.
resource "aws_s3_bucket_versioning" "enabled" {
  bucket = aws_s3_bucket.terraform_state.id
  versioning_configuration {
    status = "Enabled"
  }
}

# 3. 서버 측 암호화(SSE) 설정
# S3에 저장되는 상태 파일 내부의 민감한 정보를 보호하기 위해 
# AWS에서 관리하는 AES256 알고리즘으로 자동 암호화합니다.
resource "aws_s3_bucket_server_side_encryption_configuration" "default" {
  bucket = aws_s3_bucket.terraform_state.id
  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

# 4. 퍼블릭 액세스 차단 (보안 강화)
# 상태 파일에는 인프라의 모든 정보가 담겨 있으므로 
# 인터넷을 통한 모든 형태의 외부 접근(ACL, Policy 등)을 강력하게 차단합니다.
resource "aws_s3_bucket_public_access_block" "public_access" {
  bucket = aws_s3_bucket.terraform_state.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# 5. 테라폼 잠금(Locking)을 위한 DynamoDB 테이블 설정
# 여러 사용자가 동시에 테라폼을 실행할 때 상태 파일이 꼬이지 않도록 
# 한 번에 한 명만 수정할 수 있게 잠금 장치 역할을 합니다.
resource "aws_dynamodb_table" "terraform_locks" {
  name         = "terraform-locks"
  # 사용한 만큼만 요금을 내는 방식으로, 테라폼 잠금용처럼 트래픽이 적은 작업에 경제적입니다.
  billing_mode = "PAY_PER_REQUEST"
  # 테라폼 백엔드가 잠금 정보를 찾을 때 사용하는 고정된 키 이름입니다.
  hash_key     = "LockID"

  attribute {
    name = "LockID"
    type = "S" # String(문자열) 타입임을 명시합니다.
  }
}