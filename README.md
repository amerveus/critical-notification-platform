# critical-notification-platform
Multi-tenant emergency alert platform on AWS and Kubernetes

# Critical Notification Platform

A multi-tenant platform that takes one emergency alert and delivers it to
thousands of people by SMS, email and voice. It is quiet most of the time
and built for the moment when several counties send at once.

> Status: in progress. Delivery providers are simulated on purpose.

![Architecture](docs/images/architecture.png)

## How an alert travels

1. An operator sends an alert over HTTPS.
2. The load balancer passes it to `intake-api`.
3. `intake-api` checks it, stores it in a queue, and only then answers "accepted".
4. `fanout-worker` picks it up and finds the recipients.
5. It creates one job per person in the SMS, email or voice queue.
6. `dispatch-workers` pick up the jobs.
7. They call the provider, retrying and backing off when needed.
8. Every outcome is recorded in PostgreSQL.

## Repository map

| Folder | What is inside |
|---|---|
| `services/` | The application services and provider simulators |
| `db/` | Versioned schema migrations, forward and back |
| `infra/` | Terraform modules and the staging and prod environments |
| `charts/` | Helm charts |
| `load/` | Load tests and raw results |
| `drills/` | Failure exercises |
| `docs/` | Decisions, runbook, recovery plan, objectives, evidence |

The version running in each environment lives in
[critical-notification-platform-gitops](https://github.com/amerveus/critical-notification-platform-gitops).
