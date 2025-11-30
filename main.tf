resource "aws_instance" "runner" {
    ami = local.ami_id
    instance_type = "t3.small"
    vpc_security_group_ids = [aws_security_group.main.id]
    subnet_id = "subnet-06e319bd13deaa2f7"
    root_block_device {
    volume_size = 50
    volume_type = "gp3"

    }
    user_data = file("runner.sh")
    tags = merge(
    local.common_tags,
    {
        Name ="${var.project}-${var.environment}-runner"
    }
    )

}

resource "aws_security_group" "main"{
    name = "${var.project}-${var.environment}-runner"
    description = "sg for ga runner"

    egress {
        from_port = 0
        to_port = 0
        protocol = "-1"
        cidr_blocks = ["0.0.0.0/0"]
        ipv6_cidr_blocks = ["::/0"]
    }
    ingress {
        from_port = 0
        to_port = 0
        protocol = "-1"
        cidr_blocks = ["0.0.0.0/0"]
        ipv6_cidr_blocks = ["::/0"]
    }

    tags = merge(
    local.common_tags,
    {
        Name ="${var.project}-${var.environment}-runner"
    }
    )
}


resource "aws_route53_record" "runner" {
    zone_id = var.zone_id
    name = "runner.${var.zone_name}"
    type = "A"
    ttl = 1
    records = [aws_instance.runner.private_ip]
    allow_overwrite = true
}
