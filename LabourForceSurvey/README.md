# Linear Regression with GenAI: Labour Force Survey

Authors: [Prof. Nathan Taback](https://utstat.utoronto.ca/nathan/); Arturo Fuente, MS; Tianyi Pan, PhD\
Department of Statistical Sciences, University of Toronto

We greatly appreciate funding from CARTE – Cognizant Generative AI Training.

A teaching module in which students fit and interpret linear regression models
with real data from Statistics Canada's
[Labour Force Survey](https://doi.org/10.25318/71M0001X-eng) (LFS), with a
large language model (LLM) helping them write R code and guiding them through
the analysis. The lessons run R in the browser with
[webR](https://docs.r-wasm.org/webr/latest/), so students install nothing.

This folder has everything needed to build the website and run it on your own
computer.

## The website

| Page | What it is |
|------|------------|
| Home (`index.qmd`) | What the module is about, and the four steps below |
| Slides (`slides/`) | Two HTML slide decks on the same LFS example: *theory and practice* (19 slides) and *in practice* (13 slides), each with a PDF for printing. Every slide link opens in one tab named "slides" |
| Working with an LLM (`working_with_llm.qmd`) | The kinds of mistakes an LLM makes in a statistical analysis, which decisions are the student's, and how to check its work |
| Warm-up (`warmup.qmd`) | Six questions on the slides. The student answers, gets feedback from the LLM, may ask one follow-up question, revises, then sees a model answer |
| LLM Guided analysis (`tutor.qmd`) | The lesson, with an LLM that guides the student step by step and answers what they ask. The old `self_guided.html` address redirects here |
| Spot the AI's mistake (`mistakes.qmd`) | Eight LLM replies, each with one statistical mistake to find, and an exercise comparing a vague prompt with a specific one |
| Codebook (`codebook.qmd`) | A searchable table of the LFS variables, with Statistics Canada's documentation to download |

## What's here

| Path | What it is |
|------|------------|
| `_quarto.yml` | The website: which pages are built, the navigation bar and footer |
| `*.qmd` | The pages listed above |
| `_lesson.qmd`, `_chat.qmd` | The lesson and the chat panel, included by the lesson page |
| `slides/*.qmd` | The two HTML slide decks, with their shared settings (`_metadata.yml`, `slides.scss`, `_slide_number.html`) and `figures/`. The PDFs beside them are for printing |
| `styles.css` | Site-wide styles |
| `_activity.R`, `_codebook.R`, `_new_tabs.html` | Helpers the pages use when they are built (activity items, the codebook table, opening links in new tabs) |
| `content/` | The warm-up questions (`warmup.yml`) and the "Spot the AI's mistake" examples (`ai_mistakes.yml`). The warm-up's key points and misconceptions are only sent to the LLM, never shown on the page |
| `api/plumber.R` | A small R API that sends chats to the LLM (Anthropic's Claude) and saves answers. It holds the system prompts |
| `api/tutor_material.md` | The course material for the LLM-guided lesson: learning path, check-in questions and notes on the data |
| `api/slide_material.md` | The text of both slide decks, slide by slide, given to the LLM so it can refer to the slides |
| `local_test.R` | Runs the website and the API together on your computer |
| `pub0926.csv` | LFS public use microdata file (PUMF), September 2026 |
| `Documents/` | Statistics Canada's codebook (CSV, used to build the Codebook page, and Excel) and the user guide |
| `_extensions/coatless/webr/` | The [quarto-webr](https://github.com/coatless/quarto-webr) extension |

## Running it on your computer

You need:

- [Quarto](https://quarto.org) 1.4.554 or later;
- R, with the packages `plumber`, `httr2`, `jsonlite`, `yaml`, `openssl`,
  `htmltools`, `knitr`, `rmarkdown` and `askpass`;
- an [Anthropic API key](https://console.anthropic.com/) for the LLM. Calls
  are billed to your account, so set a spending limit there;
- an internet connection (webR and the LLM run online).

Then, from this folder:

1. Build the website into `_site/`:

   ```bash
   quarto render
   ```

2. Start the website and the API:

   ```bash
   Rscript local_test.R
   ```

   It asks for your API key without showing it, so the key isn't saved in a
   file or your history. You can instead set the `ANTHROPIC_API_KEY`
   environment variable before starting.

3. Open <http://127.0.0.1:8000/>. Press Ctrl+C to stop.

The API only answers pages served from the addresses in `ALLOWED_ORIGINS` at
the top of `api/plumber.R` (`http://127.0.0.1:8000` and
`http://localhost:8000`). If you serve the site from another address or port,
add it there. The pages call the API at `/api/`, which `local_test.R`
sets up.

## How the LLM is used

`api/plumber.R` adds a system prompt to each request, so students can't change
it. The prompts are:

- **LLM-guided** (`tutor` in the code): an instructor who takes the student
  through the learning path in `api/tutor_material.md`, gives hints before
  answers, asks check-in questions, and refers to the slides.
- **Independent** (`student` in the code): answers what the student asks,
  using the facts about the data and the slides, without taking the lead. No
  page uses it since the Independent lesson was removed.
- **Warm-up feedback:** feedback on one answer, using the question's key
  points and misconceptions from `content/warmup.yml`, without giving the
  answer away.
- **Plain** (the vague-prompt exercise): a general assistant that knows
  nothing about the course, so students see what it has to guess.

Every prompt starts with ground rules against prompt injection, and the API
limits message length, chat length and how often the LLM can be called (see
"Basic protection" at the top of `api/plumber.R`). The model is set by `MODEL`
at the top of the file.

The API writes each exchange and saved answer to its console as tagged lines
(`CHATLOG`, `ANSWERLOG`), with a random ID and no names. Turn chat logging off
with `CHAT_LOGGING <- FALSE`, and then remove the notices on the pages that say
chats are saved.

## Changing the content

- **Warm-up questions and mistake examples:** edit the YAML files in
  `content/`, then run `quarto render` again. Restart `local_test.R` after
  changing `warmup.yml`, since the API reads it when it starts.
- **Prompts and course material:** edit `api/plumber.R` or
  `api/tutor_material.md`, then restart `local_test.R`.
- **Slides:** edit the decks in `slides/*.qmd`, then run `quarto render`
  again, and replace the PDFs beside them. Slide *n* is at `#/n` in the HTML
  deck and on page *n* + 1 of the PDF. If slide numbers change, update
  `api/slide_material.md` and the slide links in `content/` too.

## Data

`pub0926.csv` is the LFS public use microdata file: one row per respondent.
A few things worth knowing (the Codebook page has the rest):

- `HRLYEARN` (hourly wages) is in cents: divide by 100 for dollars.
- `TENURE` is months with the current employer.
- `AGE_12` is age in five-year groups, not years.
- `GENDER` is 1 = Men+ and 2 = Women+: Statistics Canada groups non-binary
  people into these two categories.

The data and documentation are from Statistics Canada and are used under the
[Statistics Canada Open Licence](https://www.statcan.gc.ca/en/reference/licence).
