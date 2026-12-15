cras_2007 <- ler_compactado(
  "../Censo SUAS 2007/Censo_SUAS_2007.zip",
  "Censo SUAS CRAS 2007.xls"
) %>%
  filter(!is.na(id_cras))
  
cras_2008 <- ler_compactado(
  "../Censo SUAS 2008/Censo_SUAS 2008.zip",
  "Censo SUAS 2008 CRAS.xlsx"
)

cras_2009 <- ler_compactado(
  "../Censo SUAS 2009/CRAS2009_final_5798_caracteres_invalidos-registro-1992-corrigidos.zip",
  "CRAS2009_final_5798_caracteres_invalidos-registro-1992-corrigidos.xlsx"
)

cras_2010 <- ler_compactado(
  "../Censo SUAS 2010/Censo SUAS 2010.zip",
  "Censo SUAS 2010_CRAS_DIVULGAÇÃO.xlsx"
)

cras_2011 <- ler_compactado(
  "../Censo SUAS 2011/CENSO 2011_DIVULGAÇÃO EXTERNA.zip",
  "Censo SUAS 2011_CRAS_DIVULGAÇÃO.xlsx"
)

cras_2012 <- ler_compactado(
  "../Censo SUAS 2012/Censo SUAS 2012.zip",
  "Censo SUAS 2012_CRAS_dados_gerais_2012_divulgação.xlsx"
)

cras_2013 <- ler_compactado(
  "../Censo SUAS 2013/Censo SUAS 2013.zip",
  "Censo_SUAS_2013_CRAS_Dados_Gerais_Divulgação.xlsx"
)

cras_2014 <- ler_compactado(
  "../Censo SUAS 2014/CRAS.zip",
  "CensoSUAS2014_CRAS_DadosGerais_Divulgação.xlsx"
)

cras_2015 <- ler_compactado(
  "../Censo SUAS 2015/CensoSUAS2015_CRAS.zip",
  "CensoSUAS_2015_CRAS_dadosgerais_divulgacao.xlsx"
)

cras_2016 <- ler_compactado(
  "../Censo SUAS 2016/CensoSUAS2016_CRAS.zip",
  "Censo SUAS_CRAS_DadosGerais_DIVULGAÇÃO.xlsx"
)

cras_2017 <- ler_compactado(
  "../Censo SUAS 2017/Censo_SUAS_2017_CRAS.zip",
  "Censo SUAS 2017_CRAS_divulgacao.xlsx"
)

cras_2018 <- ler_compactado(
  "../Censo SUAS 2018/CRAS(3).zip",
  "Censo_SUAS_2018_CRAS_Dados_Gerais_divulgacao.xlsx"
)

cras_2019 <- ler_compactado(
  "../Censo SUAS 2019/CRAS(5).zip",
  "Censo_SUAS_2019_dados_gerais_RH_CRAS_divulgação.xls"
)

cras_2020 <- ler_compactado(
  "../Censo SUAS 2020/Censo_SUAS_2020_CRAS_dados_gerais (1).zip",
  "Censo_SUAS_2020_CRAS_dados_gerais (1).xlsx"
)

cras_2021 <- ler_compactado(
  "../Censo SUAS 2021/1 - CRAS(1).zip",
  "Censo_SUAS_2021_CRAS_Dados_Gerais.xlsx"
)

cras_2022 <- ler_compactado(
  "../Censo SUAS 2022/1_CRAS.rar",
  "Censo_SUAS_2022_CRAS_Dados_Gerais_Divulgação.xlsx"
)

cras_2023 <- ler_compactado(
  "../Censo SUAS 2023/1 - CRAS(4).rar",
  "Censo_SUAS_2023_CRAS_Dados_Gerais.csv"
)

cras_2024 <- ler_compactado(
  "../Censo SUAS 2024/1_CRAS(3).rar",
  "Censo_SUAS_2024_CRAS_Dados_Gerais.csv"
)
