# LT-006 Failover Under Load
- Duration: 30 minutes
- Target TPS: 12,000
- Fault: kill DB primary at T+10m
- Pass: failover < 30s, no committed txn loss, p99 recovers within 5 minutes
