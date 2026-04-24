# Security Decisions

This file records the security-impacting decisions made during the refactor.

## Decision Log

- Tenant isolation is enforced structurally with a `tenants` table plus `tenant_id` foreign keys on `users` and `projects`.
- Request scoping for user and project reads uses the `x-tenant-id` header until a stronger auth context exists.
- User emails are required and unique per tenant, so identity collisions cannot be created inside the same organization.
- User roles are limited to `admin`, `manager`, and `employee` by a database check constraint.
- Salary lives in a separate `compensation` table so routine user reads no longer carry payroll data.
- Project ownership is tenant-aligned through a composite foreign key on `(tenant_id, owner_user_id)`.
- Billing details are one-to-one with users and cascade on delete to prevent orphaned billing rows.
- Billing address and payment metadata now live in separate tables to reduce the amount of sensitive data any single read can expose.