# Run the webR page and the Claude API together on this computer for testing.
# Run from this folder after rendering the site (quarto render):
#   Rscript local_test.R   (or source it in RStudio)
# Then open http://127.0.0.1:8000/ (the landing page; the lesson is
# /tutor.html and /self_guided.html). Press Ctrl+C (or Esc in RStudio) to stop.
#
# The pages send requests to /api/ (CLAUDE_API_URL in _chat.qmd, API in
# warmup.qmd and mistakes.qmd), so the API is mounted at that path. If you
# change it there, change API_PATH to match.

API_PATH <- "/api"

# Ask for the key without showing it, so it isn't saved in a file, your R
# history or the terminal. RStudio shows a password box; Rscript in a terminal
# can't, so there the key is typed (or pasted) with echo turned off.
read_key <- function() {
  if (interactive()) {
    return(askpass::askpass("Anthropic API key"))
  }
  cat("Anthropic API key (hidden as you paste it, then press Enter): ")
  system("stty -echo")
  on.exit({ system("stty echo"); cat("\n") })
  readLines(file("stdin"), n = 1)
}

if (!file.exists("_site/index.html")) stop("Render the website first: quarto render")

if (!nzchar(Sys.getenv("ANTHROPIC_API_KEY"))) {
  key <- read_key()
  if (length(key) != 1 || !nzchar(trimws(key))) stop("No API key entered.")
  Sys.setenv(ANTHROPIC_API_KEY = trimws(key))
  rm(key)
}

plumber::pr() |>
  plumber::pr_mount(API_PATH, plumber::pr("api/plumber.R")) |>
  plumber::pr_static("/", "_site") |>
  plumber::pr_run(host = "127.0.0.1", port = 8000, docs = FALSE)
