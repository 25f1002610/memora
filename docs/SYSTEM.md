# SYSTEM.md

# Recall System Architecture

Version: 1.0

This document explains how Recall works as a complete system.

It is intended for both human developers and AI coding agents.

---

# System Overview

Recall is an AI-powered Personal Knowledge Operating System.

Every resource follows the same lifecycle regardless of where it comes from.

Examples:

- YouTube Video
- Blog Article
- PDF
- GitHub Repository
- Image
- Voice Note
- Manual Note

Although the inputs differ, they all become the same internal object:

Resource

Everything in Recall revolves around Resources.

---

# Core System

The system consists of seven major subsystems.

1. Authentication

2. Capture

3. Processing

4. Storage

5. Retrieval

6. Intelligence

7. Review

Each subsystem has a single responsibility.

No subsystem should perform another subsystem's work.

---

# Resource Lifecycle

Every resource follows the exact same pipeline.

```
User Captures Resource
        │
        ▼
Validation
        │
        ▼
Metadata Extraction
        │
        ▼
Content Extraction
        │
        ▼
AI Processing
        │
        ▼
Embedding Generation
        │
        ▼
Database Storage
        │
        ▼
Search Index
        │
        ▼
Recommendations
        │
        ▼
Dashboard
```

Every feature should plug into this lifecycle instead of creating a parallel flow.

---

# Capture Pipeline

Purpose

Convert anything the user saves into a standardized Resource.

Supported inputs

- URL
- PDF
- Image
- Video
- Markdown
- Plain Text
- Voice Recording
- Browser Extension
- Mobile Share Sheet

Capture should finish immediately.

Heavy processing should happen asynchronously.

---

# Processing Pipeline

After capture, background workers process the resource.

Tasks include

- Metadata extraction
- Text extraction
- OCR
- AI summary
- Tag generation
- Embedding generation
- Duplicate detection
- Related resource discovery
- Reading time estimation

Processing should be modular.

Adding a new processor must not require changing existing processors.

---

# Storage Layer

Recall stores different kinds of information in different systems.

Structured Data

PostgreSQL

Examples

- Users
- Resources
- Projects
- Collections
- Notes

Semantic Search

pgvector

Stores vector embeddings.

Fast Retrieval

Redis

Stores

- cache
- sessions
- queues
- rate limits

Large Files

Object Storage

Examples

- PDFs
- Images
- Attachments
- Audio

Never store binary files inside PostgreSQL.

---

# Retrieval Pipeline

When a user searches,

the application performs:

Keyword Search

+

Semantic Search

+

Ranking

↓

Unified Results

Results are ranked using

- semantic similarity
- keyword match
- project relevance
- user history
- AI confidence

---

# AI Pipeline

AI never operates directly on raw user input.

Every AI request follows:

```
User Prompt

↓

Context Builder

↓

Relevant Resources

↓

Prompt Construction

↓

LLM

↓

Response Validation

↓

Response
```

This architecture prevents hallucinations and keeps answers grounded.

---

# Recommendation Pipeline

Recommendations come from multiple signals.

Signals include

- Recent activity
- Reading history
- Projects
- Collections
- Similar embeddings
- Forgotten resources
- User goals
- Future Me reminders

Recommendations should always be explainable.

Every recommendation must answer

"Why was this recommended?"

---

# Dashboard Pipeline

The dashboard is not a database table.

It is generated dynamically.

Sources include

- recent resources
- active projects
- daily review
- recommendations
- analytics
- reminders

The dashboard is a composition layer.

---

# Offline Strategy

The application should remain useful without internet access.

Available Offline

- Library
- Notes
- Cached Resources
- Search History
- Recent Searches
- Draft Captures

Unavailable Offline

- AI Chat
- Cloud Sync
- Remote Search
- Embedding Generation

When connectivity returns,

background synchronization resumes automatically.

---

# Event Flow

Every major action emits an event.

Examples

Resource Saved

↓

Analytics

↓

Recommendations

↓

Dashboard Update

↓

Notifications

Features should communicate through events where practical instead of tightly coupling services.

---

# Dependency Rules

Allowed

Flutter

↓

API

↓

Service

↓

Repository

↓

Database

Not Allowed

UI → Database

UI → AI Provider

API → Database (business logic bypass)

Repository → UI

Worker → UI

These rules must never be violated.

---

# Module Responsibilities

Authentication

Identity and access.

Capture

Resource ingestion.

Processing

Content understanding.

Library

Storage and browsing.

Search

Knowledge retrieval.

AI Assistant

Reasoning over user knowledge.

Projects

Contextual organization.

Future Me

Knowledge resurfacing.

Analytics

Learning insights.

Notifications

User communication.

Each module should own its domain and avoid leaking responsibilities.

---

# Background Jobs

The following tasks must always run asynchronously.

- Metadata extraction
- OCR
- AI summaries
- Embeddings
- Recommendation refresh
- Notification scheduling
- Analytics aggregation
- Search indexing

The API should return quickly and never wait for long-running operations.

---

# Failure Handling

Every pipeline should fail gracefully.

If one processor fails:

- continue remaining processors where possible
- record the failure
- retry when appropriate
- never lose the original resource

Resource integrity is more important than processing completeness.

---

# Guiding Rule

Every feature should fit into the existing system.

Do not create special-case pipelines.

If a new feature requires bypassing the architecture, redesign the feature instead.

A predictable architecture is more valuable than a clever shortcut.