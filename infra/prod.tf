# Production: 2 EC2-Instanzen hinter einem Application Load Balancer.
# Alle Ressourcen in dieser Datei haengen am Schalter enable_prod:
#   terraform apply -var="enable_prod=true"   -> Prod aufbauen
#   terraform apply                            -> (default false) Prod wieder abbauen
# So laesst sich Production fuer den Nachweis kurz hochfahren und
# sofort danach kostenfrei entfernen.

variable "enable_prod" {
  description = "Production-Ressourcen erstellen? (ALB ist kostenpflichtig!)"
  type        = bool
  default     = false
}

# Zweites Subnetz in anderer AZ – Pflicht fuer einen ALB.
# Das bestehende Subnetz (eu-central-1a) bleibt unveraendert.
resource "aws_subnet" "public_b" {
  count                   = var.enable_prod ? 1 : 0
  vpc_id                  = aws_vpc.main.id
  cidr_block              = "10.0.2.0/24"
  availability_zone       = "eu-central-1b"
  map_public_ip_on_launch = true

  tags = { Name = "${var.project}-public-b" }
}

resource "aws_route_table_association" "public_b" {
  count          = var.enable_prod ? 1 : 0
  subnet_id      = aws_subnet.public_b[0].id
  route_table_id = aws_route_table.public.id
}

# ---------- Prod-Instanzen ----------

resource "aws_instance" "prod" {
  count                  = var.enable_prod ? 2 : 0
  ami                    = data.aws_ami.ubuntu.id
  instance_type          = var.instance_type
  subnet_id              = count.index == 0 ? aws_subnet.public.id : aws_subnet.public_b[0].id
  vpc_security_group_ids = [aws_security_group.web.id]
  key_name               = aws_key_pair.deploy.key_name

  # Gleiche Docker-Grundinstallation wie Staging (siehe main.tf)
  user_data = <<-EOF
    #!/bin/bash
    set -e
    apt-get update
    apt-get install -y ca-certificates curl
    install -m 0755 -d /etc/apt/keyrings
    curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
    echo "deb [arch=amd64 signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/ubuntu noble stable" > /etc/apt/sources.list.d/docker.list
    apt-get update
    apt-get install -y docker-ce docker-ce-cli containerd.io docker-compose-plugin
    usermod -aG docker ubuntu
  EOF

  tags = { Name = "${var.project}-prod-${count.index + 1}" }
}

# ---------- Load Balancer ----------

resource "aws_security_group" "alb" {
  count       = var.enable_prod ? 1 : 0
  name        = "${var.project}-alb"
  description = "HTTP von ueberall zum Load Balancer"
  vpc_id      = aws_vpc.main.id

  ingress {
    description = "HTTP"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "Alles nach draussen (zu den Instanzen)"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = { Name = "${var.project}-alb-sg" }
}

resource "aws_lb" "prod" {
  count              = var.enable_prod ? 1 : 0
  name               = "${var.project}-prod-alb"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [aws_security_group.alb[0].id]
  subnets            = [aws_subnet.public.id, aws_subnet.public_b[0].id]

  tags = { Name = "${var.project}-prod-alb" }
}

resource "aws_lb_target_group" "prod" {
  count    = var.enable_prod ? 1 : 0
  name     = "${var.project}-prod-tg"
  port     = 80
  protocol = "HTTP"
  vpc_id   = aws_vpc.main.id

  # Nutzt denselben Health-Endpunkt wie Pipeline und manuelle Checks
  health_check {
    path                = "/api/health"
    healthy_threshold   = 2
    unhealthy_threshold = 3
    interval            = 15
    timeout             = 5
  }
}

resource "aws_lb_target_group_attachment" "prod" {
  count            = var.enable_prod ? 2 : 0
  target_group_arn = aws_lb_target_group.prod[0].arn
  target_id        = aws_instance.prod[count.index].id
  port             = 80
}

resource "aws_lb_listener" "http" {
  count             = var.enable_prod ? 1 : 0
  load_balancer_arn = aws_lb.prod[0].arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.prod[0].arn
  }
}

# ---------- Outputs ----------

output "prod_public_ips" {
  description = "Oeffentliche IPs der Prod-Instanzen (leer, wenn Prod aus ist)"
  value       = var.enable_prod ? aws_instance.prod[*].public_ip : []
}

output "alb_dns_name" {
  description = "DNS-Name des Load Balancers (leer, wenn Prod aus ist)"
  value       = var.enable_prod ? aws_lb.prod[0].dns_name : ""
}
