library(ggplot2)
S <- "/downloads/faers/step5"
nice <- c(ACETAMINOPHEN="Acetaminophen", IBUPROFEN="Ibuprofen", ASPIRIN="Aspirin",
  NAPROXEN="Naproxen", DIPHENHYDRAMINE="Diphenhydramine", OMEPRAZOLE="Omeprazole",
  CETIRIZINE="Cetirizine", LORATADINE="Loratadine", FAMOTIDINE="Famotidine",
  DEXTROMETHORPHAN="Dextromethorphan")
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
