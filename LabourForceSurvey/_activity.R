# Helpers for the activity pages (warmup.qmd, mistakes.qmd), which write their
# items from the YAML files in content/ as Markdown.

# "$" starts maths in Quarto's Markdown, so escape it as "\$" except in code
# (fenced blocks and `inline code`), where it stays as it is (dat$wage).
escape_dollars <- function(text) {
  lines <- strsplit(text, "\n", fixed = TRUE)[[1]]
  in_fence <- FALSE
  for (k in seq_along(lines)) {
    if (grepl("^\\s*```", lines[k])) { in_fence <- !in_fence; next }
    if (in_fence) next
    parts <- strsplit(lines[k], "`", fixed = TRUE)[[1]]
    outside <- seq_along(parts) %% 2 == 1
    parts[outside] <- gsub("$", "\\$", parts[outside], fixed = TRUE)
    lines[k] <- paste(parts, collapse = "`")
  }
  paste(lines, collapse = "\n")
}

# "theory and practice deck, slides 1, 3; in practice deck, slide 2", each
# number a link that opens the PDF at that slide. `slides` is an item's
# slides: field, {theory: [...], practice: [...]}.
slide_links <- function(slides) {
  decks <- c(theory = "theory and practice", practice = "in practice")
  pdfs <- c(theory = "slides/regression-theory-and-practice.pdf",
            practice = "slides/regression-in-practice.pdf")
  parts <- vapply(names(decks), function(d) {
    n <- unlist(slides[[d]])
    if (!length(n)) return(NA_character_)
    # Slide n is page n + 1 of the PDF (page 1 is the title page)
    links <- sprintf("[%d](%s#page=%d){target=\"_blank\"}", n, pdfs[[d]], n + 1)
    sprintf("%s deck, slide%s %s", decks[[d]], if (length(n) > 1) "s" else "",
            paste(links, collapse = ", "))
  }, "")
  paste(na.omit(parts), collapse = "; ")
}
