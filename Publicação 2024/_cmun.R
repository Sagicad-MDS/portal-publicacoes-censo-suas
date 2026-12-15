cmun_2010 <- ler_compactado(
  "../Censo SUAS 2010/Censo SUAS 2010.zip",
  "Censo SUAS 2010_Conselho Municipal_DIVULGAÇÃO.xlsx"
)

cmun_2011 <- ler_compactado(
  "../Censo SUAS 2011/CENSO 2011_DIVULGAÇÃO EXTERNA.zip",
  "Censo SUAS 2011_Conselhos_municipais_e DF_DIVULGAÇÃO.xlsx"
)

cmun_2012 <- ler_compactado(
  "../Censo SUAS 2012/Censo SUAS 2012.zip",
  "Censo SUAS 2012_ConselhoMunicipal+DF_dadosgerais_divulgação.xlsx"
)

cmun_2013 <- ler_compactado(
  "../Censo SUAS 2013/Censo SUAS 2013.zip",
  "Censo_SUAS_2013_Conselho_Municipal_Dados Gerais_Divulgação.xlsx"
)
for (i in 1:ncol(cmun_2013)){
  cmun_2013[[i]] = str_trim(str_replace_all(cmun_2013[[i]], pattern = '\"(.*?)\\"', replacement = '\\1'))
}

cmun_2014 <- ler_compactado(
  "../Censo SUAS 2014/Conselho Municipal.zip",
  "CensoSUAS2014_ConselhoMunicipal_DadosGerais_Divulgação.xlsx"
)

cmun_2015 <- ler_compactado(
  "../Censo SUAS 2015/CensoSUAS2015_ConselhoMunicipal.zip",
  "Censo SUAS 2015_Conselho Municipal_Dados Gerais_divulgação.xlsx"
)

cmun_2016 <- ler_compactado(
  "../Censo SUAS 2016/CensoSUAS2016_Conselhos.zip",
  "Censo SUAS_Conselho Municipal_DadosGerais_2016_DIVULGAÇÃO.xlsx"
)

cmun_2017 <- ler_compactado(
  "../Censo SUAS 2017/Censo_SUAS_2017_Conselho_Municipal.zip",
  "Censo SUAS 2017_Conselho Municipal.xlsx"
)

cmun_2018 <- ler_compactado(
  "../Censo SUAS 2018/Conselho Municipal(4).zip",
  "Censo SUAS 2018_Conselho_Municipal_Dados_Gerais_divulgacao.xlsx"
)

cmun_2019 <- ler_compactado(
  "../Censo SUAS 2019/Conselho Municipal(5).zip",
  "Censo_SUAS_2019_Dados_gerais_RH_Conselho_Municipal_divulgação.xlsx"
)

cmun_2020 <- ler_compactado(
  "../Censo SUAS 2020/CONSELHO MUNICIPAL.zip",
  "Censo_SUAS_2020_Conselho_municipal_Dados_Gerais.xlsx"
)

cmun_2021 <- ler_compactado(
  "../Censo SUAS 2021/13 - CONSELHO MUNICIPAL.zip",
  "Censo_SUAS_2021_Conselho_Municipal_Dados_Gerais_Divulgação.xlsx"
)

cmun_2022 <- ler_compactado(
  "../Censo SUAS 2022/13 - CONSELHO MUNICIPAL.rar",
  "Censo_SUAS_2022_Conselho_Municipal_Dados_gerais.xlsx"
)

cmun_2023 <- ler_compactado(
  "../Censo SUAS 2023/13 - CONSELHO MUNICIPAL(1).rar",
  "Censo_SUAS_2023_Conselho_Municipal_Dados_Gerais.csv"
)

cmun_2024 <- ler_compactado(
  "../Censo SUAS 2024/13_CONSELHO MUNICIPAL(1).rar",
  "Censo_SUAS_2024_Conselho_Municipal_Dados_Gerais.xlsx"
)
