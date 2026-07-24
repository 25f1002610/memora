# BACKEND.md

# Recall Backend Architecture

Version: 1.0

This document defines the backend architecture for Recall.

The backend is responsible for business logic, orchestration, authentication, data access, AI integration, and background processing.

Clients should treat the backend as the single source of truth.

---

# Guiding Principles

The backend should be:

- Modular
- Testable
- Async-first
- Strongly typed
- Stateless
- API-first

Business logic should never depend on FastAPI.

FastAPI is only the transport layer.

---

# High-Level Architecture

```
Flutter

↓

REST API

↓

FastAPI

↓

Application Services

↓

Repositories

↓

Database

↓

External Services
```

Every request must flow through these layers.

Never bypass them.

---

# Layer Responsibilities

## API Layer

Responsibilities

- Receive HTTP requests
- Authenticate users
- Validate input
- Return responses

Must NOT

- Query the database directly
- Call AI providers directly
- Implement business logic

---

## Service Layer

Responsible for all business logic.

Examples

- Create Resource
- Search Library
- Generate Summary
- Create Project
- Process Capture

Services coordinate work.

Services should not know anything about HTTP.

---

## Repository Layer

Repositories communicate with the database.

Responsibilities

- CRUD
- Pagination
- Filtering
- Transactions

Repositories should never contain business rules.

---

## Infrastructure Layer

Responsible for external systems.

Examples

- PostgreSQL
- Redis
- Object Storage
- OpenAI
- Gemini
- Email
- OCR

Infrastructure should be replaceable.

---

# Folder Structure

```
backend/

app/

api/
    v1/

core/

config/

dependencies/

models/

schemas/

services/

repositories/

workers/

tasks/

utils/

middleware/

tests/
```

Every feature follows the same structure.

---

# Feature Organization

Example

```
services/

capture_service.py

search_service.py

project_service.py

notification_service.py

ai_service.py
```

Repositories

```
repositories/

resource_repository.py

project_repository.py

user_repository.py
```

Avoid "misc.py" or "helpers.py".

---

# Request Lifecycle

```
Client Request

↓

Authentication

↓

Validation

↓

API Route

↓

Service

↓

Repository

↓

Database

↓

Response Model

↓

Client
```

No shortcuts.

---

# Dependency Injection

Always inject

- repositories
- services
- configuration
- AI clients

Never instantiate dependencies inside routes.

Bad

```
client = OpenAI(...)
```

Good

```
Depends(get_ai_service)
```

---

# Async Guidelines

Use async for

- database access
- HTTP requests
- file storage
- AI providers

Avoid blocking operations.

CPU-heavy work belongs in background workers.

---

# Background Processing

The API should respond quickly.

Heavy work must be queued.

Examples

- OCR
- Summaries
- Embeddings
- Recommendations
- Notifications
- Search indexing

```
Capture

↓

API

↓

Queue

↓

Worker

↓

Database
```

Never block API responses while processing.

---

# Authentication

Supported

- Email + Password
- Google OAuth

Future

- GitHub
- Apple

JWT is used for authentication.

Refresh tokens are required.

Passwords must be hashed.

Never store plain-text credentials.

---

# Authorization

Every request must verify ownership.

Example

```
Resource.owner_id

==

Authenticated User
```

Never expose another user's data.

---

# Validation

Every request uses Pydantic models.

Never accept raw dictionaries.

Validation belongs before business logic.

---

# Response Models

Always return typed responses.

Never return ORM objects directly.

Use response DTOs.

Example

```
ResourceResponse

SearchResponse

UserResponse
```

---

# Error Handling

Centralized.

Use consistent error format.

```
{
  "error": {
      "code": "RESOURCE_NOT_FOUND",
      "message": "...",
      "details": {}
  }
}
```

Never expose stack traces.

---

# Logging

Every request should log

- user
- endpoint
- duration
- status

Errors should include

- correlation ID
- stack trace (internal only)
- request context

Never log

- passwords
- tokens
- AI prompts containing private data

---

# Caching

Use Redis for

- dashboard
- search results
- user profile
- recommendations
- sessions

Never cache sensitive user data globally.

Invalidate cache after writes.

---

# AI Integration

The backend never talks directly to LLMs.

Use an abstraction.

```
Service

↓

AI Gateway

↓

Provider Adapter

↓

Gemini

OpenAI
```

Providers should be interchangeable.

---

# File Processing

Every uploaded file follows

```
Upload

↓

Object Storage

↓

Metadata

↓

Queue

↓

Extraction

↓

Embedding

↓

Ready
```

Never store uploaded files on the application server.

---

# Search Flow

```
Search Request

↓

Keyword Search

+

Vector Search

↓

Ranking

↓

Filters

↓

Response
```

Search logic belongs in SearchService.

---

# Security

Always

- validate input
- sanitize filenames
- check ownership
- rate limit endpoints
- use HTTPS
- rotate secrets

Never trust client input.

---

# Transactions

Use transactions when

- creating resources
- deleting resources
- bulk updates
- moving resources
- project operations

Rollback on failure.

---

# API Versioning

Routes

```
/api/v1/
```

Breaking changes require

```
/api/v2/
```

Never silently break clients.

---

# Testing

Every service should have

- unit tests

Critical APIs should have

- integration tests

Business logic should be tested independently of FastAPI.

---

# Coding Rules

Services

- one responsibility
- small methods
- descriptive names

Repositories

- database only

Routes

- orchestration only

Utilities

- pure functions

Avoid giant classes.

---

# Adding a New Feature

Every feature should include

- API route
- Pydantic schemas
- Service
- Repository
- Tests
- Documentation
- Analytics events

No feature is complete without all of them.

---

# Definition of Good Backend Code

Good backend code is:

- Predictable
- Modular
- Easy to test
- Easy to replace
- Easy to understand

A new engineer or AI agent should understand any feature within a few minutes.

If a feature requires reading unrelated modules to understand it, the architecture should be reconsidered.