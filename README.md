# In-Season Training Plan Generator

A Typst-based tool for generating professional workout plan PDFs from structured TOML data files.

## Overview

This project separates training program data from presentation logic. Exercise definitions, weekly schedules, and training notes are stored in a TOML file, which is then rendered into a formatted PDF using a Typst template.

## Features

- Exercise library with configurable sets, reps, and RM percentages
- Day-by-day workout scheduling with exercise overrides
- Automatic focus area derivation from exercise categories
- Professional table layout with alternating row colors
- Training notes section for program guidelines

## Structure

- `in_season_plan.toml` - Exercise definitions, weekly schedule, and training notes
- `in_season_plan.typ` - Typst template for rendering the PDF

## Usage

Build the PDF using Podman:

```bash
podman run -it --rm -v ./:/src --init ghcr.io/typst/typst:latest compile src/in_season_plan.typ
```

The generated PDF will be created as `in_season_plan.pdf` in the same directory.

## TOML Structure

### Exercises

Define exercises with unique IDs, names, default sets/reps, RM percentages, and categories:

```toml
[[exercises]]
id = "back_squat"
name = "Back Squat"
sets = 5
reps = 3
rm_percent = "80%"
category = "strength"
```

### Days

Schedule exercises by referencing their IDs. Override default values as needed:

```toml
[[days]]
day = "Monday"
day_note = "(Practice Day)"
exercises = [
  { id = "back_squat" },
  { id = "pull_up", sets = 4, reps = 6 }
]
```

### Notes

Add training guidelines as an array:

```toml
notes = [
  "Add 5lb per week to lower body exercises",
  "Prioritize recovery on match weeks"
]
```

## Customization

Modify the Typst template to adjust:
- Page dimensions and margins
- Table column widths
- Colors and styling
- Font sizes and spacing

## Requirements

- Podman or Docker
- Typst container image
