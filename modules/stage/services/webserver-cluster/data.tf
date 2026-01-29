data "terraform_remote_state" "db" {
 backend = "s3"
 config = {
 bucket = "rlarltn-cjwave"
 key = "stage/data-stores/mysql/terraform.tfstate"
 region = "ap-northeast-2"
 }
}