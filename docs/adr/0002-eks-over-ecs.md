# 2. Run on EKS instead of ECS

## Context
Most days the platform is quiet. During an emergency, several customers can
send large alerts within seconds, so it has to grow fast and shrink again.
The project also requires Kubernetes, Helm charts and network policies.

## Decision
Use Amazon EKS to run the services. KEDA adds pods when messages pile up in
the queue. Karpenter adds servers when those pods do not fit.

## Consequences
- Good: pods and servers both scale with real demand, so quiet days stay cheap.
- Bad: there is more to run than with ECS on Fargate. We own cluster upgrades,
  add-ons and server settings.
- I would choose ECS on Fargate for a small team with no Kubernetes requirement.
