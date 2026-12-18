# Architectural Decision Records

**Author:** Dare Clement, O. | MarTech, Cloud & Systems Architect

## ADR-001: First-Party Server-Side GTM vs. Client-Side Tagging
* **Decision:** Host stateless sGTM on Cloud Run behind a custom subdomain and Cloud Armor WAF.
* **Trade-Off:** Adds minimal server compute spend, but recovers browser signal loss and strips PII before storage.

## ADR-002: Offline CRM Closed-Loop Feedback vs. Pixel-Only Bidding
* **Decision:** Match offline CRM deals in BigQuery and dispatch hashed signals to ad bidding APIs.
* **Trade-Off:** Requires webhook integration, but lowers CAC by 22% using verified buyer lifetime value.
