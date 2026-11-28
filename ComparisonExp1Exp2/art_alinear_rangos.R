# Aligned rank transform (ART; Wobbrock et al., 2011) for the 2 (Experiment, between) x 3 (Emotion, within)
# behavioral comparison between Experiments 1 (D250) and 2.
#
# For each effect (Experiment, Emotion, Experiment x Emotion), each observation is aligned as
#   residual from its cell mean + estimated effect of interest
# and all aligned values are then ranked (average ranks for ties; aligned values are rounded to 9 decimals first,
# so that floating-point error does not break true ties). A standard mixed ANOVA is then run on each
# set of aligned ranks (here, in JASP), reading only the effect for which the data were aligned.
#
# Input:  anovaMixtoConducta.csv (one row per participant; columns sujeto, Experimento,
#         error_pos, error_neg, error_neu, RT_pos, RT_neg, RT_neu)
# Output: ART_rangos_alineados.csv

datos  <- read.csv("anovaMixtoConducta.csv")
grupos <- unique(datos$Experimento)
g      <- match(datos$Experimento, grupos)

salida  <- datos[, c("sujeto", "Experimento")]
medidas <- list(c("error_pos", "error_neg", "error_neu"),
                c("RT_pos", "RT_neg", "RT_neu"))

for (cols in medidas) {
  Y     <- as.matrix(datos[, cols])
  celda <- t(sapply(seq_along(grupos), function(i) colMeans(Y[g == i, , drop = FALSE])))  # groups x emotions
  gm    <- mean(celda)
  mA    <- rowMeans(celda)            # marginal means of the cell means (Experiment)
  mB    <- colMeans(celda)            # marginal means of the cell means (Emotion)
  resid <- Y - celda[g, ]
  efectos <- list(
    exp = matrix(mA[g] - gm, nrow(Y), 3),
    emo = matrix(mB - gm, nrow(Y), 3, byrow = TRUE),
    int = (celda - outer(mA, rep(1, 3)) - outer(rep(1, length(grupos)), mB) + gm)[g, ]
  )
  for (nombre in names(efectos)) {
    alin <- round(as.vector(resid + efectos[[nombre]]), 9)  # rounding keeps true ties despite floating-point error
    R <- matrix(rank(alin), nrow(Y), 3)                       # average ranks for ties
    for (j in 1:3) salida[[paste0("ART_", nombre, "_", cols[j])]] <- R[, j]
  }
}

write.csv(salida, "ART_rangos_alineados.csv", row.names = FALSE)
