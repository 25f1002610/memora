# PROJECT.md

# Recall

Version: 1.0

Status: Active Development

---

# Overview

Recall is an AI-powered Personal Knowledge Operating System (PKOS).

Its purpose is to help users capture, organize, retrieve, and apply knowledge with minimal friction.

Unlike traditional note-taking or bookmarking applications, Recall automatically understands the information a user saves and builds a connected knowledge base around it.

The goal is not to store information.

The goal is to make information useful again when it matters.

---

# Vision

Recall should become the user's external memory.

The application should help users answer questions like:

- Where did I save that article?
- What did I learn about OAuth?
- Which resources helped me build my last project?
- What should I review today?
- What have I forgotten?

Instead of forcing users to manually organize information, Recall continuously understands and organizes it using AI.

---

# Core Principles

## Capture First

Saving information should never interrupt the user's workflow.

A capture action should require as few interactions as possible.

---

## AI Organizes

Users should not spend time creating folder structures.

The system automatically generates:

- summaries
- tags
- embeddings
- relationships
- recommendations

Users can override AI decisions at any time.

---

## Retrieval Over Storage

The value of Recall comes from finding knowledge quickly.

Everything in the product should improve retrieval.

---

## Calm Interface

The interface should never overwhelm the user.

Design priorities:

- whitespace
- clear hierarchy
- minimal distractions
- one primary action per screen

---

## Privacy First

User knowledge belongs to the user.

Requirements:

- exportable
- encrypted
- transparent AI usage
- user-controlled deletion

---

# Target Users

Primary

- Software Engineers
- Students
- Researchers
- Founders

Secondary

- Writers
- Designers
- Product Managers
- Lifelong Learners

---

# Product Scope

Recall manages knowledge.

Recall does not replace:

- Google Docs
- Notion
- Obsidian
- IDEs

Instead, it integrates with them.

---

# Primary Features

Authentication

Dashboard

Universal Capture

Knowledge Library

Semantic Search

AI Assistant

Collections

Projects

Future Me

Daily Review

Learning Analytics

Notifications

Offline Sync

Settings

---

# User Journey

Capture

↓

Understand

↓

Store

↓

Connect

↓

Retrieve

↓

Apply

↓

Review

↓

Learn

↓

Repeat

Every feature should support at least one stage of this journey.

---

# High-Level Architecture

Frontend

Flutter

↓

REST API

↓

FastAPI Backend

↓

Application Services

↓

Repositories

↓

PostgreSQL

pgvector

Redis

Object Storage

↓

Background Workers

↓

AI Providers

---

# Technology Stack

Frontend

- Flutter
- Dart
- Riverpod
- GoRouter
- Dio
- Hive / Isar

Backend

- FastAPI
- Python
- SQLAlchemy
- Pydantic
- Alembic

Database

- PostgreSQL
- pgvector
- Redis

Storage

- S3 Compatible Object Storage

AI

- Gemini
- OpenAI
- OCR Engine
- Embedding Model

Infrastructure

- Docker
- GitHub Actions
- Nginx
- Prometheus
- Grafana

---

# Development Phases

Phase 1

- Authentication
- Dashboard
- Capture
- Library

Phase 2

- Search
- AI Chat
- Collections
- Projects

Phase 3

- Future Me
- Analytics
- Notifications
- Offline Sync

Phase 4

- Browser Extension
- Desktop Client
- Public API

---

# Success Metrics

The product succeeds when users:

- spend less time searching
- rediscover forgotten knowledge
- consistently review information
- complete projects faster
- trust Recall as their external memory

---

# Non-Goals

Recall is not:

- a social network
- a messaging application
- a document editor
- a cloud drive
- a task management platform

Features outside the product vision should not be added without a documented architectural decision.

---

# Engineering Philosophy

Prioritize:

- simplicity
- readability
- consistency
- automation
- maintainability

Avoid:

- premature optimization
- unnecessary abstractions
- duplicated logic
- framework-specific business logic

---

# Definition of Done

A feature is complete only when:

- implementation is finished
- tests pass
- API is documented
- loading and error states exist
- accessibility is considered
- analytics events are added
- documentation is updated

---

# Repository Documentation

All contributors and AI agents should read documents in this order:

1. PROJECT.md
2. AGENTS.md
3. SYSTEM.md
4. TECH_STACK.md
5. Relevant feature specification

No implementation should begin without understanding these documents.

---

# Final Product Goal

Users should eventually stop thinking:

"I know I saved this somewhere."

and instead think:

"Recall knows where it is."