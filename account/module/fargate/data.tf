data aws_vpc vpc {
  id = var.vpc_id
}

data aws_subnets subnets {
  filter {
    name = "tag:VpcId"
    values = [var.vpc_id]
  }
  filter {
    name = "tag:Status"
    values = ["public"]
  }

  filter {
    name = "tag:AvailabilyZone"
    values = ["us-east-1a", "us-east-1b", "us-east-1c"]
  }
}

data aws_subnets subnets_private {
  filter {
    name = "tag:VpcId"
    values = [var.vpc_id]
  }
  filter {
    name = "tag:Status"
    values = ["private"]
  }

  filter {
    name = "tag:AvailabilyZone"
    values = ["us-east-1a", "us-east-1b", "us-east-1c"]
  }
}


data "aws_ssm_parameter" "ecs_ami" {
  name = "/aws/service/ecs/optimized-ami/amazon-linux-2/recommended/image_id"
}
