# API.md

# Recall API Standards

Version: 1.0

This document defines how every API endpoint in Recall should be designed.

Every API should feel consistent regardless of which feature it belongs to.

The frontend should never need feature-specific networking logic.

---

# API Philosophy

The API exists to expose business capabilities.

It should not expose database implementation details.

Clients should communicate in terms of resources, projects, collections, searches, and AI conversations rather than tables.

---

# General Rules

Use REST.

Use JSON.

Use HTTPS.

Use nouns for resources.

Avoid verbs in URLs.

Good

GET /resources

POST /projects

PATCH /collections/{id}

Bad

/createProject

/getResources

/deleteCollection

---

# Base URL

```

/api/v1

```

Breaking changes require

```

/api/v2

```

Never silently change existing contracts.

---

# Authentication

Authenticated endpoints require

```

Authorization: Bearer <access_token>

```

Unauthenticated endpoints

- Login
- Register
- Refresh Token
- Health Check

Every protected endpoint must validate ownership.

---

# Standard Response

Success

```json
{
  "success": true,
  "data": {},
  "meta": {}
}
```

Failure

```json
{
  "success": false,
  "error": {
    "code": "RESOURCE_NOT_FOUND",
    "message": "The requested resource does not exist.",
    "details": {}
  }
}
```

Keep response structures identical across all endpoints.

---

# HTTP Status Codes

200

Successful request

201

Created

204

No content

400

Validation error

401

Authentication required

403

Forbidden

404

Not found

409

Conflict

422

Invalid input

429

Rate limited

500

Unexpected server error

Use standard HTTP semantics.

---

# Pagination

Use cursor-based pagination.

Example

```
GET /resources?cursor=abc123&limit=20
```

Response

```json
{
  "success": true,
  "data": [],
  "meta": {
    "next_cursor": "xyz456",
    "has_more": true
  }
}
```

Avoid page-number pagination for large collections.

---

# Filtering

Filters should be query parameters.

Example

```
GET /resources?type=pdf&favorite=true
```

Multiple filters may be combined.

Filtering should be consistent across endpoints.

---

# Sorting

Use

```
sort_by

sort_order
```

Example

```
GET /resources?sort_by=created_at&sort_order=desc
```

Never invent feature-specific sorting syntax.

---

# Searching

Search endpoint

```
GET /search?q=oauth
```

Optional parameters

- type
- project
- collection
- tags
- language

Search should support combining filters.

---

# Partial Updates

Use PATCH.

Only changed fields should be sent.

Example

```json
{
  "title": "Updated Title"
}
```

Do not require clients to resend unchanged fields.

---

# Batch Operations

Use dedicated endpoints.

Example

```
POST /resources/bulk-delete

POST /collections/bulk-add
```

Avoid sending arrays to single-resource endpoints.

---

# File Uploads

Uploads return immediately.

Heavy processing occurs asynchronously.

Flow

```
Upload

↓

Accepted

↓

Background Processing

↓

Ready
```

Clients should poll or subscribe for processing status.

---

# Long Running Operations

Return

202 Accepted

Example

- OCR
- AI Summary
- Embedding Generation

Do not keep HTTP connections open unnecessarily.

---

# Idempotency

The following operations should be idempotent where appropriate.

- Create Resource
- Upload File
- Retry Processing
- Payment (future)

Support

```
Idempotency-Key
```

to prevent accidental duplicates.

---

# Validation

Every request uses typed request models.

Reject invalid requests early.

Never rely solely on frontend validation.

---

# Dates

Use ISO 8601.

Example

```
2026-07-25T18:30:00Z
```

Never return locale-specific date formats.

---

# Resource Naming

Collections

Projects

Resources

Users

Notes

Settings

Use plural resource names.

---

# Versioning Strategy

Minor additions

Backward compatible.

Major changes

New API version.

Never remove fields without deprecation.

---

# Error Codes

Examples

AUTH_001

Invalid credentials

AUTH_002

Expired token

RESOURCE_001

Resource not found

SEARCH_001

No results

AI_001

Provider unavailable

UPLOAD_001

Unsupported file type

Every error should have a stable code.

---

# Rate Limiting

Protect

- Login
- AI Chat
- Search
- Upload

Return

429 Too Many Requests

Include retry information.

---

# Security

Always

- authenticate
- authorize
- validate
- sanitize

Never expose

- stack traces
- SQL errors
- internal IDs
- provider secrets

---

# Caching

Safe GET endpoints may be cached.

Authenticated responses should use private cache policies.

Invalidate cache after writes.

---

# API Documentation

Every endpoint should document

- Purpose
- Request schema
- Response schema
- Authentication
- Permissions
- Error codes
- Example requests
- Example responses

Documentation should be generated from code where practical.

---

# Endpoint Design Checklist

Before adding an endpoint, verify:

- Does a similar endpoint already exist?
- Is the URL resource-oriented?
- Is the request validated?
- Is the response typed?
- Are errors standardized?
- Does it respect ownership rules?
- Is pagination required?
- Should it be idempotent?
- Is it documented?
- Is it tested?

---

# Guiding Principle

A frontend developer or AI agent should be able to predict how any new endpoint behaves before reading its implementation.

Consistency is a feature.