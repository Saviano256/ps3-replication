# =============================================================================
# Replication, part c): main result
# Almgren, Gallegos, Kramer & Lima, "Monetary Policy and Liquidity Constraints:
# Evidence from the Euro Area" (AEJ: Macroeconomics)
#
# Produces:
#   - tables/main.tex                  regression of peak output response on HtM share
#   - tables/baseline_correlation.csv  rho, t-statistic, p-value, n (Table 1, column 1)
#   - figures/figure2_irfs.pdf         country IRFs of output (Figure 2)
#   - figures/figure5a_peak_vs_htm.pdf scatterplot peak vs. HtM share (Figure 5a)
#
# Run from the repository root:  source("replication_part_c.R")
# Inputs (see README, step 1) must be in data/:
#   IRFs.xlsx, IRFsSumStat.xlsx  (from the authors' pipeline, up to calcSumStat.R)
#   database.xlsx                (authors' dataset, sheet "Characteristics")
# =============================================================================

library(readxl)
library(ggplot2)
library(stargazer)
library(ggrepel)

data_dir <- "data"
dir.create("tables",  showWarnings = FALSE)
dir.create("figures", showWarnings = FALSE)

cat("R version:", R.version.string, "\n")

setwd("C:/R/Problemsets/Problemset 3/Repository")

# ---- 1. Peak responses and HtM shares ---------------------------------------
peaks <- read_excel(file.path(data_dir, "IRFsSumStat.xlsx"), sheet = "Peak")
colnames(peaks)[1] <- "Country"

chars <- read_excel(file.path(data_dir, "database.xlsx"), sheet = "Characteristics")

# Baseline specification: column "Clean" (instrument column M = 4, GDP, p = 3, H = 36)
d <- merge(peaks[, c("Country", "Clean")], chars[, c("Country", "h2m")], by = "Country")
d <- na.omit(d)   # drops the euro-area row and Lithuania (no HFCS data)
colnames(d) <- c("Country", "Peak", "HtM")

if (nrow(d) != 18) warning("Expected 18 countries as in the paper, got ", nrow(d))

# ---- 2. Table 1, column 1: correlation across countries ---------------------
ct <- cor.test(d$Peak, d$HtM)
stats <- data.frame(rho = unname(ct$estimate),
                    t_statistic = unname(ct$statistic),
                    p_value = ct$p.value,
                    n = nrow(d))
print(round(stats, 4))
write.csv(stats, "tables/baseline_correlation.csv", row.names = FALSE)

# ---- 3. Regression behind the fitted line in Figure 5a ----------------------
m <- lm(Peak ~ HtM, data = d)
print(summary(m))
stargazer(m, type = "latex", out = "tables/main.tex",
          float = FALSE, header = FALSE,
          dep.var.labels = "Peak output response",
          covariate.labels = "HtM share",
          omit.stat = c("f", "ser"), no.space = TRUE)

# ---- 4. Figure 5a: peak vs. HtM share ---------------------------------------
if (requireNamespace("countrycode", quietly = TRUE)) {
  d$label <- countrycode::countrycode(d$Country, origin = "country.name",
                                      destination = "iso2c")
} else {
  d$label <- d$Country
}

label_layer <- if (requireNamespace("ggrepel", quietly = TRUE)) {
  ggrepel::geom_text_repel(aes(label = label), size = 4, fontface = "bold")
} else {
  geom_text(aes(label = label), hjust = -0.3, vjust = -0.3, size = 4, fontface = "bold")
}

p5a <- ggplot(d, aes(x = HtM, y = Peak)) +
  geom_point(size = 3, shape = 18) +
  geom_smooth(method = "lm", se = FALSE, color = "midnightblue", linewidth = 1.2) +
  label_layer +
  labs(x = "Share of hand-to-mouth households", y = "Peak output response",
       title = sprintf("rho = %.3f, p-value = %.4f", stats$rho, stats$p_value)) +
  theme_classic(base_size = 14)

ggsave("figures/figure5a_peak_vs_htm.pdf", p5a, width = 7, height = 5)

# ---- 5. Figure 2: country IRFs of output ------------------------------------
irf <- read_excel(file.path(data_dir, "IRFs.xlsx"), sheet = "Clean_mean")
se  <- read_excel(file.path(data_dir, "IRFs.xlsx"), sheet = "Clean_se")

names(irf)[names(irf) == "Euro"] <- "Euro area"
names(se)[names(se) == "Euro"]   <- "Euro area"

H <- 36
long <- do.call(rbind, lapply(names(irf), function(cn) {
  data.frame(Country = cn, Horizon = 1:H, Mean = irf[[cn]][1:H], SE = se[[cn]][1:H])
}))
long$Country <- factor(long$Country, levels = names(irf))

p2 <- ggplot(long, aes(x = Horizon, y = Mean)) +
  geom_ribbon(aes(ymin = Mean - 2 * SE, ymax = Mean + 2 * SE),
              alpha = 0.1, fill = "midnightblue") +
  geom_ribbon(aes(ymin = Mean - SE, ymax = Mean + SE),
              alpha = 0.2, fill = "midnightblue") +
  geom_line(color = "midnightblue", linewidth = 0.8) +
  geom_hline(yintercept = 0, linetype = "dashed") +
  facet_wrap(~Country, ncol = 4) +
  labs(x = "Horizon (months)", y = "Output (%)") +
  theme_classic(base_size = 11) +
  theme(strip.background = element_blank(),
        strip.text = element_text(face = "bold.italic"))

ggsave("figures/figure2_irfs.pdf", p2, width = 10, height = 8)

cat("Done. Tables in tables/, figures in figures/.\n")
