suppressPackageStartupMessages({
  library(dplyr)
  library(ggplot2)
  library(scales)
})

dir.create("output", recursive = TRUE, showWarnings = FALSE)

analysis_data <- readRDS("data/generated/word_counts_clean.rds")

raw_data <- read.csv("data/external/10k_word_counts.csv") %>%
  mutate(
    download_success = as.logical(download_success),
    filing_date = as.Date(filing_date),
    filing_year = as.integer(format(filing_date, "%Y"))
  )

# Restrict to stable filing-year window used for the figure.
figure_data <- analysis_data %>%
  filter(filing_year >= 2000, filing_year <= 2025)

# Sample selection table
sample_selection_table <- data.frame(
  Step = c(
    "Raw 10-K filings in provided dataset",
    "Successful downloads",
    "Clean filing-level observations",
    "Less: observations outside 2000–2025 figure window",
    "Final figure sample"
  ),
  Observations = c(
    nrow(raw_data),
    sum(raw_data$download_success == TRUE, na.rm = TRUE),
    nrow(analysis_data),
    -(nrow(analysis_data) - nrow(figure_data)),
    nrow(figure_data)
  )
)

sample_selection_table$Observations <- comma(sample_selection_table$Observations)

# Descriptive table
descriptive_table <- data.frame(
  Statistic = c(
    "Number of filings",
    "First filing year",
    "Last filing year",
    "Mean word count",
    "Median word count"
  ),
  Value = c(
    comma(nrow(figure_data)),
    min(figure_data$filing_year),
    max(figure_data$filing_year),
    comma(round(mean(figure_data$word_count, na.rm = TRUE))),
    comma(round(median(figure_data$word_count, na.rm = TRUE)))
  )
)

# Yearly descriptive statistics
yearly_word_counts <- figure_data %>%
  group_by(filing_year) %>%
  summarise(
    filings = n(),
    mean_word_count = mean(word_count, na.rm = TRUE),
    median_word_count = median(word_count, na.rm = TRUE),
    p25_word_count = quantile(word_count, 0.25, na.rm = TRUE),
    p75_word_count = quantile(word_count, 0.75, na.rm = TRUE),
    .groups = "drop"
  )

# Replication-style figure with extensions
word_count_figure <- ggplot(yearly_word_counts, aes(x = filing_year)) +
  geom_ribbon(
    aes(ymin = p25_word_count, ymax = p75_word_count),
    alpha = 0.2
  ) +
  geom_line(aes(y = mean_word_count), linewidth = 0.8) +
  geom_line(aes(y = median_word_count), linewidth = 0.8, linetype = "dashed") +
  scale_y_continuous(labels = comma) +
  scale_x_continuous(breaks = seq(2000, 2025, by = 5)) +
  labs(
    x = "Filing year",
    y = "Word count",
    title = "Evolution of 10-K length over time",
    caption = "Solid line: mean. Dashed line: median. Shaded area: interquartile range."
  ) +
  theme_minimal(base_size = 11) +
  theme(
    panel.grid.minor = element_blank(),
    plot.title = element_text(face = "bold")
  )

first_year_index <- which.min(yearly_word_counts$filing_year)
last_year_index <- which.max(yearly_word_counts$filing_year)

highlights <- list(
  figure_sample_size = nrow(figure_data),
  first_year = yearly_word_counts$filing_year[first_year_index],
  last_year = yearly_word_counts$filing_year[last_year_index],
  first_year_mean = round(yearly_word_counts$mean_word_count[first_year_index], 0),
  last_year_mean = round(yearly_word_counts$mean_word_count[last_year_index], 0),
  first_year_median = round(yearly_word_counts$median_word_count[first_year_index], 0),
  last_year_median = round(yearly_word_counts$median_word_count[last_year_index], 0),
  first_year_filings = yearly_word_counts$filings[first_year_index],
  last_year_filings = yearly_word_counts$filings[last_year_index],
  min_yearly_filings = min(yearly_word_counts$filings),
  max_yearly_filings = max(yearly_word_counts$filings),
  interpretation = paste(
    "The figure shows a clear increase in 10-K filing length over time.",
    "The mean and median move in the same broad direction, suggesting that the pattern is not driven only by extreme filings.",
    "The interquartile range further shows that dispersion in filing length also changes over time."
  )
)

results <- list(
  sample_selection_table = sample_selection_table,
  descriptive_table = descriptive_table,
  yearly_word_counts = yearly_word_counts,
  word_count_figure = word_count_figure,
  table_note = paste(
    "The table starts from the provided 10-K word count dataset.",
    "The clean filing-level sample keeps successful downloads with non-missing, positive word counts and valid filing years.",
    "The final figure sample additionally restricts filing years to 2000 through 2025."
  ),
  highlights = highlights
)

saveRDS(results, file = "output/rct-project-template-results.rds")