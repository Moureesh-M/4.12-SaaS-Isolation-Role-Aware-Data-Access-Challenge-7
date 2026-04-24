# Pre-Refactor Audit

1. `schema.sql:8-32` has no tenant or organization model at all. `users`, `projects`, and `billing_details` are global tables with no `tenant_id`, no `organization_id`, and no tenant-scoped foreign keys. If this stays as-is, every customer record lives in the same shared dataset and tenant isolation cannot be enforced structurally.

2. `schema.sql:8-14` defines `users.email` as nullable and does not make it unique. That allows duplicate identities and rows with no email at all, which breaks account lookup, login ownership, and any downstream access-control logic that depends on a stable user identifier.

3. `schema.sql:13-14` stores `role` as a free-form `VARCHAR(20)` with a default of `employee`. There is no enum or check constraint limiting valid roles, so invalid roles can be inserted and privilege logic can drift from the schema instead of being enforced by it.

4. `schema.sql:8-14` stores `salary` directly on the core `users` table alongside identity and authentication fields. That keeps payroll data in the broadest possible table, so any general user query or export can expose compensation data without a narrower boundary.

5. `schema.sql:17-23` defines `projects` without any tenant, owner, or membership reference. The table cannot express which customer owns a project or which users are allowed to see it, so project data is effectively global.

6. `schema.sql:25-32` defines `billing_details.user_id` as nullable and does not declare any `ON DELETE CASCADE` behavior or uniqueness rule. That allows orphan billing rows and multiple billing records per user, which weakens referential integrity and makes cleanup behavior unpredictable.

7. `schema.sql:25-32` stores card metadata and billing address directly in the same table as the user reference. Even though `card_last4` is partial data, the table still concentrates sensitive billing information with no structural separation, making accidental disclosure through bulk reads much easier.

8. `schema.sql:35-50` seeds multiple customer domains (`pouch.io` and `velocity.com`) into the same flat tables. The sample data itself demonstrates the absence of tenant boundaries and makes the leakage risk easy to reproduce.
