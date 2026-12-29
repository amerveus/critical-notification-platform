# 1. Run in us-east-2 (Ohio)

## Context
The platform must keep working during regional emergencies. Many are storms
on the Atlantic and Gulf coasts. It needs at least three availability zones.

## Decision
Use us-east-2. It has three zones and sits inland, away from the hurricane
coast.

## Consequences
- Good: a coastal storm is less likely to hit our customers and our region together.
- Bad: one region is still a single point of failure. This design cannot
  honestly promise 99.999 percent.
- Next step with more time: a warm standby in a second region.
