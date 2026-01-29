terraform {
# 테라폼 상태 파일(tfstate)을 로컬이 아닌 원격 저장소에 관리하도록 설정합니다.
  backend "s3" {
    # 상태 파일이 저장될 S3 버킷의 이름입니다.
    bucket         = "rlarltn-cjwave"

    key = "global/s3/terraform.tfstate"
    region = "ap-northeast-2"
    # apply 중일 때 다른 사람의 접근을 막아 상태 파일이 깨지는 것을 방지
    dynamodb_table = "terraform-locks"
    # 암호화
    encrypt = true
 }
}