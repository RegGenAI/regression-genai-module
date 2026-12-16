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
# number a link that opens the HTML deck at that slide, in the one tab named
# "slides" that every slide link on the site reuses. `slides` is an item's
# slides: field, {theory: [...], practice: [...]}.
slide_links <- function(slides) {
  decks <- c(theory = "theory and practice", practice = "in practice")
  decks_html <- c(theory = "slides/regression-theory-and-practice.html",
                  practice = "slides/regression-in-practice.html")
  parts <- vapply(names(decks), function(d) {
    n <- unlist(slides[[d]])
    if (!length(n)) return(NA_character_)
    # Slide n is at #/n in the revealjs deck (#/0 is the title slide), as in
    # the PDF, where it is page n + 1
    links <- sprintf("[%d](%s#/%d){target=\"slides\"}", n, decks_html[[d]], n)
    sprintf("%s deck, slide%s %s", decks[[d]], if (length(n) > 1) "s" else "",
            paste(links, collapse = ", "))
  }, "")
  paste(na.omit(parts), collapse = "; ")
}
