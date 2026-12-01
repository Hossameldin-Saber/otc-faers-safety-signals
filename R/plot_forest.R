# FAERS OTC project - step 6: forest plots of top clinical signals per drug
library(ggplot2)
d <- read.csv("/downloads/faers/step5/forest_data.csv", stringsAsFactors = FALSE)
nice <- c(ACETAMINOPHEN="Acetaminophen (excl. opioid combos)", IBUPROFEN="Ibuprofen",
  ASPIRIN="Aspirin", NAPROXEN="Naproxen", DIPHENHYDRAMINE="Diphenhydramine",
  OMEPRAZOLE="Omeprazole", CETIRIZINE="Cetirizine", LORATADINE="Loratadine",
  FAMOTIDINE="Famotidine", DEXTROMETHORPHAN="Dextromethorphan")
d$drug <- factor(nice[d$ingredient], levels = nice[c("ACETAMINOPHEN","IBUPROFEN","ASPIRIN","NAPROXEN","DIPHENHYDRAMINE","OMEPRAZOLE","CETIRIZINE","LORATADINE","FAMOTIDINE","DEXTROMETHORPHAN")])
d <- d[order(d$drug, d$ror), ]
d$pt <- factor(d$pt, levels = unique(d$pt))
d$label <- paste0(d$pt, "  (n=", d$a, ")")
d$label <- factor(d$label, levels = unique(d$label))
mk <- function(dd, file, title) {
  p <- ggplot(dd, aes(x = ror, y = label)) +
    geom_vline(xintercept = 1, linetype = "dashed", color = "grey50") +
    geom_errorbarh(aes(xmin = ci_lo, xmax = ci_hi), height = 0.25, color = "grey40") +
    geom_point(size = 2.4, color = "#1a6e9e") +
    scale_x_log10(breaks = c(0.5, 1, 2, 5, 10, 25, 50, 100)) +
    facet_wrap(~ drug, ncol = 1, scales = "free_y") +
    labs(title = title,
         subtitle = "FAERS 2021q4-2026q3, primary-suspect, deduplicated. Point = ROR, bar = 95% CI.",
         x = "Reporting Odds Ratio (log scale)", y = NULL,
         caption = "Disproportionality signal, not incidence or risk. CI left of 1 = reported less than background.")
    theme_minimal(base_size = 11) +
    theme(strip.text = element_text(face = "bold", size = 11),
          plot.title = element_text(face = "bold"))
  ggsave(file, p, width = 9, height = 2.1 * length(unique(dd$drug)) + 1.2, dpi = 150, limitsize = FALSE)
}
half <- ceiling(length(levels(d$drug)) / 2)
mk(d[d$drug %in% levels(d$drug)[1:half], ], "/downloads/faers/step5/forest_1.png",
   "OTC safety signals (1 of 2): top clinical events by report count")
mk(d[d$drug %in% levels(d$drug)[(half+1):10], ], "/downloads/faers/step5/forest_2.png",
   "OTC safety signals (2 of 2): top clinical events by report count")
cat("plots written\n")
