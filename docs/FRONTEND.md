# FRONTEND.md

# Recall Frontend Architecture

Version: 1.0

This document defines the frontend architecture for Recall.

The frontend should remain lightweight.

Its responsibility is to display information and collect user input.

Business logic belongs in the application layer.

---

# Goals

The frontend should be

- Fast
- Predictable
- Offline-first
- Accessible
- Consistent
- Easy to extend

The UI should never become responsible for business logic.

---

# Technology Stack

Framework

Flutter

Language

Dart

State Management

Riverpod

Navigation

GoRouter

Networking

Dio

Local Storage

Hive (or Isar)

Secure Storage

flutter_secure_storage

Markdown

flutter_markdown

Charts

fl_chart

---

# Architecture

Recall follows Clean Architecture.

```
Presentation

↓

Application

↓

Domain

↓

Infrastructure
```

Each layer has one responsibility.

Never skip layers.

---

# Folder Structure

```
lib/

core/

features/

shared/

services/

routes/

theme/

widgets/

main.dart
```

Feature folders

```
features/

authentication/

dashboard/

capture/

library/

search/

projects/

collections/

ai/

future_me/

settings/
```

Each feature owns its code.

---

# Feature Structure

Example

```
library/

presentation/

application/

domain/

infrastructure/
```

Presentation

- screens
- widgets
- dialogs

Application

- providers
- controllers
- state

Domain

- models
- entities

Infrastructure

- repositories
- api clients

---

# Screen Philosophy

Each screen should answer one question.

Examples

Dashboard

"What should I do today?"

Library

"What do I already know?"

Search

"Where is that resource?"

Projects

"What am I currently working on?"

Future Me

"What should I revisit?"

If a screen tries to answer multiple questions, redesign it.

---

# State Management

Riverpod is the only state management solution.

State should be categorized as

Local State

Widget-only.

Feature State

Single feature.

Global State

Authentication

Theme

Settings

Avoid unnecessary global providers.

---

# Provider Rules

Providers should

- expose state
- call services
- manage loading
- manage errors

Providers should NOT

- perform HTTP requests directly
- build widgets
- manipulate navigation

---

# Navigation

GoRouter handles all navigation.

Every major feature owns its routes.

Example

```
/

dashboard

/library

/library/:id

/search

/projects

/projects/:id

/settings
```

Navigation should be declarative.

Avoid imperative navigation when possible.

---

# UI Components

Shared components belong in

```
shared/widgets/
```

Examples

Button

Input

Card

Avatar

Loading Indicator

Error View

Empty State

Resource Card

Search Bar

Never duplicate reusable widgets.

---

# Design Tokens

Never hardcode values.

Everything comes from the theme.

Examples

Colors

Spacing

Typography

Border Radius

Elevation

Animation Duration

Icons

Use constants.

---

# Screen Layout

Every screen follows the same layout.

```
SafeArea

↓

Scaffold

↓

App Bar

↓

Body

↓

Floating Action Button (optional)
```

Maintain consistency.

---

# Resource Cards

All resources use the same base card.

Variants

- Compact
- Standard
- Detailed

Do not create multiple unrelated resource card implementations.

---

# Loading States

Every asynchronous screen must handle

Loading

Success

Empty

Error

Offline

Never leave blank screens.

---

# Error Handling

Every feature should provide

Retry

Helpful message

Recovery path

Never expose technical errors to users.

---

# Offline Strategy

Available Offline

Library

Notes

Recent Resources

Collections

Settings

Unavailable Offline

AI Chat

Cloud Search

Sync

Show offline indicators where appropriate.

---

# Networking

All API calls go through repositories.

Never call Dio directly from widgets.

```
Widget

↓

Provider

↓

Repository

↓

API Client
```

---

# Forms

Use Flutter Form widgets.

Validation should happen

- client-side
- server-side

Never rely on only one.

---

# Accessibility

Support

- screen readers
- dynamic text
- keyboard navigation
- sufficient contrast
- large touch targets

Minimum touch target

48dp

---

# Animations

Animations should communicate state.

Examples

Loading

Expansion

Success

Transitions

Avoid decorative animations.

Keep duration below

300ms

---

# Search Experience

Search should feel instant.

Implement

- debouncing
- recent searches
- suggestions
- loading indicator

Never block typing.

---

# Performance

Avoid rebuilding large widget trees.

Use

- const widgets
- selectors
- lazy loading
- pagination
- image caching

Profile before optimizing.

---

# Images

Use cached images.

Display placeholders while loading.

Handle failures gracefully.

Never stretch images.

---

# Theme

Support

Light Mode

Dark Mode

Future

Dynamic Themes

Never reference raw colors directly.

---

# Responsive Design

Support

Android

iOS

Web

Desktop

Layouts should adapt instead of scaling.

---

# Code Style

Widgets should remain small.

Prefer

```
ResourceCard

```

instead of

```
ResourceCardWithBookmarkAndMenuAndImageAndFooter
```

Extract reusable pieces.

---

# Naming

Screens

```
LibraryScreen
```

Widgets

```
ResourceCard
```

Providers

```
libraryProvider
```

Repositories

```
LibraryRepository
```

Controllers

```
LibraryController
```

Use descriptive names.

---

# Feature Checklist

Every new feature should include

- Screen
- Widgets
- Provider
- Repository
- API Integration
- Loading State
- Error State
- Empty State
- Tests

---

# Definition of Good UI

The user should never wonder

"What do I do next?"

Every screen should naturally guide the next action.

A feature is successful when it feels obvious without requiring explanation.