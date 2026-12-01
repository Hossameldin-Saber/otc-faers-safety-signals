# FAERS OTC project - step 6b: expert and non-expert visuals
library(ggplot2)
S <- "/downloads/faers/step5"
nice <- c(ACETAMINOPHEN="Acetaminophen", IBUPROFEN="Ibuprofen", ASPIRIN="Aspirin",
  NAPROXEN="Naproxen", DIPHENHYDRAMINE="Diphenhydramine", OMEPRAZOLE="Omeprazole",
  CETIRIZINE="Cetirizine", LORATADINE="Loratadine", FAMOTIDINE="Famotidine",
  DEXTROMETHORPHAN="Dextromethorphan")

# --- 1. Volcano plot (expert) ---
v <- read.csv(file.path(S, "volcano_data.csv"), stringsAsFactors = FALSE)
v$p <- pchisq(v$chi2, df = 1, lower.tail = FALSE)
v$logp <- -log10(v$p)
v$logp[v$logp > 320] <- 320  # cap display of extreme p-values
v$drug <- nice[v$ingredient]
p1 <- ggplot(v, aes(x = log2(ror), y = logp)) +
  geom_vline(xintercept = 0, linetype = "dashed", color = "grey50") +
  geom_point(alpha = 0.45, size = 1.4, color = "#1a6e9e") +
  facet_wrap(~ drug, ncol = 5) +
  labs(title = "Volcano plot: disproportionality vs statistical strength, all drug-event pairs",
       subtitle = "Each point is one drug-event pair (10,913 total, a >= 3). x: log2 ROR. y: -log10 p-value (chi-square, capped at 320).",
       x = "log2(ROR)", y = "-log10(p-value)") +
  theme_minimal(base_size = 11) + theme(plot.title = element_text(face = "bold"))
ggsave(file.path(S, "volcano.png"), p1, width = 13, height = 6.5, dpi = 150)

# --- 2. Heatmap drug x top clinical events (expert) ---
h <- read.csv(file.path(S, "heatmap_data.csv"), stringsAsFactors = FALSE)
h$drug <- factor(nice[h$ingredient], levels = nice)
h$log2ror <- ifelse(h$ror == "" , NA, log2(as.numeric(h$ror)))
p2 <- ggplot(h, aes(x = drug, y = pt, fill = log2ror)) +
  geom_tile(color = "white") +
  scale_fill_gradient2(low = "#2c7fb8", mid = "grey95", high = "#d7301f", midpoint = 0,
    na.value = "white", name = "log2(ROR)") +
  labs(title = "Signal strength heatmap: 10 drugs x 20 most-reported clinical events",
       subtitle = "Red = reported more than background, blue = less, white = no qualifying pair (a < 3).",
       x = NULL, y = NULL) +
  theme_minimal(base_size = 11) +
  theme(axis.text.x = element_text(angle = 35, hjust = 1), plot.title = element_text(face = "bold"))
ggsave(file.path(S, "heatmap.png"), p2, width = 10, height = 8, dpi = 150)

# --- 3. Sensitivity comparison (expert) ---
s <- read.csv(file.path(S, "sensitivity_data.csv"), stringsAsFactors = FALSE)
s <- s[s$pt != "Drug dependence" & s$pt != "Dependence" | TRUE, ]
dl <- data.frame(
  pt = rep(s$pt, 2),
  analysis = rep(c("All cases", "Excluding opioid combinations"), each = nrow(s)),
  ror = c(as.numeric(s$ror_main), as.numeric(s$ror_sens)),
  lo = c(as.numeric(s$lo_main), as.numeric(s$lo_sens)),
  hi = c(as.numeric(s$hi_main), as.numeric(s$hi_sens)))
dl$pt <- factor(dl$pt, levels = s$pt[order(as.numeric(s$ror_main))])
p3 <- ggplot(dl, aes(x = ror, y = pt, color = analysis)) +
  geom_vline(xintercept = 1, linetype = "dashed", color = "grey50") +
  geom_errorbarh(aes(xmin = lo, xmax = hi), height = 0.2, position = position_dodge(0.5)) +
  geom_point(size = 2.4, position = position_dodge(0.5)) +
  scale_x_log10(breaks = c(1, 2, 5, 10, 25, 50, 100, 250, 570)) +
  scale_color_manual(values = c("All cases" = "#d7301f", "Excluding opioid combinations" = "#1a6e9e")) +
  labs(title = "Acetaminophen sensitivity analysis: removing opioid combination products",
       subtitle = "ROR with 95% CI, log scale. The dependence signal collapses (572 to 2.9); liver and overdose signals remain.",
       x = "Reporting Odds Ratio (log scale)", y = NULL, color = NULL) +
  theme_minimal(base_size = 11) + theme(plot.title = element_text(face = "bold"), legend.position = "top")
ggsave(file.path(S, "sensitivity.png"), p3, width = 10, height = 5.5, dpi = 150)

# --- 4. Signal-by-year trend (expert) ---
t <- read.csv(file.path(S, "trend_data.csv"), stringsAsFactors = FALSE)
t$drug <- nice[t$ingredient]
p4 <- ggplot(t, aes(x = year, y = share_per_1000, group = 1)) +
  geom_line(color = "#1a6e9e") + geom_point(color = "#1a6e9e", size = 1.6) +
  facet_wrap(~ drug, ncol = 5, scales = "free_y") +
  labs(title = "Primary-suspect reports per 1,000 cases, by year",
       subtitle = "Share of all deduplicated FAERS cases naming the ingredient as primary suspect. 2026 = first 3 quarters.",
       x = NULL, y = "reports per 1,000 cases") +
  theme_minimal(base_size = 10) + theme(plot.title = element_text(face = "bold"))
ggsave(file.path(S, "trends.png"), p4, width = 13, height = 6, dpi = 150)
