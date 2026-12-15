ceconvrh_2015 <- ler_compactado(
  "../Censo SUAS 2015/CensoSUAS2015_CentroConvivencia.zip",
  "CensoSUAS_2015_Convivencia_RH_divulgacao.xlsx"
)

ceconvrh_2016 <- ler_compactado(
  "../Censo SUAS 2016/CensoSUAS2016_Convivencia.zip",
  "CensoSUAS_2016_Convivencia_RH_divulgacao.xlsx"
)

ceconvrh_2017 <- ler_compactado(
  "../Censo SUAS 2017/Censo_SUAS_2017_Centro_Convivencia.zip",
  "CensoSUAS2017_Convivencia_RH_divulgacao.xlsx"
)

ceconvrh_2020 <- ler_compactado(
  "../Censo SUAS 2020/CENTRO_CONVIVENCIA.zip",
  "Censo_SUAS_2020_Centro_Convivencia_RH.xlsx"
) %>%
  mutate(Regiao := case_when(Regiao == "Região Centro Oeste"~"Região Centro-Oeste", TRUE~Regiao))

ceconvrh_2021 <- ler_compactado(
  "../Censo SUAS 2021/5 - CENTRO DE CONVIVENCIA(2).zip",
  "Censo_SUAS_2021_Centro_Convivencia_Dados_Gerais_Divulgação.xls"
)

ceconvrh_2022 <- ler_compactado(
  "../Censo SUAS 2022/5 - CENTRO DE CONVIVENCIA.rar",
  "Censo_SUAS_ 2022_ Centros_de_Convivência_RH.xlsx"
)

ceconvrh_2023 <- ler_compactado(
  "../Censo SUAS 2023/5 - CENTRO DE CONVIVENCIA(2).rar",
  "Censo_SUAS_2023_Centro_Convivencia_RH.csv"
)

ceconvrh_2024 <- ler_compactado(
  "../Censo SUAS 2024/5 - CENTRO DE CONVIVENCIA(4).rar",
  "Censo_SUAS_2024_Centro_Convivencia_RH.csv"
)
