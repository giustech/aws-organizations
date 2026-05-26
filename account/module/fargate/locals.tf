locals {
  tags = {
    Project   = "ecs-gpu"
    Terraform = "true"
  }

  user_data = base64encode(<<-EOF
    #!/bin/bash

    mkdir -p /etc/ecs
    echo "ECS_CLUSTER=${var.cluster_name}" >> /etc/ecs/ecs.config
    echo "ECS_ENABLE_GPU_SUPPORT=true" >> /etc/ecs/ecs.config
    # systemctl restart ecs
    EOF
  )
}
