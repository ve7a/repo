library(tidyverse)
library(lubridate)

dir.create("data/generated", recursive = TRUE, showWarnings = FALSE)

word_counts_raw <- read_csv("data/external/10k_word_counts.csv")

word_counts_clean <- word_counts_raw %>%
  mutate(
    download_success = as.logical(download_success),
    filing_date = ymd(filing_date),
    report_date = ymd(report_date),
    filing_year = year(filing_date),
    report_year = year(report_date)
  ) %>%
  filter(
    download_success == TRUE,
    !is.na(word_count),
    word_count > 0,
    !is.na(report_year)
  )

saveRDS(word_counts_clean, "data/generated/word_counts_clean.rds")