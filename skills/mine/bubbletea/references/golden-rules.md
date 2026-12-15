# TUI layout rules

Use the same dimensions for rendering, scrolling, and mouse input.

## Rule #1: Always Account for Borders

Calculate the available space in terminal cells. Measure the actual title, status bar, and panel frame.
Include each border, margin, and padding exactly once.
The example below uses three title rows, one status row, and two border rows without vertical padding.

### Visual Layout

```
┌─────────────────────────────────┐  ← Title Bar (3 lines)
│  App Title                      │
│  Subtitle/Info                  │
├─────────────────────────────────┤  ─┐
│ ┌─────────────┬───────────────┐ │   │
│ │             │               │ │   │
│ │   Left      │     Right     │ │   │ Content Height
│ │   Panel     │     Panel     │ │   │ (minus borders)
│ │             │               │ │   │
│ └─────────────┴───────────────┘ │   │
├─────────────────────────────────┤  ─┘
│ Status Bar: Help text here      │  ← Status Bar (1 line)
└─────────────────────────────────┘

Panel borders (┌─┐ └─┘) = 2 lines total (top + bottom)
```

### Available content size

Pass the panel's outer allocation after reserving space for the title, status bar, adjacent panels, and gaps.

```go
func contentSize(width, height, frameWidth, frameHeight int) (int, int) {
    width -= frameWidth
    height -= frameHeight
    if width < 0 {
        width = 0
    }
    if height < 0 {
        height = 0
    }
    return width, height
}
```

If the frame itself exceeds the allocation, switch to a compact layout or omit the panel.

### Height Calculation Example

```
Total Terminal Height: 25
- Title Bar:           -3
- Status Bar:          -1
- Panel Borders:       -2
─────────────────────────
Content Height:        19 ✓
```

## Rule #2: Fit text to the available cells

Use the same ANSI-aware width and clipping functions as the renderer.
Byte slices can split UTF-8 characters or escape sequences. A rune count can also differ from the visible cell count.

- For a single-line label, truncate at a grapheme boundary within the available cells. Include the ellipsis in that budget.
- For prose, wrap to the available width before you count rows. Scroll or clip the resulting rows to the available height.
- For zero width or height, omit the content.

For example, a twelve-cell panel with two border cells and two padding cells leaves eight cells for text.
If the terminal renders `東京` in four cells, `東京 2026` needs nine. With a one-cell ellipsis, `東京 20…` fits eight.

### Real-World Example

Without truncation, this subtitle wraps:
```
┌─────────────┐
│Weight: 2 | │
│Size: 80x25 │  ← Wrapped to 2 lines!
└─────────────┘
```

With truncation:
```
┌─────────────┐
│Weight: 2 | …│  ← Truncated, stays 1 line
└─────────────┘
```

## Rule #3: Match Mouse Detection to Layout

**Use X coordinates for horizontal layouts, Y coordinates for vertical layouts.**

### The Problem

If your layout orientation changes (side-by-side vs stacked), but your mouse detection logic doesn't, clicks won't work correctly.

### The Solution

Check layout mode before processing mouse events:

```go
func (m model) handleLeftClick(msg tea.MouseMsg) (tea.Model, tea.Cmd) {
    // ... boundary checks ...

    if m.shouldUseVerticalStack() {
        // Vertical stack mode: use Y coordinates
        topHeight, _ := m.calculateVerticalStackLayout()
        relY := msg.Y - contentStartY

        if relY < topHeight {
            m.focusedPanel = "left"  // Top panel
        } else if relY > topHeight {
            m.focusedPanel = "right" // Bottom panel
        }
    } else {
        // Side-by-side mode: use X coordinates
        leftWidth, _ := m.calculateDualPaneLayout()

        if msg.X < leftWidth {
            m.focusedPanel = "left"
        } else if msg.X > leftWidth {
            m.focusedPanel = "right"
        }
    }

    return m, nil
}
```

### Visual Guide

**Horizontal Layout (use X coordinates):**
```
┌────────┬────────┐
│ Left   │ Right  │
│        │        │
└────────┴────────┘
    ↑ msg.X determines which panel
```

**Vertical Layout (use Y coordinates):**
```
┌────────────────┐
│ Top            │  ↑
├────────────────┤  msg.Y determines
│ Bottom         │  which panel
└────────────────┘
```

## Rule #4: Divide flexible space by weight

Reserve fixed controls and gaps first. Use positive weights to divide the remaining cells.
Assign the remainder to the last panel to avoid gaps from integer division.
If the panels cannot fit their minimum widths, change the layout before allocating space.

```go
// Calculate weights based on focus
leftWeight, rightWeight := 1, 1

if m.accordionMode && m.focusedPanel == "left" {
    leftWeight = 2  // Focused panel gets 2x weight
}

// Calculate actual widths from weights
totalWeight := leftWeight + rightWeight
leftWidth := (availableWidth * leftWeight) / totalWeight
rightWidth := availableWidth - leftWidth
```

### Weight Examples

**Equal weights (1:1) = 50/50 split:**
```
Total width: 80
leftWeight: 1, rightWeight: 1
totalWeight: 2

leftWidth = (80 * 1) / 2 = 40
rightWidth = 80 - 40 = 40

┌──────────────────────┬──────────────────────┐
│                      │                      │
│       50%            │       50%            │
│                      │                      │
└──────────────────────┴──────────────────────┘
```

**Focused weight (2:1) = 66/33 split:**
```
Total width: 80
leftWeight: 2, rightWeight: 1
totalWeight: 3

leftWidth = (80 * 2) / 3 = 53
rightWidth = 80 - 53 = 27

┌────────────────────────────────┬─────────────┐
│                                │             │
│           66%                  │    33%      │
│                                │             │
└────────────────────────────────┴─────────────┘
```

### Common Weight Patterns

```go
// Equal split
leftWeight, rightWeight := 1, 1  // 50/50

// Accordion mode (focused panel larger)
if focusedPanel == "left" {
    leftWeight, rightWeight = 2, 1  // 66/33
} else {
    leftWeight, rightWeight = 1, 2  // 33/66
}

// Three panels
mainWeight, leftWeight, rightWeight := 2, 1, 1  // 50/25/25

// Preview mode (main content larger)
contentWeight, previewWeight := 3, 1  // 75/25
```

## Common Pitfalls

### Match content height to the available rows

Check how the installed style accounts for borders and padding.
If you fill the available rows yourself, limit the content to the visible rows before adding blank lines.

```go
// GOOD: Fill content lines to exact height
for len(lines) < innerHeight {
    lines = append(lines, "")
}
panelStyle := lipgloss.NewStyle().Border(border)
// No Height() - let content determine it
```

### ❌ DON'T: Assume layout orientation in mouse handlers

```go
// BAD: Always using X coordinate
if msg.X < leftWidth {
    // This breaks in vertical stack!
}
```

### ✅ DO: Check layout mode first

```go
// GOOD: Different logic per orientation
if m.shouldUseVerticalStack() {
    // Use Y coordinates
} else {
    // Use X coordinates
}
```

## Debugging checklist

- **Overlapping panels.** Check the outer allocation and measured frame. Resize below the frame size.
- **Unequal heights.** Check the row count after wrapping and test styled labels with wide characters.
- **Incorrect clicks.** Compare the pointer position with the displayed panel bounds and gaps after a resize.
- **Unequal splits.** Check that the panel widths and gaps sum to the available width.
