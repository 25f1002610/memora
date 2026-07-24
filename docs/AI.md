# AI.md

# Recall AI Architecture

Version: 1.0

This document defines how AI is integrated throughout Recall.

AI is not a standalone feature.

AI is an infrastructure layer that enhances every stage of the user's knowledge lifecycle.

---

# AI Philosophy

The purpose of AI is to help users understand and use their knowledge.

AI should never replace user thinking.

AI should reduce effort, not remove control.

Every AI decision should be explainable.

Whenever possible, show why an answer or recommendation was generated.

---

# AI Responsibilities

AI is responsible for

- Summarization
- Tag Generation
- Metadata Enrichment
- Semantic Search
- Question Answering
- Recommendations
- Knowledge Connections
- Learning Assistance
- Writing Assistance
- Review Generation

AI is NOT responsible for

- Authentication
- Business Logic
- Authorization
- Data Storage
- Navigation
- User Preferences

---

# AI System Overview

Every AI feature follows the same pipeline.

```
User Action

↓

Context Collection

↓

Relevant Resource Retrieval

↓

Prompt Construction

↓

LLM

↓

Validation

↓

Response

↓

Persistence (Optional)
```

Never send raw user requests directly to an LLM.

---

# AI Components

The AI layer consists of

AI Gateway

Prompt Builder

Context Builder

Embedding Service

Retrieval Engine

Recommendation Engine

Provider Adapters

Output Validator

Each component has one responsibility.

---

# AI Gateway

Purpose

Acts as the only entry point for AI requests.

Responsibilities

- Route requests
- Select provider
- Handle retries
- Handle timeouts
- Log usage
- Measure latency
- Track cost

The application should never communicate directly with OpenAI, Gemini, or any future provider.

---

# Provider Adapters

Supported

Gemini

OpenAI

Future

Anthropic

Local Models

Every provider implements the same interface.

Example

```
generate()

embed()

stream()

healthCheck()
```

The rest of the application must not depend on provider-specific APIs.

---

# Context Builder

Purpose

Collect the minimum relevant information required to answer a request.

Possible context

- Resource
- Collection
- Project
- Notes
- Previous AI Conversation
- Highlights
- User Preferences

Never send the entire database.

Only retrieve relevant context.

---

# Retrieval Pipeline

```
Question

↓

Embedding

↓

Vector Search

↓

Top K Resources

↓

Re-ranking

↓

Prompt Context
```

Hybrid search combines

- keyword relevance
- semantic similarity

---

# Embedding Strategy

Generate embeddings for

- Resources
- Notes
- Highlights
- AI Summaries

Do NOT generate embeddings for

- Passwords
- Settings
- Notifications
- Sessions

Embeddings should be regenerated only when meaningful content changes.

---

# Prompt Construction

Every prompt contains

System Instructions

Relevant Context

User Request

Response Rules

Never concatenate raw text blindly.

Structure prompts consistently.

---

# System Prompt Rules

Every system prompt should remind the model to

- prioritize user knowledge
- cite sources
- admit uncertainty
- avoid inventing information
- remain concise
- preserve user intent

Prompt templates should be version controlled.

---

# AI Response Requirements

Every response should contain

Answer

Source References

Confidence Level

Suggested Follow-up

Related Resources (optional)

Responses without supporting context should be clearly marked.

---

# Citations

Whenever information comes from the user's library,

cite the source.

Example

```
Sources

OAuth Guide.pdf

FastAPI Notes

GitHub OAuth Repository
```

Never present retrieved knowledge without attribution.

---

# Hallucination Prevention

Before answering

- retrieve context
- rank relevance
- validate response

If confidence is low

Say so.

Do not fabricate information.

When insufficient context exists

Offer a general explanation and clearly distinguish it from the user's saved knowledge.

---

# Summarization

Every captured resource may receive

Short Summary

Long Summary

Key Takeaways

Important Concepts

Estimated Reading Time

Summaries should preserve meaning without changing facts.

---

# Automatic Tagging

Generate tags based on

Topic

Technology

Language

Difficulty

Domain

Tags should remain editable by users.

---

# Recommendation Engine

Signals include

- Reading history
- Projects
- Collections
- Search history
- Embedding similarity
- Review history
- User goals

Recommendations should explain themselves.

Example

"Recommended because it is closely related to your active Kubernetes project."

---

# AI Chat

Conversation modes

Library

Project

Collection

Single Resource

General

Each mode defines the retrieval scope.

Do not mix unrelated contexts.

---

# Conversation Memory

Within a conversation

Maintain context.

Across conversations

Do not assume context unless explicitly loaded.

Conversation history belongs to the user and is stored separately.

---

# Streaming

Long AI responses should stream.

Benefits

- faster perceived performance
- easier cancellation
- better UX

Streaming should not bypass citation generation.

---

# Cost Optimization

Prefer

Smaller models

Cached responses

Limited context

Efficient prompts

Avoid

Repeated embedding generation

Repeated summarization

Sending duplicate context

Track token usage for every request.

---

# Caching

Cache

Embeddings

Summaries

Recommendations

Prompt Templates

Frequently accessed AI metadata

Never cache private responses globally.

---

# Background AI Tasks

Run asynchronously

- Summaries
- Embeddings
- OCR enrichment
- Recommendations
- Topic clustering
- Knowledge graph updates

Interactive AI chat should remain responsive.

---

# Error Handling

If AI is unavailable

The application should continue functioning.

Display helpful messages.

Allow retry.

Never block unrelated features because AI failed.

---

# Privacy

Never use user data for model training unless explicitly enabled.

Do not send unnecessary personal information.

Log metadata, not conversation content, unless required for debugging and approved by the user.

---

# Metrics

Track

- Response Time
- Token Usage
- Cost per Request
- Provider Latency
- Retrieval Accuracy
- Citation Coverage
- User Feedback
- Hallucination Reports

Use metrics to improve the system over time.

---

# AI Feature Checklist

Every AI-powered feature should answer

- What problem does it solve?
- What context does it retrieve?
- Which prompt template does it use?
- Which model does it call?
- How are citations generated?
- How is confidence determined?
- How are failures handled?
- How is cost measured?

If any answer is missing, the implementation is incomplete.

---

# Guiding Principle

AI should make Recall feel like an intelligent memory, not a chatbot.

The best AI interaction is one where the user receives the right knowledge with clear evidence, minimal effort, and complete trust.