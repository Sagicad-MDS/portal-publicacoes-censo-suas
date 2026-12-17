ge_2010 <- ler_compactado(
  "../Censo SUAS 2010/Censo SUAS 2010.zip",
  "Censo SUAS 2010_Gestão Estadual_DIVULGAÇÃO.xlsx"
) %>%
filter(UF != "DF")
  
ge_2011 <- ler_compactado(
  "../Censo SUAS 2011/CENSO 2011_DIVULGAÇÃO EXTERNA.zip",
  "Censo SUAS 2011_Gestão_Estadual_DIVULGAÇÃO.xlsx"
)

ge_2012 <- ler_compactado(
  "../Censo SUAS 2012/Censo SUAS 2012.zip",
  "Censo SUAS 2012_GestaoEstadual+DF_divulgação.xlsx"
) %>%
filter(UF != "DF")
  
ge_2013 <- ler_compactado(
  "../Censo SUAS 2013/Censo SUAS 2013.zip",
  "Censo_SUAS_2013_Gestão_Estadual_Dados_Gerais_Divulgação.xlsx"
)

ge_2014 <- ler_compactado(
  "../Censo SUAS 2014/Gestão Estadual.zip",
  "CensoSUAS2014_GestãoEstadual_Divulgação.xlsx"
)

ge_2015 <- ler_compactado(
  "../Censo SUAS 2015/CensoSUAS2015_GestaoEstadual.zip",
  "Censo_SUAS_2015_Gestão_Estadual_divulgacao.xlsx"
)

ge_2016 <- ler_compactado(
  "../Censo SUAS 2016/CensoSUAS2016_GestaoEstadual.zip",
  "Censo SUAS Gestão Estadual_2016_DIVULGAÇÃO.xlsx"
)

ge_2017 <- ler_compactado(
  "../Censo SUAS 2017/Censo_SUAS_2017_Gestão_Estadual.zip",
  "Censo SUAS 2017_Gestão Estadual_divulgação.xlsx"
)

ge_2018 <- ler_compactado(
  "../Censo SUAS 2018/Gestão Estadual.zip",
  "Censo_SUAS_2018_Gestão_Estadual_Dados_Gerais_divulgaçao.xlsx"
)

ge_2019 <- ler_compactado(
  "../Censo SUAS 2019/Gestão Estadual(2).zip",
  "Censo_SUAS_2019_dados_gerais_GE_RH_divulgação.xlsx"
)

ge_2020 <- ler_compactado(
  "../Censo SUAS 2020/GESTAO_ESTADUAL.zip",
  "Censo_SUAS_2020_dados_gerais_Gestão_Estadual.xlsx"
)

ge_2021 <- ler_compactado(
  "../Censo SUAS 2021/10 - GESTAO ESTADUAL.zip",
  "Censo_SUAS_2021_Gestão_Estadual_Dados_Gerais_Divulgaçao.xlsx"
) %>%
filter(IBGE < 53) # No arquivo tem uma linha em branco com o código do município de Fortaleza
  
ge_2022 <- ler_compactado(
  "../Censo SUAS 2022/10 - GESTAO ESTADUAL(1).rar",
  "Censo_SUAS_2022_Gestão_Estadual_Dados_gerais.xlsx"
)

ge_2023 <- ler_compactado(
  "../Censo SUAS 2023/10 - GESTAO ESTADUAL(3).rar",
  "Censo_SUAS_2023_Gestão_Estadual_Dados_Gerais.csv"
)

ge_2024 <- ler_compactado(
  "../Censo SUAS 2024/10_GESTÃO ESTADUAL(2).rar",
  "Censo_SUAS_2024_Gestão_Estadual_Dados_Gerais.xlsx"
)

