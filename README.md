# correctref

**correctref** is an R package to clean and standardize reference lists in Word documents.  
It automatically completes missing information such as DOI, authors, titles, volume, issue, and pages by querying CrossRef and formats citations via citation.doi.org. It also removes duplicate numbering, `[Internet]` tags, and replaces `"Available from"` with `"DOI:"`. Designed to simplify preparation of references for journal submission.

---

## 🚀 Features

- Reads references from a Word `.docx` file
- Fetches missing DOIs from CrossRef
- Formats citations using **citation.doi.org**
- Removes duplicate numbering (e.g., `2. 1. ...`)
- Cleans unwanted text such as `[Internet]`
- Converts `"Available from: ..."` into `"DOI: ..."`
- Outputs a cleaned Word document and a character vector of formatted references

---

## 📦 Installation

Currently, **correctref** is not on CRAN. You can install it from GitHub using:

```r
# install devtools if not already installed
install.packages("devtools")
# install correctref from GitHub
devtools::install_github("umarhussain-git/correctref-R-package")
```
```r
library(correctref)

# Set input and output file paths
input_file  <- "path/to/your/references.docx"
output_file <- "path/to/cleaned_references.docx"

# Run reference correction
updated_refs <- correct_ref(
  input_path      = input_file,
  output_path     = output_file,
  reference_lines = 50,
  style           = "vancouver"
)

# View the cleaned references
print(updated_refs)
``
**Umar Hussain**

Maintainer


