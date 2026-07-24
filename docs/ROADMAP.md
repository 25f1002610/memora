# Recall Development Roadmap

Version: 1.0

This roadmap outlines the step-by-step procedure to build Recall from the ground up. The development is divided into sequential phases, ensuring that core infrastructure is stable before adding complex AI and productivity features.

---

## Phase 1: Foundation & Scaffolding
**Goal:** Establish the development environments and core infrastructure.

* **Backend (FastAPI)**
  * Initialize Python environment and FastAPI project structure.
  * Setup PostgreSQL database connection and SQLAlchemy/Alembic for migrations.
  * Implement base API routing, CORS, and centralized exception handling.
  * Setup Docker & Docker Compose for local development (API + DB + Redis).
* **Frontend (Flutter)**
  * Initialize Flutter project.
  * Configure routing (e.g., `go_router`) and state management (e.g., Riverpod).
  * Implement the core Design System (colors, typography, base components) defined in `DESIGN_SYSTEM.md`.

## Phase 2: Identity & Authentication (Module 1)
**Goal:** Secure the application and manage user sessions.

* **Backend**
  * Create `Users` and `Sessions` database tables.
  * Implement JWT authentication (login, register, refresh tokens, logout).
  * Integrate Google OAuth.
* **Frontend**
  * Build Registration, Login, and Onboarding screens.
  * Implement secure token storage (SecureStorage) and Auth state observers.
  * Build the initial empty Dashboard screen for logged-in users.

## Phase 3: The Capture Engine (Module 3)
**Goal:** Build the core capability to ingest and process knowledge asynchronously.

* **Backend**
  * Setup a task queue (e.g., Celery or RQ) with Redis for asynchronous background processing.
  * Create the `Resources` and `Embeddings` tables (using `pgvector`).
  * Implement the ingestion pipeline: URL parsing, HTML/text extraction, and PDF text extraction.
  * Integrate AI APIs (OpenAI/Gemini) for metadata extraction, tag generation, and summarization.
  * Generate text embeddings and store them in the vector database.
* **Frontend**
  * Implement the "Add Resource" UI (paste URL, upload PDF).
  * Implement OS-level Share Intents (so users can share links directly to Recall from other apps).
  * Build the processing status indicators (loading states).

## Phase 4: Knowledge Library & Resource Details (Modules 4 & 5)
**Goal:** Allow users to browse, read, and interact with their saved knowledge.

* **Backend**
  * Implement CRUD APIs for Resources (pagination, filtering, sorting).
  * Implement APIs for Highlights, Notes, and Reading Progress.
* **Frontend**
  * Build the Library screen with filtering and sorting controls.
  * Build the Resource Detail View (Markdown rendering, PDF viewer, reading progress tracking).
  * Implement UI for adding personal notes and highlights.

## Phase 5: Semantic Search & AI Discovery (Modules 7 & 8)
**Goal:** Make retrieval effortless using AI and vector search.

* **Backend**
  * Implement Semantic Search API (query embedding -> vector similarity search).
  * Implement Natural Language Question API (RAG architecture for chatting with resources).
* **Frontend**
  * Build the global Search UI (instant results, semantic suggestions).
  * Integrate the AI Assistant Chat UI within the Resource Detail View.

## Phase 6: Organization & Productivity (Modules 6 & 9)
**Goal:** Group knowledge logically and tie it to actionable goals.

* **Backend**
  * Create tables and APIs for `Collections` and `Projects`.
  * Implement "Smart Collection" generation (grouping by vector similarity).
* **Frontend**
  * Build Collections Management (manual and AI-curated).
  * Build Project Workspaces (progress tracking, associated resources).

## Phase 7: Retention & Review (Modules 11 & 12)
**Goal:** Resurface knowledge to improve long-term retention.

* **Backend**
  * Implement scheduling logic for "Daily Review" and "Future Me" reminders.
  * Generate personalized AI recommendations based on user history.
* **Frontend**
  * Complete the dynamic Dashboard (Daily Summary, AI Recommendations, Continue Learning).
  * Build the Daily Review interactive flow.

## Phase 8: Polish, Analytics, & Launch
**Goal:** Ensure the app is production-ready.

* Implement user analytics and telemetry.
* Finalize Offline Mode and local caching (e.g., using Hive or SQLite in Flutter).
* Accessibility audits, performance profiling, and QA testing.
* Production deployment (App Stores & Cloud Infrastructure).
