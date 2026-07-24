# DATABASE.md

# Recall Database Architecture

Version: 1.0

This document defines the persistent data model for Recall.

The database is the source of truth for all user data.

AI agents should never invent new tables or relationships without updating this document.

---

# Database Principles

1. PostgreSQL is the primary database.

2. Every object belongs to a user.

3. Soft delete whenever possible.

4. Never duplicate information.

5. Store relationships instead of nesting data.

6. Binary files are stored in Object Storage.

7. Embeddings live alongside resources using pgvector.

---

# Storage Overview

Recall uses multiple storage systems.

PostgreSQL

Purpose

- relational data
- users
- resources
- projects
- collections
- notes

---

pgvector

Purpose

- semantic search
- similarity lookup
- recommendations

---

Redis

Purpose

- cache
- sessions
- queues
- rate limiting

---

Object Storage

Purpose

- PDFs
- images
- audio
- videos
- attachments

---

# Core Entities

The application revolves around one entity.

```
User

↓

Resources

↓

Everything else
```

Projects, collections, notes, AI chats and analytics all connect back to Resources.

---

# Entity Overview

```
User
│
├── Resources
│      ├── Tags
│      ├── Embedding
│      ├── Notes
│      ├── Highlights
│      └── AI Chats
│
├── Projects
│      └── Resources
│
├── Collections
│      └── Resources
│
├── Daily Reviews
│
├── Notifications
│
└── Settings
```

---

# Users

Represents an authenticated account.

Fields

- id
- email
- username
- display_name
- avatar_url
- provider
- created_at
- updated_at
- deleted_at

Relationships

User owns

- Resources
- Projects
- Collections
- Notes
- AI Chats
- Notifications
- Settings

---

# Resources

The most important table.

Every captured item becomes one Resource.

Supported Types

- article
- pdf
- youtube
- github
- image
- note
- markdown
- voice
- file

Fields

- id
- user_id
- type
- title
- source_url
- content
- summary
- reading_time
- language
- status
- thumbnail
- metadata_json
- created_at
- updated_at
- deleted_at

Status

- processing
- ready
- failed
- archived

Rules

A Resource never belongs to multiple users.

Deleting a Resource should not delete analytics history.

---

# Embeddings

One embedding per resource version.

Fields

- id
- resource_id
- vector
- model
- dimensions
- created_at

Purpose

Supports

- semantic search
- recommendations
- related resources

---

# Tags

Simple labels.

Fields

- id
- name

Relationship

Many-to-many

Resources

↔

Tags

Tags may be

- AI generated
- user generated

---

# Collections

Logical grouping of resources.

Fields

- id
- owner_id
- name
- description
- color
- icon
- created_at

Relationship

Many-to-many

Collections

↔

Resources

A resource may belong to many collections.

---

# Projects

Represents active work.

Fields

- id
- owner_id
- title
- description
- status
- progress
- created_at

Status

- active
- completed
- archived

Projects contain

- Resources
- Notes
- AI Chats

---

# Notes

Markdown documents.

Fields

- id
- owner_id
- project_id
- resource_id
- title
- markdown
- created_at
- updated_at

Notes may exist

- independently
- inside projects
- attached to resources

---

# Highlights

Stores important excerpts.

Fields

- id
- resource_id
- text
- location
- color
- note

Highlights belong to a single resource.

---

# AI Conversations

Stores chat history.

Fields

- id
- user_id
- context_type
- context_id
- title
- created_at

Messages stored separately.

---

# AI Messages

Fields

- id
- conversation_id
- role
- content
- citations
- token_usage
- created_at

Roles

- user
- assistant
- system

---

# Notifications

Fields

- id
- user_id
- type
- title
- body
- read
- scheduled_for
- created_at

---

# Daily Review

Tracks review sessions.

Fields

- id
- user_id
- review_date
- completed
- duration
- resources_reviewed

---

# User Settings

Stores preferences.

Examples

- theme
- language
- AI provider
- notification preferences
- privacy settings
- export settings

Never hardcode user preferences.

---

# Analytics Events

Append-only table.

Fields

- id
- user_id
- event
- entity_type
- entity_id
- metadata
- timestamp

Examples

- resource_saved
- search_executed
- ai_chat_started
- project_created

Never modify historical analytics.

---

# Relationship Tables

Many-to-many tables

collection_resources

project_resources

resource_tags

These tables should only contain relationship metadata.

Never duplicate resource information.

---

# Soft Delete Strategy

Entities supporting soft delete

- Users
- Resources
- Projects
- Collections
- Notes

Deleted records remain recoverable until permanent cleanup.

Embeddings and indexes should be removed only after the resource is permanently deleted.

---

# Indexing Strategy

Always index

Primary Keys

Foreign Keys

Email

Resource Status

Created Date

Updated Date

Search Fields

Vector Column

Frequently filtered fields

Do not index rarely queried columns.

---

# Transactions

Use transactions for

- creating resources
- deleting resources
- project updates
- collection updates
- bulk imports

Never leave partially completed writes.

---

# Ownership Rules

Every resource belongs to exactly one user.

Projects cannot reference resources owned by another user.

Collections cannot contain foreign resources.

Notes inherit ownership from their creator.

Every API must verify ownership before reading or writing data.

---

# Naming Conventions

Tables

snake_case plural

Examples

users

resources

projects

Columns

snake_case

Primary Keys

id

Foreign Keys

<entity>_id

Examples

user_id

project_id

resource_id

---

# Future Tables

Reserved for future versions

- teams
- workspaces
- shared_resources
- comments
- organizations
- api_keys
- integrations
- audit_logs

Do not implement until required.

---

# Guiding Principle

Everything in Recall ultimately connects back to a Resource.

When designing new features:

Ask first,

"Should this be a new table, or is it simply another relationship to a Resource?"

In most cases, the correct answer is the latter.