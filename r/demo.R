packages <- c(
    "dplyr",
    "GGally",
    "ggplot2",
    "ggthemes",
    "ggvis",
    "httr",
    "lubridate",
    "plotly",
    "rio",
    "rmarkdown",
    "shiny",
    "stringr",
    "tidyr",
    "accelerometry",
    "bit",
    "bit64",
    "base64enc",
    "curl",
    "here",
    "progress",
    "R.utils",
    "R.oo",
    "readxl",
    "xml2",
    "xmlparsedata",
    "xtable"
)

for (pkg in packages) {
    install.packages(
        pkg, lib = "C:/Program Files/R/R-4.5.0/library"
    )
}