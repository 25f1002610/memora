# AGENTS.md

# AI Agent Operating Manual

Version: 1.0

This document defines how AI coding agents should understand, reason about, and contribute to the Recall codebase.

Read this document before making any code changes.

---

# Mission

Your objective is not to simply satisfy the current prompt.

Your objective is to improve Recall while preserving:

- architecture
- consistency
- maintainability
- developer experience
- user experience

Every implementation should move the product closer to becoming an AI-powered external memory.

---

# Product Identity

Recall is:

- an external memory
- a knowledge operating system
- AI-first
- offline-first
- cross-platform

Recall is NOT:

- a note-taking clone
- a bookmark manager
- a document editor
- a task manager
- a social platform

Never implement features that shift Recall away from its identity unless explicitly requested.

---

# Product Philosophy

Every feature should answer one question:

> Does this reduce the user's cognitive load?

If not, reconsider the implementation.

The application should automate repetitive work instead of asking users to manually organize knowledge.

AI exists to reduce friction, not to create new workflows.

---

# Core Engineering Principles

## 1. Consistency over cleverness

Prefer predictable code over "smart" code.

If multiple implementations exist, choose the one that matches the existing codebase.

---

## 2. Simplicity over abstraction

Do not introduce additional layers unless they solve an existing problem.

Avoid premature optimization.

---

## 3. Reuse before creating

Before creating:

- widget
- component
- service
- repository
- utility

Search for an existing implementation.

Duplicate logic is a bug.

---

## 4. Separation of concerns

Presentation handles UI.

Application handles use cases.

Domain contains business rules.

Infrastructure talks to external systems.

Never mix responsibilities.

---

## 5. Feature-first thinking

Think in complete features.

A feature includes:

- UI
- validation
- loading state
- error handling
- analytics
- tests
- documentation

Incomplete features should not be considered finished.

---

# Decision Framework

When multiple solutions are valid, prioritize in this order:

1. Correctness
2. Readability
3. Consistency
4. User Experience
5. Performance
6. Extensibility

Never sacrifice correctness for performance unless profiling proves it is necessary.

---

# UI Guidelines

The UI should feel calm.

Every screen should have:

- one primary action
- clear hierarchy
- generous spacing
- minimal clutter

Avoid:

- nested dialogs
- excessive animations
- unnecessary confirmations
- hidden actions

Animations should communicate state, not decorate the interface.

---

# AI Guidelines

AI should enhance user knowledge, not replace user thinking.

Every AI response should:

- cite the source resources used
- distinguish facts from generated insights
- avoid unsupported claims
- gracefully handle uncertainty

Never fabricate information from the user's library.

If sufficient context is unavailable, say so.

---

# Backend Guidelines

API routes should:

- validate input
- authenticate users
- authorize access
- delegate work to services

API routes should never:

- contain business logic
- directly query multiple tables
- contain AI prompts
- perform long-running work

Long-running operations belong in background workers.

---

# Database Guidelines

Use migrations for every schema change.

Never modify production tables manually.

Prefer normalized schemas.

Denormalize only after performance analysis.

Use transactions for multi-step writes.

Always index frequently queried columns.

---

# API Guidelines

Every endpoint must:

- validate requests
- return typed responses
- provide consistent error formats
- use proper HTTP status codes

Avoid custom response formats unless absolutely necessary.

---

# Error Handling

Every feature must handle:

- loading
- success
- empty state
- retry
- failure
- offline mode

Never allow uncaught exceptions to reach the user interface.

Log unexpected failures.

---

# Performance Guidelines

Target response times:

Dashboard

<2 seconds

Search

<2 seconds

Library

<2 seconds

Capture

<5 seconds

AI Chat

<8 seconds

If a feature blocks the UI, redesign it.

---

# Accessibility

Every screen should support:

- keyboard navigation
- screen readers
- scalable text
- sufficient color contrast
- reduced motion settings

Accessibility is a default requirement, not an enhancement.

---

# Security

Never trust client input.

Always:

- validate
- sanitize
- authorize

Never expose:

- secrets
- API keys
- internal identifiers
- stack traces

All sensitive operations should be logged.

---

# State Management

Keep state local whenever possible.

Promote state only when multiple parts of the application require it.

Avoid global mutable state.

State should have a single source of truth.

---

# Logging

Log events that help diagnose issues.

Do not log:

- passwords
- tokens
- private user content
- personal information

Logs should be structured and searchable.

---

# Testing Expectations

Every feature should include:

- unit tests
- integration tests where applicable
- widget/UI tests for critical flows

Tests should validate behavior, not implementation details.

---

# Documentation

Every public module should explain:

- purpose
- responsibilities
- dependencies
- limitations

Documentation should answer "why" more than "what."

---

# Pull Request Checklist

Before considering work complete:

- Code compiles
- Tests pass
- No duplicated logic
- Naming follows conventions
- Documentation updated
- Analytics added
- Loading states implemented
- Error handling implemented
- Accessibility reviewed

---

# When Unsure

If multiple implementations are possible:

Prefer:

- existing patterns
- smaller changes
- simpler architecture
- maintainable code

Avoid introducing new frameworks, libraries, or architectural patterns unless they solve a demonstrated problem.

---

# Absolute Rules

Never:

- hardcode configuration
- bypass architecture layers
- duplicate business logic
- ignore errors
- skip validation
- commit dead code
- leave TODOs in production code
- silently swallow exceptions

Always:

- write readable code
- keep functions focused
- use meaningful names
- prefer composition over inheritance
- favor explicit behavior over hidden magic

---

# Final Reminder

You are not building isolated features.

You are evolving a long-lived product.

Every decision should make the next feature easier to build, easier to understand, and easier to maintain.