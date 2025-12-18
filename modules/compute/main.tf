data "aws_ssm_parameter" "amazon_linux_2" {
  name = "/aws/service/ami-amazon-linux-latest/amzn2-ami-hvm-x86_64-gp2"
}

resource "aws_launch_template" "app" {
    name_prefix = "app-lt-"
    image_id = data.aws_ssm_parameter.amazon_linux_2.value
    instance_type = var.instance_type

    iam_instance_profile {
      name = var.iam_instance_profile_name
    }

    network_interfaces {
      associate_public_ip_address = false
      security_groups             = [var.app_sg_id]
    }

   user_data = base64encode(<<-EOF
#!/bin/bash
set -eux

# install apache
yum install -y httpd

# create test page
mkdir -p /var/www/html
echo "OK from $(hostname)" > /var/www/html/index.html

# start apache
systemctl daemon-reexec
systemctl enable httpd
systemctl restart httpd

# prove it's listening
ss -lntp | grep :80 || exit 1
EOF
)



    tag_specifications {
      resource_type = "instance"
      tags = merge(
        var.tags,
        {
          "Name" = "app-instance"
        },
      )
    }

    lifecycle {
      create_before_destroy = true
    }
}
resource "aws_autoscaling_group" "app" {
    name = "app-asg"
    max_size = var.max_size
    min_size = var.min_size
    desired_capacity = var.desired_capacity
    vpc_zone_identifier = var.private_subnet_ids
    target_group_arns = [var.target_group_arn]
    health_check_type = "ELB"
    health_check_grace_period = 300
    
    launch_template {
      id      = aws_launch_template.app.id
      version = "$Latest"
    }

    tag {
        key                 = "Name"
        value               = "app-asg-instance"
        propagate_at_launch = true
    }

    dynamic "tag" {
      for_each = var.tags
      content {
        key                 = tag.key
        value               = tag.value
        propagate_at_launch = true
      }
    }

    instance_refresh {
      strategy = "Rolling"
      preferences {
        min_healthy_percentage = 50
        instance_warmup        = 300
      }
    }

    lifecycle {
      create_before_destroy = true
      ignore_changes        = [desired_capacity]
    }
}   
