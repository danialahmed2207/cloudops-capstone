# Monitoring: Status- und CPU-Alarm fuer die Staging-Instanz via SNS-E-Mail.
# Alles Free Tier (Basis-Metriken, bis 10 Alarme, 1000 SNS-Mails/Monat).
# Nach dem Apply: einmalig den Bestaetigungslink in der SNS-Mail klicken,
# sonst kommen keine Benachrichtigungen an.

variable "alert_email" {
  description = "E-Mail-Empfaenger fuer CloudWatch-Alarme"
  type        = string
  default     = "danial.ahmed.syntax@gmail.com"
}

resource "aws_sns_topic" "alerts" {
  name = "${var.project}-alerts"
}

resource "aws_sns_topic_subscription" "email" {
  topic_arn = aws_sns_topic.alerts.arn
  protocol  = "email"
  endpoint  = var.alert_email
}

# Instanz nicht mehr erreichbar / Systemproblem (z. B. nach Reboot-Haenger)
resource "aws_cloudwatch_metric_alarm" "status_check" {
  alarm_name          = "${var.project}-staging-statuscheck"
  alarm_description   = "EC2 StatusCheckFailed (System oder Instanz) fuer 2 Minuten"
  namespace           = "AWS/EC2"
  metric_name         = "StatusCheckFailed"
  statistic           = "Maximum"
  period              = 60
  evaluation_periods  = 2
  threshold           = 1
  comparison_operator = "GreaterThanOrEqualToThreshold"

  dimensions = { InstanceId = aws_instance.staging.id }

  alarm_actions = [aws_sns_topic.alerts.arn]
  ok_actions    = [aws_sns_topic.alerts.arn]
}

# Dauerlast: bei t3.micro ein Hinweis auf fehlerhaften Deploy oder Prozessproblem
resource "aws_cloudwatch_metric_alarm" "cpu_high" {
  alarm_name          = "${var.project}-staging-cpu-high"
  alarm_description   = "CPU ueber 80 Prozent fuer 10 Minuten"
  namespace           = "AWS/EC2"
  metric_name         = "CPUUtilization"
  statistic           = "Average"
  period              = 300
  evaluation_periods  = 2
  threshold           = 80
  comparison_operator = "GreaterThanThreshold"

  dimensions = { InstanceId = aws_instance.staging.id }

  alarm_actions = [aws_sns_topic.alerts.arn]
  ok_actions    = [aws_sns_topic.alerts.arn]
}
