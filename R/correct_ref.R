#' Correct and Standardize References in a Word Document
#'
#' This function takes a Word document with references with some missing parts like authors,
#' incomplete title, missing year , missing volume etc
#' and outputs a corrected Word references with all these complete information and added DOIs.
#'
#' @param input_path Path to the input Word (.docx) references  with mising information like authors, page number etc
#' @param output_path Path to save the corrected Word references
#' @param reference_lines Number of lines at the end of the document considered as references
#' @param style Reference style, e.g., "vancouver"
#' @import httr
#' @import jsonlite
#' @import stringr
#' @import officer
#' @importFrom utils tail
#' @importFrom utils tail URLencode
#'
#' @return Writes a corrected Word file to `output_path`
#' @export
#'
#' @examples
#' correct_ref(
#'   input_path = "E:/references.docx",
#'   output_path = "E:/upated_references.docx",
#'   reference_lines = 50,
#'   style = "vancouver"

#' )

correct_ref <- function(input_path,
                        output_path,
                        reference_lines = 50,
                        style = "vancouver") {

  # 1️⃣ Read Word file and get last N reference lines
  doc <- read_docx(input_path)
  doc_text <- docx_summary(doc)$text
  references <- tail(doc_text, reference_lines)
  references <- references[nchar(references) > 30]  # remove very short lines

  # 2️⃣ Function to get DOI from CrossRef
  get_doi <- function(reference) {
    query <- paste0("https://api.crossref.org/works?query=", URLencode(reference))

    response <- tryCatch(GET(query), error = function(e) NULL)
    if (is.null(response) || http_error(response)) return(NA)

    data <- tryCatch(
      fromJSON(content(response, "text", encoding = "UTF-8")),
      error = function(e) NULL
    )

    if (is.null(data) || length(data$message$items) == 0) return(NA)

    data$message$items$DOI[1]
  }

  # 3️⃣ Function to fetch formatted reference from citation.doi.org
  get_citation <- function(doi, style) {
    if (is.na(doi)) return(NA)

    url <- paste0("https://citation.doi.org/format?doi=", doi, "&style=", style)

    res <- tryCatch({
      r <- GET(url)
      if (status_code(r) == 200) content(r, "text", encoding = "UTF-8")
      else NA
    }, error = function(e) NA)

    if (!is.na(res)) res <- str_trim(res)
    res
  }

  # 4️⃣ Process each reference
  updated_references <- vector("character", length(references))

  for (i in seq_along(references)) {

    # Remove any existing numbering like "1. "
    ref <- str_remove(references[i], "^\\d+\\.\\s+")

    # Step 1: CrossRef → DOI
    doi <- get_doi(ref)

    # Step 2: citation.doi.org → formatted reference
    citation <- get_citation(doi, style)

    # Fallback if citation not found
    if (is.na(citation)) {
      citation <- paste0(ref, " Available from: http://dx.doi.org/", doi)
    }

    updated_references[i] <- paste0(i, ". ", citation)
  }

  # 5️⃣ POST-CLEANING (duplicate numbering, [Internet], Available from → DOI)
  updated_references <- updated_references |>

    # Remove duplicate numbering like "2. 1. Author..."
    str_replace("^(\\d+)\\.\\s+\\d+\\.\\s+", "\\1. ") |>

    # Remove [Internet]
    str_remove_all("\\s*\\[Internet\\]") |>

    # Replace "Available from:" with "DOI:"
    str_replace_all(
      "Available from:\\s*(http[s]?://dx\\.doi\\.org/[^\\s]+)",
      "DOI: \\1"
    )

  # 6️⃣ Write cleaned references to Word
  doc_out <- read_docx()
  for (line in updated_references) {
    doc_out <- body_add_par(doc_out, line, style = "Normal")
  }

  print(doc_out, target = output_path)
  message("Updated references saved to: ", output_path)

  # Return updated references
  updated_references
}


