# Builds a searchable table of the LFS variables from Statistics Canada's
# codebook (Documents/LFS_PUMF_EPA_FGMD_codebook.csv), for the Codebook page
# (codebook.qmd) and the Variables section of the lesson (_lesson.qmd).
# Called from an R chunk with results: asis; returns HTML.
#
# The CSV has one row per variable (Field number, name, English label, who it
# applies to, a note) followed by one row per code (blank Field, the code in
# Variable_Variable, its English label in EnglishLabel_EtiquetteAnglais).

read_codebook <- function(path = "Documents/LFS_PUMF_EPA_FGMD_codebook.csv") {
  raw <- utils::read.csv(path, fileEncoding = "latin1", colClasses = "character",
                         check.names = FALSE, na.strings = character())
  names(raw) <- c("field", "position", "length", "variable", "label", "label_fr",
                  "universe", "universe_fr", "note", "note_fr")[seq_along(raw)]
  starts <- which(nzchar(trimws(raw$field)))
  ends <- c(starts[-1] - 1, nrow(raw))
  lapply(seq_along(starts), function(k) {
    r <- raw[starts[k], ]
    codes <- if (ends[k] > starts[k]) raw[(starts[k] + 1):ends[k], c("variable", "label")] else NULL
    list(
      name = toupper(trimws(r$variable)),
      label = trimws(r$label),
      universe = trimws(r$universe),
      note = trimws(r$note),
      codes = codes
    )
  })
}

# Notes the lesson relies on, shown with the variable in the table
LESSON_NOTES <- c(
  HRLYEARN = "In cents: divide by 100 for dollars. Only recorded for employees.",
  TENURE = "In months; capped at 240 (20 years). Divide by 12 for years.",
  AGE_12 = "Age groups, not years: use factor(AGE_12) in lm().",
  FINALWT = "Survey weight: how many people in the population each respondent represents."
)

codebook_html <- function(id = "codebook", path = "Documents/LFS_PUMF_EPA_FGMD_codebook.csv") {
  esc <- htmltools::htmlEscape
  vars <- read_codebook(path)
  rows <- vapply(vars, function(v) {
    codes <- v$codes
    values <- if (is.null(codes) || !nrow(codes)) {
      ""
    } else if (nrow(codes) == 1 && !nzchar(codes$label)) {
      # A range such as "1-9999999" rather than a list of codes
      sprintf("<code>%s</code>", esc(trimws(codes$variable)))
    } else {
      items <- sprintf("<li><code>%s</code> %s</li>", esc(trimws(codes$variable)), esc(codes$label))
      sprintf("<details><summary>%d codes</summary><ul class=\"codebook-codes\">%s</ul></details>",
              nrow(codes), paste(items, collapse = ""))
    }
    lesson <- LESSON_NOTES[v$name]
    notes <- c(if (!is.na(lesson)) sprintf("<strong>%s</strong>", esc(lesson)),
               if (nzchar(v$note)) esc(v$note))
    sprintf(paste0("<tr><td><code>%s</code></td><td>%s%s</td><td>%s</td><td>%s</td></tr>"),
            esc(v$name), esc(v$label),
            if (length(notes)) paste0("<div class=\"codebook-note\">", paste(notes, collapse = "<br>"), "</div>") else "",
            esc(v$universe), values)
  }, "")
  paste0(
    '<div class="codebook" id="', id, '">',
    '<label class="form-label fw-semibold" for="', id, '-search">Search the variables</label>',
    '<input id="', id, '-search" class="form-control mb-2" type="search" ',
    'placeholder="For example: wage, union, age, province" style="max-width: 28rem">',
    '<p class="codebook-count small text-muted" aria-live="polite"></p>',
    '<div class="table-responsive"><table class="table table-sm codebook-table">',
    '<thead><tr><th>Variable</th><th>What it is</th><th>Who it applies to</th><th>Values</th></tr></thead><tbody>',
    paste(rows, collapse = ""),
    '</tbody></table></div></div>\n',
    '<style>.codebook-note { font-size: .85rem; color: var(--bs-secondary-color, #6c757d); margin-top: .2rem; }',
    ' .codebook-codes { margin: .3rem 0 0; padding-left: 1rem; font-size: .85rem; }',
    ' .codebook-table td { vertical-align: top; }</style>\n',
    '<script>(() => {',
    ' const box = document.getElementById("', id, '");',
    ' const input = box.querySelector("input"); const count = box.querySelector(".codebook-count");',
    ' const rows = [...box.querySelectorAll("tbody tr")];',
    ' const update = () => { const q = input.value.trim().toLowerCase(); let n = 0;',
    '   rows.forEach((r) => { const show = !q || r.textContent.toLowerCase().includes(q); r.hidden = !show; if (show) n++; });',
    '   count.textContent = `${n} of ${rows.length} variables`; };',
    ' input.addEventListener("input", update); update();',
    '})();</script>\n'
  )
}
