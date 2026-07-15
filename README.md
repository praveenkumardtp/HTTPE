# HTTPE - High-Throughput Transaction Processing Engine

## Confidentiality Notice
This repository contains assessment material prepared solely for the HTTPE project brief administered by Zetheta Algorithms Private Limited. The contents are strictly confidential and should not be circulated, reproduced, or distributed beyond the intended assessment or review context.

## Project Overview
This repository contains the design submission for the High-Throughput Transaction Processing Engine (HTTPE), a 15-day fintech system design project focused on redesigning a payment and P2P transaction platform for scale, resilience, and compliance.

The objective is to redesign PayScale Financial Technologies' current system so it can grow from 1,200 TPS to 12,000+ TPS while meeting strict targets for latency, availability, durability, and regulatory compliance.

## Target Outcomes
- Sustain 12,000 TPS with burst support up to 18,000 TPS for 15 minutes.
- Achieve end-to-end latency of 30ms p50 and 100ms p99.
- Maintain 99.99% availability with 30-second single-component RTO.
- Guarantee zero data loss for committed transactions.
- Keep all payment data resident within India.
- Support P2P payments, merchant settlements, auditability, fraud hooks, and real-time notifications.

## Key Constraints
- Infrastructure budget ceiling of $45,000 per month.
- Existing team expertise centered on Java/Kotlin and PostgreSQL.
- RBI-aligned data localization and retention requirements.
- Strong correctness requirements for idempotency, OCC, reversals, and immutable transaction history.

## Repository Structure
- `docs/` - narrative deliverables and design analysis.
- `adrs/` - architecture decision records.
- `diagrams/` - architecture and sequence diagrams.
- `schemas/` - DDL files and ERD artifacts.
- `api/` - OpenAPI specifications.
- `pseudocode/` - reference logic for concurrency control and fault-tolerance mechanisms.
- `load-tests/` - performance assumptions and test planning.
- `fmea/` - failure mode analysis materials.
- `presentation/` - architecture review board preparation materials.

## Planned Deliverables
This repository is intended to hold the full design package, including scenario analysis, technology evaluation, HLD, data flows, schema design, sharding strategy, Kafka topology, concurrency design, fault-tolerance strategy, API specification, load-testing plan, cost and capacity planning, FMEA, self-assessment, reflection, and final presentation support.
