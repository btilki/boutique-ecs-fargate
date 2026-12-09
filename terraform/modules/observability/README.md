# Module: observability

Purpose: five CloudWatch metric alarms (ALB 5xx / unhealthy hosts on the primary frontend TG / latency, frontend CPU / memory) plus a simple dashboard. Cluster Container Insights stay enabled on `ecs_cluster`.

Alarm and OK actions default to empty lists (no SNS) to match the live reference. Pass `alarm_actions` / `ok_actions` when wiring a topic later.
