// In-Season Workout Plan Renderer
// Compile: typst compile in_season_plan.typ --input data=in_season_plan.toml

// Page Setup
#set page(
  width: 8.5in,
  height: 11in,
  margin: (top: 0.5in, bottom: 0.5in, left: 0.65in, right: 0.65in),
)
#set text(size: 11pt, font: "New Computer Modern")
#set heading(numbering: none)
#set par(justify: true, leading: 0.65em)

// Load TOML Data
#let data_path = sys.inputs.at("data", default: "in_season_plan.toml")
#let data = toml(data_path)
#let title = data.at("title")
#let days = data.at("days")

// Build Exercise Lookup Dictionary
#let exercises = (:)
#for ex in data.at("exercises") {
  exercises.insert(ex.at("id"), ex)
}

// Helper Functions
#let cell_stack(lines) = stack(spacing: 0.15em, ..lines.map(x => [#x]))

#let derive_focus(day_exercises) = {
  if day_exercises.len() == 0 { return ("Rest",) }
  
  let categories = ()
  for ex_ref in day_exercises {
    let category = exercises.at(ex_ref.at("id")).at("category")
    if not categories.contains(category) { categories.push(category) }
  }
  categories.map(c => upper(c.first()) + c.slice(1))
}

#let format_exercise(ex_ref) = {
  let ex = exercises.at(ex_ref.at("id"))
  let name = ex.at("name")
  let sets = ex_ref.at("sets", default: ex.at("sets", default: none))
  let reps = ex_ref.at("reps", default: ex.at("reps", default: none))
  let rm = ex_ref.at("rm_percent", default: ex.at("rm_percent"))
  
  let ex_line = if sets != none and reps != none {
    name + " - " + str(sets) + "x" + str(reps)
  } else { name }
  
  (ex_line, rm)
}

// Document Title
#align(center)[
  #text(size: 22pt, weight: "bold", fill: rgb("#1a1a1a"))[#title]
  #v(0.1em)
  #line(length: 60%, stroke: (paint: rgb("#666666"), thickness: 1pt))
]
#v(0.6em)

// Weekly Schedule Table
#let stroke_normal = (paint: rgb("#cccccc"), thickness: 0.7pt)
#let stroke_day = (paint: rgb("#555555"), thickness: 2pt)
#let header_fill = rgb("#2c3e50")
#let row_fill_odd = rgb("#f9f9f9")

#let table_rows = ()
#let row_counter = 0

#for d in days {
  let day = d.at("day")
  let day_note = d.at("day_note", default: none)
  let day_exercises = d.at("exercises", default: ())
  
  let day_cell = if day_note == none { [#day] } else {
    cell_stack((day, text(size: 9pt, fill: rgb("#666666"))[#day_note]))
  }
  
  let focus_cell = cell_stack(derive_focus(day_exercises))
  let row_fill = if calc.rem(row_counter, 2) == 0 { white } else { row_fill_odd }
  
  if day_exercises.len() == 0 {
    table_rows.push(table.cell(fill: row_fill, stroke: (bottom: stroke_day))[#day_cell])
    table_rows.push(table.cell(fill: row_fill, stroke: (bottom: stroke_day))[#focus_cell])
    table_rows.push(table.cell(fill: row_fill, stroke: (right: none, bottom: stroke_day))[])
    table_rows.push(table.cell(fill: row_fill, stroke: (left: none, bottom: stroke_day))[])
    row_counter += 1
  } else {
    for (ex_idx, ex_ref) in day_exercises.enumerate() {
      let is_last = ex_idx == day_exercises.len() - 1
      let (ex_line, rm) = format_exercise(ex_ref)
      let rm_display = if rm == "" { [-] } else { [#rm] }
      
      if ex_idx == 0 {
        let day_stroke = if is_last { (bottom: stroke_day) } else { (:) }
        table_rows.push(table.cell(fill: row_fill, rowspan: day_exercises.len(), stroke: day_stroke)[#day_cell])
        table_rows.push(table.cell(fill: row_fill, rowspan: day_exercises.len(), stroke: day_stroke)[#focus_cell])
      }
      
      let ex_stroke = if is_last { (right: none, bottom: stroke_day) } else { (right: none) }
      let rm_stroke = if is_last { (left: none, bottom: stroke_day) } else { (left: none) }
      
      table_rows.push(table.cell(fill: row_fill, stroke: ex_stroke)[#ex_line])
      table_rows.push(table.cell(fill: row_fill, stroke: rm_stroke)[#rm_display])
      row_counter += 1
    }
  }
}

#table(
  columns: (16%, 20%, 46%, 18%),
  stroke: stroke_normal,
  inset: (x: 7pt, y: 4pt),
  align: (left, left, left, center),
  table.cell(fill: header_fill)[#text(fill: white)[#strong[Day]]],
  table.cell(fill: header_fill)[#text(fill: white)[#strong[Focus]]],
  table.cell(fill: header_fill, stroke: (right: none))[#text(fill: white)[#strong[Exercise - Sets × Reps]]],
  table.cell(fill: header_fill, stroke: (left: none))[#text(fill: white)[#strong[1RM %]]],
  ..table_rows,
)

// Training Notes
#v(0.8em)
#text(size: 12pt, weight: "bold", fill: rgb("#2c3e50"))[Training Notes]
#v(0.3em)

#block(fill: rgb("#f5f5f5"), inset: 8pt, radius: 4pt, width: 100%)[
  #set text(size: 9pt)
  #set list(marker: [•], spacing: 0.4em, tight: true)
  #list(
    [Attempt to add 2.5lb each week to upper body, 5lb each week to lower body. We're in season and this is a marathon, not a sprint],
    [Use match weeks for de-loading and focus on conditioning, if lifting drop load to 50% of match week. We've enough for them for that to work],
    [Norwegian 4x4 - warm up for 5-10 minutes, then 4 minutes at max sustainable pace, followed by 3 minutes walk or light jog. Repeat 4 times.],
    [Regress Nordic Curls using bands first, and reducing incline second],
    [If need to cut a workout short due to time availability prioritize the conditioning, then the sprinting, then the power, then the strength],
    [Drop sets, but keep reps, if feeling beat up and needing more recovery],
  )
]
