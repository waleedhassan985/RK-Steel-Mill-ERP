# 04_UI_SPEC.md

# User Interface Specification

Project: RK Steel Mill ERP

Version: 1.0

Platform:
- Windows
- macOS
- Linux
- Android (Responsive)
- Web

Framework:
Flutter (Material 3)

---

# IMPORTANT

The UI is **NOT** a redesign project.

The objective is to recreate the existing Excel Macro application as closely as possible while implementing it using modern Flutter widgets and architecture.

The Excel workbook and screenshots are the **primary UI reference**.

Every screen, dialog, color, spacing, layout, workflow, and report should match the legacy application unless there is a technical reason that prevents it.

---

# UI Source of Truth

Priority order:

1. Legacy Excel Workbook
2. Legacy Screenshots
3. Existing Print Layouts
4. Master Specification
5. Business Rules

Never invent layouts.

Never redesign pages.

Never change workflow.

---

# UI Philosophy

The application should immediately feel familiar to existing RK Steel Mill users.

Users who have worked with the Excel software should require almost no retraining.

Modernization should improve:

- Stability
- Performance
- Readability
- Responsiveness
- Accessibility

without changing business workflow.

---

# General Design Principles

Desktop-first ERP.

Compact interface.

High information density.

Minimal clicks.

Fast keyboard navigation.

Professional appearance.

No unnecessary whitespace.

No decorative animations.

No rounded "consumer app" styling.

No card-heavy dashboard layouts.

No mobile-first design.

---

# Excel UI Preservation

The following elements must be preserved as closely as possible:

- Screen organization
- Section grouping
- Form layouts
- Grid layouts
- Button positions
- Navigation hierarchy
- Toolbar order
- Report layouts
- Keyboard workflow
- Field sequence
- Tab order
- Color coding
- Icons (or modern equivalents)
- Dialog structure

Users should recognize every screen.

---

# Color Guidelines

The legacy Excel color palette should be preserved wherever practical.

Extract colors directly from the workbook and screenshots.

Do not replace colors with Material defaults.

Examples:

- Header colors
- Menu colors
- Selected row colors
- Warning colors
- Success colors
- Report highlights
- Grid headers
- Totals
- Status indicators

If exact colors cannot be extracted, match them visually as closely as possible.

Store all colors in:

```
theme/app_colors.dart
```

Never hardcode colors inside widgets.

---

# Typography

Use a clean sans-serif font.

Recommended:

- Inter
- Roboto
- Segoe UI (Windows)

Maintain readability.

Avoid oversized headings.

Prefer compact text.

---

# Layout

Desktop layout.

Minimum supported width:

1366 px

Recommended:

1920 × 1080

Support:

- 125%
- 150%
- 175%
- 200%

Windows scaling.

---

# Navigation

Primary Navigation

Left Sidebar

Contains:

Dashboard

Masters

Transactions

Reports

Documents

Settings

Help

Logout

Icons should closely resemble the Excel application's intent.

---

# Top Toolbar

Must contain:

Company

Current User

Date

Search

Notifications (optional)

Theme Switch (optional)

Settings

Profile

---

# Status Bar

Bottom of screen.

Display:

Current Company

Financial Year

Logged-in User

Connection Status

Database Status

Current Time

Version

---

# Dashboard

The dashboard should visually resemble the Excel home screen.

Preserve:

- Button placement
- Categories
- Quick access
- Shortcuts

Replace Excel buttons with Flutter Material buttons while maintaining layout.

---

# Forms

All forms must be consistent.

Each form contains:

Toolbar

↓

Search

↓

Entry Section

↓

Grid

↓

Status

---

# Form Toolbar

Typical buttons:

New

Save

Update

Delete

Cancel

Print

Export

Refresh

Close

Button order must match the Excel application wherever possible.

---

# Data Entry

Labels aligned.

Compact spacing.

Logical grouping.

Tab order identical to Excel.

Required fields marked.

Numeric fields right aligned.

Text fields left aligned.

Dates use date picker.

---

# Tables (Data Grids)

Use a professional desktop data grid.

Required features:

- Sorting
- Filtering
- Column resizing
- Column reordering
- Frozen columns
- Sticky headers
- Row selection
- Multi-select
- Keyboard navigation
- Pagination (where needed)

Grid appearance should closely resemble Excel.

---

# Dialogs

Dialogs should match Excel workflow.

Examples:

Add Customer

Edit Steel

Delete Confirmation

Voucher Entry

Invoice Preview

Settings

Reports

Dialogs must:

- Open centered
- Be resizable where appropriate
- Preserve field order

---

# Buttons

Buttons should preserve Excel naming.

Examples:

Save

Update

Delete

Search

Close

Print

Preview

Export

Import

Avoid changing terminology.

---

# Icons

Use Material Icons or Fluent Icons.

Select icons that match the original Excel intent.

Do not introduce unrelated iconography.

---

# Search

Every list screen must support:

Instant search.

Multiple filters.

Advanced search.

Keyboard shortcut:

Ctrl + F

---

# Keyboard Shortcuts

Support desktop users.

Minimum shortcuts:

Ctrl + N → New

Ctrl + S → Save

Ctrl + P → Print

Ctrl + F → Search

Ctrl + E → Export

Ctrl + R → Refresh

Esc → Close

Enter → Next Field

Delete → Delete Record

F1 → Help

F5 → Refresh

---

# Validation

Show inline validation.

Highlight invalid fields.

Use dialogs only for critical errors.

Messages must be concise.

---

# Notifications

Success:

Green

Warning:

Amber

Error:

Red

Information:

Blue

Position:

Top-right snackbar or toast.

---

# Reports

Reports should preserve:

- Header
- Footer
- Totals
- Alignment
- Fonts
- Borders
- Column order
- Company logo placement
- Print margins

Output should closely match the Excel print preview.

---

# Responsive Behavior

Desktop remains the primary target.

Tablet:

Adaptive layout.

Mobile:

Functional but simplified.

Web:

Desktop layout.

---

# Accessibility

Support:

Keyboard-only operation.

High contrast mode.

Scalable fonts.

Screen readers where possible.

Visible focus indicators.

---

# Theme

Provide:

Light Theme (default)

Dark Theme (optional)

The light theme should replicate the legacy Excel application's appearance.

---

# Screen Specifications

Every screen must document:

- Purpose
- Screenshot Reference
- Navigation Path
- Fields
- Buttons
- Keyboard Shortcuts
- Validation Rules
- API Endpoints
- Database Tables
- Permissions
- Business Rules
- Report Links

---

# Screenshot Mapping

Each screen should reference the corresponding legacy screenshot.

Example:

Screen:
Steel Management

Legacy Screenshot:
IMG_001

Workbook Sheet:
Steel

Primary Table:
steel_items

API:
GET /steel

---

# UI Assets

Extract and reuse where possible:

- Logos
- Icons
- Report headers
- Color palette

Do not recreate assets unnecessarily.

---

# Consistency Rules

Every screen must:

- Use the same spacing.
- Use the same typography.
- Use the same button styles.
- Use the same grid style.
- Use the same dialog style.
- Use the same validation behavior.

---

# Acceptance Criteria

The UI implementation is considered complete when:

- Existing users recognize every screen.
- Workflows match the Excel application.
- Colors closely match the original.
- Reports visually match existing printouts.
- Navigation is intuitive for existing staff.
- Keyboard operation is fully supported.
- Performance is significantly better than Excel.

---

# AI Implementation Rules

When implementing the UI:

1. Always compare with the legacy screenshots.
2. Preserve the original layout before improving aesthetics.
3. Do not merge or split screens unless documented.
4. Do not rename buttons or menus.
5. Maintain the same field order.
6. Preserve report formatting.
7. Use reusable Flutter widgets for consistency.
8. Place all colors, typography, and spacing in a centralized theme.
9. If a screenshot and the workbook differ, prefer the workbook unless explicitly instructed otherwise.
10. If any UI element is unclear, create a TODO entry and continue with unaffected components.

End of UI Specification.