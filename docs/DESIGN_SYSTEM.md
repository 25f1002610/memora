# Recall Design Guide

Version: 1.0

This document defines the visual identity of Recall.

Every screen, component, animation, and interaction should follow these guidelines.

The goal is to create a product that feels calm, intelligent, and trustworthy.

---

# Design Philosophy

Recall is not a social media app.

Recall is not a dashboard full of charts.

Recall is a personal knowledge workspace.

The interface should disappear behind the user's work.

Every design decision should reduce cognitive load.

When in doubt, simplify.

---

# Brand Personality

Recall should feel

- Intelligent
- Calm
- Professional
- Minimal
- Modern
- Fast
- Helpful
- Trustworthy

Avoid designs that feel

- Gamified
- Noisy
- Playful
- Overly colorful
- Corporate
- Generic SaaS
- Cluttered

---

# Design Inspiration

The visual quality should be comparable to

- Linear
- Notion
- Raycast
- Arc Browser
- Perplexity
- Apple Human Interface Guidelines
- Vercel Dashboard
- GitHub

Take inspiration.

Do not copy.

---

# Overall Style

Use

- generous whitespace
- clear hierarchy
- subtle animations
- rounded corners
- clean typography
- meaningful icons
- soft shadows
- modern spacing

Avoid

- gradients everywhere
- glassmorphism abuse
- excessive shadows
- neon colors
- flashy animations
- cluttered cards

---

# Color Philosophy

Use semantic colors instead of hardcoded values.

Primary

Used for

- primary actions
- links
- active navigation
- focus

Secondary

Used for

- supporting actions

Surface

Cards

Dialogs

Menus

Background

Main application background.

Success

Completed operations.

Warning

Important information.

Error

Failures.

Info

Helpful information.

Border

Subtle separators.

Text Primary

Main content.

Text Secondary

Supporting content.

Disabled

Inactive UI.

Never hardcode colors inside components.

---

# Dark Mode

Dark mode is first-class.

Every screen must look equally polished in

- Light Theme
- Dark Theme

Do not simply invert colors.

Adjust contrast carefully.

---

# Typography

Hierarchy

Display

Large landing headers.

Heading

Page titles.

Subheading

Section headers.

Body

Normal reading.

Caption

Metadata.

Label

Buttons

Inputs

Badges

Use typography to create hierarchy.

Never rely only on color.

---

# Spacing

Use an 8-point grid.

Allowed spacing values

4

8

16

24

32

40

48

64

96

Avoid arbitrary spacing.

---

# Border Radius

Small

Inputs

Buttons

Medium

Cards

Large

Dialogs

Sheets

Extra Large

Special containers

Maintain consistency throughout the application.

---

# Shadows

Use shadows sparingly.

Prefer

Whitespace

Contrast

Borders

before adding elevation.

Maximum elevation levels

Flat

Raised

Modal

---

# Icons

Use one icon library across the application.

Icons should

- clarify actions
- improve scanning
- remain simple

Avoid decorative icons.

---

# Buttons

Supported variants

Primary

Secondary

Outlined

Text

Danger

Icon

Loading

Disabled

Rules

One primary button per section.

Avoid multiple competing primary buttons.

Loading buttons should not resize.

---

# Inputs

Every input should support

- label
- placeholder
- helper text
- validation
- loading
- disabled
- success
- error

Validation should occur early.

Explain errors clearly.

---

# Cards

Cards are the primary information container.

Card types

Resource

Project

Collection

Recommendation

Analytics

Cards should always include

consistent padding

consistent spacing

consistent typography

consistent hover behavior

---

# Lists

Support

Compact

Comfortable

Detailed

Keep layouts predictable.

---

# Tables

Tables should support

Sorting

Filtering

Pagination

Bulk Actions

Selection

Responsive layouts

---

# Navigation

Primary navigation should remain stable.

Users should always know

Where they are

Where they came from

Where they can go

Avoid deep nesting.

---

# Search Experience

Search should feel instant.

Features

Debounced search

Keyboard shortcut

Suggestions

Recent searches

Clear action

Highlighted matches

Semantic results

Search should become the fastest way to access knowledge.

---

# Empty States

Every empty state should contain

Title

Description

Primary Action

Optional Illustration

Example

"No resources yet."

Capture your first resource to begin building your knowledge library.

Avoid dead ends.

---

# Loading States

Never show blank pages.

Use

Skeleton loaders

Progress indicators

Placeholder cards

Streaming responses

Long operations should communicate progress.

---

# Error States

Every error should provide

Clear explanation

Retry action

Recovery guidance

Avoid technical language.

---

# Dialogs

Use dialogs only for

Deletion

Permissions

Critical confirmation

Avoid dialog chains.

---

# Bottom Sheets

Use for

Quick actions

Filters

Sorting

Selection

Avoid replacing full pages unnecessarily.

---

# Animations

Purpose

Explain change.

Not decoration.

Animation duration

150–300ms

Examples

Page transitions

Expand

Collapse

Hover

Selection

Loading

Avoid excessive motion.

---

# Feedback

Every interaction should provide feedback.

Examples

Toast

Snackbar

Loading

Success

Error

Progress

Users should never wonder whether something happened.

---

# Accessibility

Support

Screen readers

Keyboard navigation

High contrast

Reduced motion

Dynamic text

Large touch targets

Accessibility is required.

---

# Responsive Design

Support

Mobile

Tablet

Desktop

Web

Layouts should adapt naturally.

Avoid simply stretching components.

---

# AI Components

Reusable AI UI

AI Summary

Citation Card

Confidence Badge

Suggested Questions

Recommendation Card

Streaming Response

Related Resources

These components should remain visually consistent.

---

# Resource Card

Every resource card displays

Resource Type

Title

Summary

Tags

Estimated Reading Time

Last Updated

Favorite

Optional

Project

Collection

AI Confidence

Do not create multiple visual styles for the same resource.

---

# Project Card

Display

Project Name

Progress

Recent Activity

Resources

Tasks

Status

Quick Actions

Projects should always expose their current state.

---

# Dashboard

Dashboard should answer

What should I work on?

What changed?

What have I learned?

What needs attention?

Avoid overwhelming users.

---

# AI Experience

AI should feel integrated.

Never interrupt users unnecessarily.

Always show

Sources

Confidence

Related Resources

Allow users to inspect AI reasoning through citations rather than opaque explanations.

---

# Motion Philosophy

Motion should

Guide

Confirm

Explain

Never distract.

---

# Microinteractions

Examples

Button hover

Card hover

Drag feedback

Selection

Bookmark animation

Upload progress

Keep interactions subtle.

---

# Definition of Good Design

A good Recall interface allows users to focus entirely on learning and thinking.

Users should immediately understand

- what they are looking at
- what they can do
- what matters most
- what to do next

The interface should feel predictable, polished, and effortless.

---

# Golden Rule

If a design decision adds visual complexity without improving clarity, remove it.

Every pixel should have a purpose.