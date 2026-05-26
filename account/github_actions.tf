# resource "aws_iam_openid_connect_provider" "github_actions" {
#   client_id_list  = ["sts.amazonaws.com"]
#   thumbprint_list = ["6938fd4d98bab03faadb97b34396831e3780aea1", "1c58a3a8518e8759bf075b76b750d4f2df264fcd"]
#   url             = "https://token.actions.githubusercontent.com"
#   provider        = aws.child
# }
#
# resource "aws_iam_openid_connect_provider" "tfc" {
#   url = "https://app.terraform.io"
#   client_id_list = [ "sts.amazonaws.com" ]
#   thumbprint_list = ["9e99a48a9960b14926bb7f3b02e22da0afd10df6"]
#   provider        = aws.child
# }
