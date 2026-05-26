resource "aws_launch_template" "gpu_lt" {
  count         = var.create_ec2_references ? 1 : 0
  name_prefix   = "${var.cluster_name}-gpu-v1"
  image_id      = "ami-05e9292d97072fe11"
  instance_type = var.instance_type
  key_name      = var.key_name

  block_device_mappings {
    device_name = "/dev/xvda"
    ebs {
      volume_size           = 120
      volume_type           = "gp3"
      delete_on_termination = true
    }
  }

  iam_instance_profile {
    arn = aws_iam_instance_profile.ecs_instance_profile.arn
  }

  user_data = local.user_data

  tag_specifications {
    resource_type = "instance"
    tags          = local.tags
  }

  tags = local.tags
}
