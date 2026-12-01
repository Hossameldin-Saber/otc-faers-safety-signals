# FAERS OTC project - step 5: ROR with 95% CI per drug-event pair
# Input: ing_pt.csv (ingredient, pt, a = PS cases with drug+event),
#        pt_totals.csv (pt, n = all deduped cases with event),
#        meta.json (ingredient totals, N = total deduped cases)
library(jsonlite)
meta <- fromJSON("/downloads/faers/meta.json")
N <- meta$total_cases
ing_tot <- unlist(meta$ing_totals)
ip <- read.csv("/downloads/faers/ing_pt.csv", stringsAsFactors = FALSE)
ptt <- read.csv("/downloads/faers/pt_totals.csv", stringsAsFactors = FALSE)
pt_tot <- setNames(ptt$n, ptt$pt)
title_pt <- function(pt) ifelse(pt == toupper(pt),
  paste0(toupper(substr(pt,1,1)), tolower(substr(pt,2,nchar(pt)))), pt)
ADMIN <- toupper(c("drug ineffective","product use in unapproved indication",
 "drug effective for unapproved indication","off label use","extra dose administered",
 "expired product administered","incorrect dose administered",
 "wrong technique in product usage process","inappropriate schedule of product administration",
 "therapy interrupted","therapeutic response unexpected","therapeutic product effect incomplete",
 "labelled drug-drug interaction medication error","product use issue","medication error",
 "intentional product misuse","product administered to patient of inappropriate age",
 "product dose omission issue","underdose","product prescribing issue"))
out <- list()
k <- 0
for (i in seq_len(nrow(ip))) {
  ing <- ip$ingredient[i]; pt <- ip$pt[i]; a <- ip$a[i]
  if (a < 3 || is.na(pt_tot[pt])) next
  b <- ing_tot[[ing]] - a; c <- pt_tot[[pt]] - a; d <- N - a - b - c
  if (b <= 0 || c <= 0 || d <= 0) next
  ror <- (a/b)/(c/d)
  se <- sqrt(1/a + 1/b + 1/c + 1/d)
  k <- k + 1
  out[[k]] <- data.frame(ingredient = ing, pt = title_pt(pt), a = a,
    ror = round(ror,3), ci_lo = round(exp(log(ror)-1.96*se),3),
    ci_hi = round(exp(log(ror)+1.96*se),3),
    class = ifelse(toupper(pt) %in% ADMIN, "admin", "clinical"))
}
res <- do.call(rbind, out)
write.csv(res, "/downloads/faers/step5/ror_r.csv", row.names = FALSE)
cat("R rows:", nrow(res), "\n")
