gerh_2018 <- ler_compactado(
  "../Censo SUAS 2018/Gestão Estadual.zip",
  "Censo_SUAS_2018_Gestão_Estadual_RH_divulgação.xlsx"
)

gerh_2019 <- ler_compactado(
  "../Censo SUAS 2019/Gestão Estadual(2).zip",
  "Censo_SUAS_2019_RH_GE_divulgação.xlsx"
)

gerh_2020 <- ler_compactado(
  "../Censo SUAS 2020/GESTAO_ESTADUAL.zip",
  "Censo_SUAS_2020_RH_Gestão_Estadual.xlsx"
)

gerh_2021 <- ler_compactado(
  "../Censo SUAS 2021/10 - GESTAO ESTADUAL.zip",
  "Censo_SUAS_2021_Gestão_Estadual_RH.xlsx"
)

# ATENÇÃO: Verificar por que no arquivo de RH de 2021 têm dados com o código do município de Fortaleza-CE, além dos dados com o código do Ceará
#gerh_2021 <- read_excel("../Censo SUAS 2021/8 - Gestão Estadual/Censo_SUAS_2021_Gestão_Estadual_RH.xlsx") %>%
#  mutate("Ano" = "2021")

gerh_2022 <- ler_compactado(
  "../Censo SUAS 2022/10 - GESTAO ESTADUAL(1).rar",
  "Censo_SUAS_2022_Gestão_Estadual_RH.xlsx"
)

gerh_2023 <- ler_compactado(
  "../Censo SUAS 2023/10 - GESTAO ESTADUAL(3).rar",
  "Censo_SUAS_2023_Gestão_Estadual_RH.csv"
)

gerh_2024 <- ler_compactado(
  "../Censo SUAS 2024/10_GESTÃO ESTADUAL(2).rar",
  "Censo_SUAS_2024_Gestão_Estadual_RH.xlsx"
)

