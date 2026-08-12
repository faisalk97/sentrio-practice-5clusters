# Application Load Balancer
resource "aws_lb" "main" {
  name               = "${var.app_name}-alb"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [var.alb_sg_id]
  subnets            = var.public_subnet_ids

  tags = {
    Name        = "${var.app_name}-alb"
    Environment = var.environment
  }
}

# Target Groups (1 target group per application cluster service)
resource "aws_lb_target_group" "app" {
  count       = 5
  name        = "${var.app_name}-tg-app-${count.index + 1}"
  port        = 8002
  protocol    = "HTTP"
  vpc_id      = var.vpc_id
  target_type = "ip"

  health_check {
    enabled             = true
    path                = "/api/v1/health"
    port                = "8002"
    protocol            = "HTTP"
    matcher             = "200"
    interval            = 15
    timeout             = 5
    healthy_threshold   = 2
    unhealthy_threshold = 3
  }

  tags = {
    Name = "${var.app_name}-tg-app-${count.index + 1}"
  }
}

# HTTP Listener on Port 80
resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.main.arn
  port              = "80"
  protocol          = "HTTP"

  # Default action returns a welcome/overview JSON
  default_action {
    type = "fixed-response"

    fixed_response {
      content_type = "application/json"
      message_body = "{\"message\": \"Sentrio Practice Multi-Cluster ALB Active. Access /app1, /app2, /app3, /app4, or /app5 for specific clusters.\", \"status\": \"online\"}"
      status_code  = "200"
    }
  }
}

# Listener Rules for Path Routing (/app1*, /app2*, /app3*, /app4*, /app5*)
resource "aws_lb_listener_rule" "app_rule" {
  count        = 5
  listener_arn = aws_lb_listener.http.arn
  priority     = 10 + count.index

  action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.app[count.index].arn
  }

  condition {
    path_pattern {
      values = ["/app${count.index + 1}*"]
    }
  }
}
