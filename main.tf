# Molecule: SQS Queue with Dead Letter Queue
module "dlq" {
  source                    = "git::https://github.com/PlatformStackPulse/tf-atom-sqs-queue-aws.git?ref=v1.1.0"
  context                   = module.this.context
  attributes                = ["dlq"]
  message_retention_seconds = var.dlq_message_retention_seconds
}

module "queue" {
  source                     = "git::https://github.com/PlatformStackPulse/tf-atom-sqs-queue-aws.git?ref=v1.1.0"
  context                    = module.this.context
  visibility_timeout_seconds = var.visibility_timeout_seconds
  message_retention_seconds  = var.message_retention_seconds
  delay_seconds              = var.delay_seconds
  max_message_size           = var.max_message_size
  redrive_policy = jsonencode({
    deadLetterTargetArn = module.dlq.arn
    maxReceiveCount     = var.max_receive_count
  })
  depends_on = [module.dlq]
}

module "redrive_allow" {
  source            = "git::https://github.com/PlatformStackPulse/tf-atom-sqs-queue-redrive-allow-policy-aws.git?ref=v1.1.0"
  context           = module.this.context
  queue_url         = module.dlq.url
  source_queue_arns = [module.queue.arn]
  depends_on        = [module.dlq, module.queue]
}
