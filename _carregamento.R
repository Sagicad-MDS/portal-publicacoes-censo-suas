library("rmarkdown")
library("tinytex")
# Substituído o conjunto de pacotes tidyverse pelos pacotes separadamente porque não funciona o carregamento do tidyverse no R do Ministério
#library("tidyverse")
library("dplyr")
library("purrr")
library("tidyr")
library("readr")
library("stringr")
library("forcats")
library("readxl")
library("janitor")
library("repmis")
library("ggrepel")
library("renv")
library("readODS")
library("prismatic")
library("scales")
library("archive")

library("reticulate")
# py_install("seaborn") #só precisa executar uma vez
py_require(c("seaborn"))
seaborn <- import("seaborn")


ler_compactado <- function(
    caminho_compactado,
    nome_arquivo,
    tsv = FALSE,
    criar_ano = TRUE,
    locale = readr::locale(encoding = "Latin1"),
    ...
) {
  # 1. Lista o conteúdo e extrai apenas o nome final do arquivo em bytes brutos
  conteudo <- archive(caminho_compactado)$path
  nomes_base <- sub("^.*/", "", conteudo, useBytes = TRUE)
  
  # Corrige nomes com encoding antigo de Windows (CP850 / Latin1) para UTF-8 limpo
  invalidos <- !validUTF8(nomes_base)
  if (any(invalidos)) {
    # No CP850 (ZIP antigo do Windows), o byte 0xC6 é 'ã' e 0xE4 é 'õ'
    nomes_corrigidos <- iconv(nomes_base[invalidos], from = "CP850", to = "UTF-8", sub = "")
    # Caso falhe como CP850, tenta Latin1 (Windows-1252)
    ainda_invalidos <- is.na(nomes_corrigidos) | nomes_corrigidos == ""
    if (any(ainda_invalidos)) {
      nomes_corrigidos[ainda_invalidos] <- iconv(
        nomes_base[invalidos][ainda_invalidos], from = "Windows-1252", to = "UTF-8", sub = "?"
      )
    }
    nomes_base[invalidos] <- nomes_corrigidos
  }
  
  indices <- which(nomes_base == nome_arquivo)
  
  if (length(indices) == 0) {
    stop(
      "Arquivo '", nome_arquivo, "' não encontrado em ", caminho_compactado,
      "\nArquivos disponíveis:\n - ", paste(nomes_base[nomes_base != ""], collapse = "\n - ")
    )
  }
  if (length(indices) > 1) {
    stop("Mais de um arquivo encontrado com o nome '", nome_arquivo, "'")
  }
  
  # 2. Identifica a extensão e realiza a leitura
  ext <- tolower(sub("^.*\\.", "", nome_arquivo))
  
  if (ext %in% c("xlsx", "xls")) {
    dir_temp <- tempfile()
    dir.create(dir_temp)
    on.exit(unlink(dir_temp, recursive = TRUE), add = TRUE)
    
    archive_extract(caminho_compactado, dir = dir_temp, files = indices)
    caminho_temp <- list.files(dir_temp, recursive = TRUE, full.names = TRUE)[1]
    
    dados <- read_excel(caminho_temp, ...)
    
  } else if (ext == "tsv" || tsv) {
    dados <- read_tsv(archive_read(caminho_compactado, file = indices), locale = locale, ...)
    
  } else if (ext == "csv") {
    dados <- read_csv2(archive_read(caminho_compactado, file = indices), locale = locale, ...)
    
  } else {
    stop("Formato não suportado pela função: ", ext)
  }
  
  # 3. Extrai automaticamente o ano da pasta "Censo SUAS 20XX" e cria a coluna Ano
  if (criar_ano) {
    ano_extraido <- str_extract(caminho_compactado, "(?i)Censo SUAS\\s*(\\d{4})", group = 1)
    if (!is.na(ano_extraido)) {
      dados <- dados %>% mutate(Ano = ano_extraido)
    }
  }
  
  return(dados)
}

# ------------------------------------------------------------------------------
# Censo SUAS 2007
# ------------------------------------------------------------------------------
cras_2007 <- ler_compactado(
  "../Censo SUAS 2007/Censo_SUAS_2007.zip",
  "Censo SUAS CRAS 2007.xls"
) %>%
  filter(!is.na(id_cras))

# ------------------------------------------------------------------------------
# Censo SUAS 2008
# ------------------------------------------------------------------------------
cras_2008 <- ler_compactado(
  "../Censo SUAS 2008/Censo_SUAS 2008.zip",
  "Censo SUAS 2008 CRAS.xlsx"
)

# ------------------------------------------------------------------------------
# Censo SUAS 2009
# ------------------------------------------------------------------------------
cras_2009 <- ler_compactado(
  "../Censo SUAS 2009/CRAS2009_final_5798_caracteres_invalidos-registro-1992-corrigidos.zip",
  "CRAS2009_final_5798_caracteres_invalidos-registro-1992-corrigidos.xlsx"
)

creas_2009 <- ler_compactado(
  "../Censo SUAS 2009/Censo SUAS 2009.zip",
  "Censo CREAS 2009_20091117.xls"
)

# ------------------------------------------------------------------------------
# Censo SUAS 2010
# ------------------------------------------------------------------------------
cras_2010 <- ler_compactado(
  "../Censo SUAS 2010/Censo SUAS 2010.zip",
  "Censo SUAS 2010_CRAS_DIVULGAÇÃO.xlsx"
)

creas_2010 <- ler_compactado(
  "../Censo SUAS 2010/Censo SUAS 2010.zip",
  "Censo SUAS 2010_CREAS_DIVULGAÇÃO.xlsx"
)

gm_2010 <- ler_compactado(
  "../Censo SUAS 2010/Censo SUAS 2010.zip",
  "Censo SUAS 2010_Gestão Municipal_DIVULGAÇÃO.xlsx"
)

ge_2010 <- ler_compactado(
  "../Censo SUAS 2010/Censo SUAS 2010.zip",
  "Censo SUAS 2010_Gestão Estadual_DIVULGAÇÃO.xlsx"
) %>%
  filter(UF != "DF")

cmun_2010 <- ler_compactado(
  "../Censo SUAS 2010/Censo SUAS 2010.zip",
  "Censo SUAS 2010_Conselho Municipal_DIVULGAÇÃO.xlsx"
)

cest_2010 <- ler_compactado(
  "../Censo SUAS 2010/Censo SUAS 2010.zip",
  "Censo SUAS 2010_Conselho Estadual_DIVULGAÇÃO.xlsx"
)

rpriv_2010 <- ler_compactado(
  "../Censo SUAS 2010/Censo SUAS 2010.zip",
  "Censo SUAS 2010_Rede privada_DIVULGAÇÃO.xlsx"
)

# ------------------------------------------------------------------------------
# Censo SUAS 2011
# ------------------------------------------------------------------------------
cras_2011 <- ler_compactado(
  "../Censo SUAS 2011/CENSO 2011_DIVULGAÇÃO EXTERNA.zip",
  "Censo SUAS 2011_CRAS_DIVULGAÇÃO.xlsx"
)

creas_2011 <- ler_compactado(
  "../Censo SUAS 2011/CENSO 2011_DIVULGAÇÃO EXTERNA.zip",
  "Censo SUAS 2011_CREAS_DIVULGAÇÃO.xlsx"
)

cpop_2011 <- ler_compactado(
  "../Censo SUAS 2011/CENSO 2011_DIVULGAÇÃO EXTERNA.zip",
  "Censo SUAS 2011_CENTRO_POP_DIVULGAÇÃO.xlsx"
)

gm_2011 <- ler_compactado(
  "../Censo SUAS 2011/CENSO 2011_DIVULGAÇÃO EXTERNA.zip",
  "Censo SUAS 2011_GestãoMunicipal_DIVULGAÇÃO.xlsx"
)

ge_2011 <- ler_compactado(
  "../Censo SUAS 2011/CENSO 2011_DIVULGAÇÃO EXTERNA.zip",
  "Censo SUAS 2011_Gestão_Estadual_DIVULGAÇÃO.xlsx"
)

cmun_2011 <- ler_compactado(
  "../Censo SUAS 2011/CENSO 2011_DIVULGAÇÃO EXTERNA.zip",
  "Censo SUAS 2011_Conselhos_municipais_e DF_DIVULGAÇÃO.xlsx"
)

cest_2011 <- ler_compactado(
  "../Censo SUAS 2011/CENSO 2011_DIVULGAÇÃO EXTERNA.zip",
  "Censo SUAS 2011_Conselho_Estadual_DIVULGAÇÃO.xlsx"
)

rpriv_2011 <- ler_compactado(
  "../Censo SUAS 2011/CENSO 2011_DIVULGAÇÃO EXTERNA.zip",
  "Censo SUAS 2011_Rede Privada_DIVULGAÇÃO.xlsx"
)

# ------------------------------------------------------------------------------
# Censo SUAS 2012
# ------------------------------------------------------------------------------
cras_2012 <- ler_compactado(
  "../Censo SUAS 2012/Censo SUAS 2012.zip",
  "Censo SUAS 2012_CRAS_dados_gerais_2012_divulgação.xlsx"
)

crasrh_2012 <- ler_compactado(
  "../Censo SUAS 2012/Censo SUAS 2012.zip",
  "Censo SUAS 2012_CRAS RH_2012_base_divulgação.xlsx"
)

creas_2012 <- ler_compactado(
  "../Censo SUAS 2012/Censo SUAS 2012.zip",
  "Censo SUAS 2012_CREAS_dados_gerais_2012_divulgação.xlsx"
)

creasrh_2012 <- ler_compactado(
  "../Censo SUAS 2012/Censo SUAS 2012.zip",
  "Censo SUAS 2012_CREAS_RH_2012_divulgação.xlsx"
)

cpop_2012 <- ler_compactado(
  "../Censo SUAS 2012/Censo SUAS 2012.zip",
  "Censo SUAS 2012_CentroPOP_Divulgação.xlsx"
)

cpoprh_2012 <- ler_compactado(
  "../Censo SUAS 2012/Censo SUAS 2012.zip",
  "Censo SUAS 2012_CentroPOP_RH_Divulgação.xlsx"
)

unac_2012 <- ler_compactado(
  "../Censo SUAS 2012/Censo SUAS 2012.zip",
  "Censo SUAS 2012_Unidades_de_Acolhimento_dadosgerais_divulgação.xlsx"
)

unacrh_2012 <- ler_compactado(
  "../Censo SUAS 2012/Censo SUAS 2012.zip",
  "Censo SUAS 2012_Unidades_de_Acolhimento_RH_divulgação.xlsx"
)

gm_2012 <- ler_compactado(
  "../Censo SUAS 2012/Censo SUAS 2012.zip",
  "Censo SUAS 2012_GestaoMunicipal+DF_divulgação.xlsx"
)

ge_2012 <- ler_compactado(
  "../Censo SUAS 2012/Censo SUAS 2012.zip",
  "Censo SUAS 2012_GestaoEstadual+DF_divulgação.xlsx"
) %>%
  filter(UF != "DF")

cmun_2012 <- ler_compactado(
  "../Censo SUAS 2012/Censo SUAS 2012.zip",
  "Censo SUAS 2012_ConselhoMunicipal+DF_dadosgerais_divulgação.xlsx"
)

cmunrh_2012 <- ler_compactado(
  "../Censo SUAS 2012/Censo SUAS 2012.zip",
  "Censo SUAS 2012_ConselhoMunicipal+DF_RH_divulgação.xlsx"
)

cest_2012 <- ler_compactado(
  "../Censo SUAS 2012/Censo SUAS 2012.zip",
  "Censo SUAS 2012_ConselhoEstadual_dadosgerais_divulgação.xlsx"
)

cestrh_2012 <- ler_compactado(
  "../Censo SUAS 2012/Censo SUAS 2012.zip",
  "Censo SUAS 2012_ConselhoEstadual_RH_divulgação.xlsx"
)

# ------------------------------------------------------------------------------
# Censo SUAS 2013
# ------------------------------------------------------------------------------
cras_2013 <- ler_compactado(
  "../Censo SUAS 2013/Censo SUAS 2013.zip",
  "Censo_SUAS_2013_CRAS_Dados_Gerais_Divulgação.xlsx"
)

crasrh_2013 <- ler_compactado(
  "../Censo SUAS 2013/Censo SUAS 2013.zip",
  "Censo_SUAS_2013_CRAS_RH_Divulgação.xlsx"
)

creas_2013 <- ler_compactado(
  "../Censo SUAS 2013/Censo SUAS 2013.zip",
  "Censo_SUAS_2013_CREAS_Dados_Gerais_Divulgação_11-04-2014_retificado q55_e_q56.xlsx"
)

creasrh_2013 <- ler_compactado(
  "../Censo SUAS 2013/Censo SUAS 2013.zip",
  "Censo_SUAS_2013_CREAS_RH_Divulgação.xlsx"
)

cpop_2013 <- ler_compactado(
  "../Censo SUAS 2013/Censo SUAS 2013.zip",
  "Censo_SUAS_2013_CentroPOP_Dados_Gerais_Divulgação.xlsx"
)

cpoprh_2013 <- ler_compactado(
  "../Censo SUAS 2013/Censo SUAS 2013.zip",
  "Censo_SUAS_2013_CentroPOP_RH_Divulgação.xlsx"
)

unac_2013 <- ler_compactado(
  "../Censo SUAS 2013/Censo SUAS 2013.zip",
  "Censo_SUAS_2013_Acolhimento_Dados_Gerais_Divulgação.xlsx"
)

unacrh_2013 <- ler_compactado(
  "../Censo SUAS 2013/Censo SUAS 2013.zip",
  "Censo_SUAS_2013_Acolhimento_RH_Divulgação.xlsx"
)

gm_2013 <- ler_compactado(
  "../Censo SUAS 2013/Censo SUAS 2013.zip",
  "Censo_SUAS_2013_Gestão_Municipal_Dados_Gerais_Divulgação.xlsx"
)

ge_2013 <- ler_compactado(
  "../Censo SUAS 2013/Censo SUAS 2013.zip",
  "Censo_SUAS_2013_Gestão_Estadual_Dados_Gerais_Divulgação.xlsx"
)

cmun_2013 <- ler_compactado(
  "../Censo SUAS 2013/Censo SUAS 2013.zip",
  "Censo_SUAS_2013_Conselho_Municipal_Dados Gerais_Divulgação.xlsx"
)
for (i in 1:ncol(cmun_2013)){
  cmun_2013[[i]] = str_trim(str_replace_all(cmun_2013[[i]], pattern = '\"(.*?)\\"', replacement = '\\1'))
}

cmunrh_2013 <- ler_compactado(
  "../Censo SUAS 2013/Censo SUAS 2013.zip",
  "Censo_SUAS_2013_Conselho_Municipal_RH_Divulgação.xlsx"
)

cest_2013 <- ler_compactado(
  "../Censo SUAS 2013/Censo SUAS 2013.zip",
  "Censo_SUAS_2013_Conselho_Estadual_Dados_Gerais_Divulgação.xlsx"
)

cestrh_2013 <- ler_compactado(
  "../Censo SUAS 2013/Censo SUAS 2013.zip",
  "Censo_SUAS_2013_Conselho_Estadual_RH_Divulgação.xlsx"
)

# ------------------------------------------------------------------------------
# Censo SUAS 2014
# ------------------------------------------------------------------------------
cras_2014 <- ler_compactado(
  "../Censo SUAS 2014/CRAS.zip",
  "CensoSUAS2014_CRAS_DadosGerais_Divulgação.xlsx"
)

crasrh_2014 <- ler_compactado(
  "../Censo SUAS 2014/CRAS.zip",
  "CensoSUAS2014_CRAS_RH_RETIFICADA_Divulgação.xlsx"
)

creas_2014 <- ler_compactado(
  "../Censo SUAS 2014/CREAS.zip",
  "CensoSUAS2014_CREAS_DadosGerais_Divulgação.xlsx"
)

creasrh_2014 <- ler_compactado(
  "../Censo SUAS 2014/CREAS.zip",
  "CensoSUAS2014_CREAS_RH_Divulgação.xlsx"
)

cpop_2014 <- ler_compactado(
  "../Censo SUAS 2014/CentroPOP.zip",
  "Censo_SUAS_2014_CentroPOP_Dados Gerais_Divulgação.xlsx"
)

cpoprh_2014 <- ler_compactado(
  "../Censo SUAS 2014/CentroPOP.zip",
  "Censo_SUAS_2014_CentroPOP_RH_Divulgação.xlsx"
)

unac_2014 <- ler_compactado(
  "../Censo SUAS 2014/Acolhimento.zip",
  "CensoSUAS2014_Acolhimento_DadosGerais_Divulgação_Retificada_14_08_2015.xlsx"
)

unacrh_2014 <- ler_compactado(
  "../Censo SUAS 2014/Acolhimento.zip",
  "CensoSUAS2014_Acolhimento_RH_Divulgação.xlsx"
)

ceconv_2014 <- ler_compactado(
  "../Censo SUAS 2014/Centros de Convivência.zip",
  "CensoSUAS2014_Convivência_Divulgação.xlsx"
)

gm_2014 <- ler_compactado(
  "../Censo SUAS 2014/Gestão Municipal.zip",
  "CensoSUAS2014_GestãoMunicipal_Divulgação.xlsx"
)

ge_2014 <- ler_compactado(
  "../Censo SUAS 2014/Gestão Estadual.zip",
  "CensoSUAS2014_GestãoEstadual_Divulgação.xlsx"
)

cmun_2014 <- ler_compactado(
  "../Censo SUAS 2014/Conselho Municipal.zip",
  "CensoSUAS2014_ConselhoMunicipal_DadosGerais_Divulgação.xlsx"
)

cmunrh_2014 <- ler_compactado(
  "../Censo SUAS 2014/Conselho Municipal.zip",
  "CensoSUAS2014_ConselhoMunicipal_RH_Divulgação.xlsx"
)

cest_2014 <- ler_compactado(
  "../Censo SUAS 2014/Conselho Estadual.zip",
  "CensoSUAS2014_ConselhoEstadual_DadosGerais_Divulgação.xlsx"
)

cestrh_2014 <- ler_compactado(
  "../Censo SUAS 2014/Conselho Estadual.zip",
  "CensoSUAS2014_ConselhoEstadual_RH_Divulgação.xlsx"
)

# ------------------------------------------------------------------------------
# Censo SUAS 2015
# ------------------------------------------------------------------------------
cras_2015 <- ler_compactado(
  "../Censo SUAS 2015/CensoSUAS2015_CRAS.zip",
  "CensoSUAS_2015_CRAS_dadosgerais_divulgacao.xlsx"
)

crasrh_2015 <- ler_compactado(
  "../Censo SUAS 2015/CensoSUAS2015_CRAS.zip",
  "CensoSUAS_2015_CRAS_RH_divulgacao.xlsx"
)

creas_2015 <- ler_compactado(
  "../Censo SUAS 2015/CensoSUAS2015_CREAS.zip",
  "CensoSUAS2015_CREAS_DadosGerais_Divulgação.xlsx"
)

creasrh_2015 <- ler_compactado(
  "../Censo SUAS 2015/CensoSUAS2015_CREAS.zip",
  "CensoSUAS2015_CREAS_RH_Divulgação.xlsx"
)

cpop_2015 <- ler_compactado(
  "../Censo SUAS 2015/CensoSUAS2015_CentroPOP.zip",
  "Censo-SUAS_2015_Centro_POP_dados_gerais_divulgação.xlsx"
)

cpoprh_2015 <- ler_compactado(
  "../Censo SUAS 2015/CensoSUAS2015_CentroPOP.zip",
  "Censo-SUAS_2015_Centro_POP_RH_divulgação.xlsx"
)

unac_2015 <- ler_compactado(
  "../Censo SUAS 2015/CensoSUAS2015_Acolhimento.zip",
  "Censo SUAS 2015_Unidades de Acolhimento_Dados Gerais_divulgação.xlsx"
)

unacrh_2015 <- ler_compactado(
  "../Censo SUAS 2015/CensoSUAS2015_Acolhimento.zip",
  "Censo SUAS 2015_Unidades de Acolhimento_Recursos Humanos_divulgação.xlsx"
)

ceconv_2015 <- ler_compactado(
  "../Censo SUAS 2015/CensoSUAS2015_CentroConvivencia.zip",
  "CensoSUAS_2015_Convivencia_DadosGerais_divulgacao.xlsx"
)

ceconvrh_2015 <- ler_compactado(
  "../Censo SUAS 2015/CensoSUAS2015_CentroConvivencia.zip",
  "CensoSUAS_2015_Convivencia_RH_divulgacao.xlsx"
)

cedia_2015 <- ler_compactado(
  "../Censo SUAS 2015/CensoSUAS2015_CentroDIA.zip",
  "CensoSUAS_2015_CentroDIA_dadosgerais_divulgacao.xlsx"
)

cediarh_2015 <- ler_compactado(
  "../Censo SUAS 2015/CensoSUAS2015_CentroDIA.zip",
  "CensoSUAS_2015_CentroDIA_RH_divulgacao.xlsx"
)

gm_2015 <- ler_compactado(
  "../Censo SUAS 2015/CensoSUAS2015_GestaoMunicipal.zip",
  "CensoSUAS_2015_GestãoMunicipal_DIVULGAÇÃO.xlsx"
)

ge_2015 <- ler_compactado(
  "../Censo SUAS 2015/CensoSUAS2015_GestaoEstadual.zip",
  "Censo_SUAS_2015_Gestão_Estadual_divulgacao.xlsx"
)

cmun_2015 <- ler_compactado(
  "../Censo SUAS 2015/CensoSUAS2015_ConselhoMunicipal.zip",
  "Censo SUAS 2015_Conselho Municipal_Dados Gerais_divulgação.xlsx"
)

cmunrh_2015 <- ler_compactado(
  "../Censo SUAS 2015/CensoSUAS2015_ConselhoMunicipal.zip",
  "Censo SUAS 2015_Conselho Municipal_RH_divulgação.xlsx"
)

cest_2015 <- ler_compactado(
  "../Censo SUAS 2015/CensoSUAS2015_ConselhoEstadual.zip",
  "Censo SUAS 2015_Conselho Estadual_Dados Gerais_divulgação.xlsx"
)

cestrh_2015 <- ler_compactado(
  "../Censo SUAS 2015/CensoSUAS2015_ConselhoEstadual.zip",
  "Censo SUAS 2015_Conselho Estadual_RH_divulgação.xlsx"
)

# ------------------------------------------------------------------------------
# Censo SUAS 2016
# ------------------------------------------------------------------------------
cras_2016 <- ler_compactado(
  "../Censo SUAS 2016/CensoSUAS2016_CRAS.zip",
  "Censo SUAS_CRAS_DadosGerais_DIVULGAÇÃO.xlsx"
)

crasrh_2016 <- ler_compactado(
  "../Censo SUAS 2016/CensoSUAS2016_CRAS.zip",
  "Censo SUAS_CRAS_RH_DIVULGAÇÃO.xlsx"
)

creas_2016 <- ler_compactado(
  "../Censo SUAS 2016/CensoSUAS2016_CREAS.zip",
  "Censo SUAS CREAS_DadosGerais_2016_DIVULGAÇÃO.xlsx"
)

creasrh_2016 <- ler_compactado(
  "../Censo SUAS 2016/CensoSUAS2016_CREAS.zip",
  "Censo SUAS CREAS_RH_2016_DIVULGAÇÃO.xlsx"
)

cpop_2016 <- ler_compactado(
  "../Censo SUAS 2016/CensoSUAS2016_CentroPOP.zip",
  "Censo SUAS_CentroPOP_DadosGerais_2016_DIVULGAÇÃO.xlsx"
)

cpoprh_2016 <- ler_compactado(
  "../Censo SUAS 2016/CensoSUAS2016_CentroPOP.zip",
  "Censo SUAS_CentroPOP_RH_2016_DIVULGAÇÃO.xlsx"
)

unac_2016 <- ler_compactado(
  "../Censo SUAS 2016/CensoSUAS2016_Acolhimento.zip",
  "CensoSUAS2016_Acolhimento_DG_DIVULGAÇÃO.xlsx"
)

unacrh_2016 <- ler_compactado(
  "../Censo SUAS 2016/CensoSUAS2016_Acolhimento.zip",
  "CensoSUAS2016_Acolhimento_RH_DIVULGAÇÃO.xlsx"
)

ceconv_2016 <- ler_compactado(
  "../Censo SUAS 2016/CensoSUAS2016_Convivencia.zip",
  "CensoSUAS_2016_Convivencia_DadosGerais_divulgacao.xlsx"
)

ceconvrh_2016 <- ler_compactado(
  "../Censo SUAS 2016/CensoSUAS2016_Convivencia.zip",
  "CensoSUAS_2016_Convivencia_RH_divulgacao.xlsx"
)

cedia_2016 <- ler_compactado(
  "../Censo SUAS 2016/CensoSUAS2016_CentroDIA.zip",
  "Censo SUAS 2016_CentroDIA_DadosGerais_Divulgacao.xlsx"
)

cediarh_2016 <- ler_compactado(
  "../Censo SUAS 2016/CensoSUAS2016_CentroDIA.zip",
  "Censo SUAS 2016_CentroDIA_RH_Divulgacao.xlsx"
)

gm_2016 <- ler_compactado(
  "../Censo SUAS 2016/CensoSUAS2016_GestaoMunicipal.zip",
  "Censo_SUAS_2016_Gestao_Municipal_divulgacao.xlsx"
)

ge_2016 <- ler_compactado(
  "../Censo SUAS 2016/CensoSUAS2016_GestaoEstadual.zip",
  "Censo SUAS Gestão Estadual_2016_DIVULGAÇÃO.xlsx"
)

cmun_2016 <- ler_compactado(
  "../Censo SUAS 2016/CensoSUAS2016_Conselhos.zip",
  "Censo SUAS_Conselho Municipal_DadosGerais_2016_DIVULGAÇÃO.xlsx"
)

cmunrh_2016 <- ler_compactado(
  "../Censo SUAS 2016/CensoSUAS2016_Conselhos.zip",
  "Censo SUAS_ConselhoMunicipal_RH_2016_DIVULGAÇÃO.xlsx"
)

cest_2016 <- ler_compactado(
  "../Censo SUAS 2016/CensoSUAS2016_Conselhos.zip",
  "Censo SUAS 2016_Conselho_Estadual_Dados Gerais_2016_DIVULGAÇÃO_retificaçação 05042017.xlsx"
)

cestrh_2016 <- ler_compactado(
  "../Censo SUAS 2016/CensoSUAS2016_Conselhos.zip",
  "Censo SUAS_ConselhoEstadual_RH_2016_DIVULGAÇÃO.xlsx"
)

# ------------------------------------------------------------------------------
# Censo SUAS 2017
# ------------------------------------------------------------------------------
cras_2017 <- ler_compactado(
  "../Censo SUAS 2017/Censo_SUAS_2017_CRAS.zip",
  "Censo SUAS 2017_CRAS_divulgacao.xlsx"
)

crasrh_2017 <- ler_compactado(
  "../Censo SUAS 2017/Censo_SUAS_2017_CRAS.zip",
  "Censo SUAS 2017_CRAS_RH_divulgacao.xlsx"
)

creas_2017 <- ler_compactado(
  "../Censo SUAS 2017/Censo_SUAS_2017_CREAS.zip",
  "Censo SUAS 2017_CREAS_divulgacao.xlsx"
)

creasrh_2017 <- ler_compactado(
  "../Censo SUAS 2017/Censo_SUAS_2017_CREAS.zip",
  "Censo SUAS 2017_CREAS_RH_divulgacao.xlsx"
)

cpop_2017 <- ler_compactado(
  "../Censo SUAS 2017/Censo_SUAS_2017_Centro_POP.zip",
  "Censo SUAS 2017_Centro POP_divulgação.xlsx"
)

cpoprh_2017 <- ler_compactado(
  "../Censo SUAS 2017/Censo_SUAS_2017_Centro_POP.zip",
  "Censo SUAS 2017_Centro POP_RH_divulgação.xlsx"
)

unac_2017 <- ler_compactado(
  "../Censo SUAS 2017/Censo_SUAS_2017_Unidades_Acolhimento.zip",
  "Censo Suas 2017 Unidades de Acolhimento_divulgação.xlsx"
)

unacrh_2017 <- ler_compactado(
  "../Censo SUAS 2017/Censo_SUAS_2017_Unidades_Acolhimento.zip",
  "CENSO SUAS 2017 Acolhimento RH divulgação.xlsx"
)

ceconv_2017 <- ler_compactado(
  "../Censo SUAS 2017/Censo_SUAS_2017_Centro_Convivencia.zip",
  "CensoSUAS2017_Convivencia_DG_divulgacao.xlsx"
)

ceconvrh_2017 <- ler_compactado(
  "../Censo SUAS 2017/Censo_SUAS_2017_Centro_Convivencia.zip",
  "CensoSUAS2017_Convivencia_RH_divulgacao.xlsx"
)

cedia_2017 <- ler_compactado(
  "../Censo SUAS 2017/Censo_SUAS_2017_Centro_DIA.zip",
  "CensoSUAS2017_CentroDIA_DG_divulgacao.xlsx"
)

cediarh_2017 <- ler_compactado(
  "../Censo SUAS 2017/Censo_SUAS_2017_Centro_DIA.zip",
  "CensoSUAS2017_CentroDIA_RH_divulgacao.xlsx"
)

famacol_2017 <- ler_compactado(
  "../Censo SUAS 2017/Censo SUAS 2017 Família Acolhedora(1).zip",
  "Censo SUAS 2017_Família Acolhedora_divulgação.xlsx"
)

famacolrh_2017 <- ler_compactado(
  "../Censo SUAS 2017/Censo SUAS 2017 Família Acolhedora(1).zip",
  "Censo SUAS 2017_Família Acolhedora_RH_divulgação.xlsx"
)

gm_2017 <- ler_compactado(
  "../Censo SUAS 2017/Censo_SUAS_2017_Gestão_Municipal.zip",
  "Censo_SUAS_2017_Gestao_Municipal_divulgação.xlsx"
)

ge_2017 <- ler_compactado(
  "../Censo SUAS 2017/Censo_SUAS_2017_Gestão_Estadual.zip",
  "Censo SUAS 2017_Gestão Estadual_divulgação.xlsx"
)

cmun_2017 <- ler_compactado(
  "../Censo SUAS 2017/Censo_SUAS_2017_Conselho_Municipal.zip",
  "Censo SUAS 2017_Conselho Municipal.xlsx"
)

cmunrh_2017 <- ler_compactado(
  "../Censo SUAS 2017/Censo_SUAS_2017_Conselho_Municipal.zip",
  "Censo SUAS 2017_RH_Conselho Municipal.xlsx"
)

cest_2017 <- ler_compactado(
  "../Censo SUAS 2017/Censo_SUAS_2017_Conselho_Estadual.zip",
  "Censo SUAS 2017_Conselho Estadual.xlsx"
)

cestrh_2017 <- ler_compactado(
  "../Censo SUAS 2017/Censo_SUAS_2017_Conselho_Estadual.zip",
  "Censo SUAS_RH_Conselhos Estaduais.xlsx"
)

# ------------------------------------------------------------------------------
# Censo SUAS 2018
# ------------------------------------------------------------------------------
cras_2018 <- ler_compactado(
  "../Censo SUAS 2018/CRAS(3).zip",
  "Censo_SUAS_2018_CRAS_Dados_Gerais_divulgacao.xlsx"
)

crasrh_2018 <- ler_compactado(
  "../Censo SUAS 2018/CRAS(3).zip",
  "Censo_SUAS_2018_CRAS_RH_divulgacao.xlsx"
)

creas_2018 <- ler_compactado(
  "../Censo SUAS 2018/CREAS.zip",
  "Censo_SUAS_2018_CREAS_Dados_Gerais_divulgacao.xlsx"
)

creasrh_2018 <- ler_compactado(
  "../Censo SUAS 2018/CREAS.zip",
  "Censo_SUAS_2018_CREAS_RH_divulgacao.xlsx"
)

cpop_2018 <- ler_compactado(
  "../Censo SUAS 2018/4_Centro POP.zip",
  "Censo_SUAS_2018_Centro_POP_Dados_Gerais.xlsx"
)

cpoprh_2018 <- ler_compactado(
  "../Censo SUAS 2018/4_Centro POP.zip",
  "Censo_SUAS_2018_Centro_POP_RH.xlsx"
)

unac_2018 <- ler_compactado(
  "../Censo SUAS 2018/6_Unidade de Acolhimento(1).rar",
  "Censo_SUAS_2018_Acolhimento_Municipal_e_Estadual_dados_gerais_divulgação.csv"
)

unacrh_2018 <- ler_compactado(
  "../Censo SUAS 2018/6_Unidade de Acolhimento(1).rar",
  "Censo_SUAS_2018_Acolhimento_Municipal_RH_divulgacao.xlsx"
)

ceconv_2018 <- ler_compactado(
  "../Censo SUAS 2018/2_Centro de Convivência.zip",
  "CENSO_SUAS_2018_Centro_Convivencia_Dados_gerais_divulgacao.xls"
)

cedia_2018 <- ler_compactado(
  "../Censo SUAS 2018/Centro dia(2).zip",
  "Censo_SUAS_2018_Centro_DIA_dados_gerais_divulgacao.xlsx"
)

cediarh_2018 <- ler_compactado(
  "../Censo SUAS 2018/Centro dia(2).zip",
  "Censo_SUAS_2018_Centro_DIA_RH_divulgacao.xlsx"
)

famacol_2018 <- ler_compactado(
  "../Censo SUAS 2018/7_Familia Acolhedora.zip",
  "Censo_SUAS_2018_FAMILIA_ACOLHEDORA_Dados_gerais_divulgacao.xlsx"
)

famacolrh_2018 <- ler_compactado(
  "../Censo SUAS 2018/7_Familia Acolhedora.zip",
  "Censo_SUAS_2018_FAMILIA_ACOLHEDORA_RH_FAM_divulgacao.xlsx"
)

gm_2018 <- ler_compactado(
  "../Censo SUAS 2018/Gestão Municipal(1).zip",
  "Censo SUAS 2018_Gestao_Municipal_Dados_Gerais_divulgacao.xlsx"
)

gmrh_2018 <- ler_compactado(
  "../Censo SUAS 2018/Gestão Municipal(1).zip",
  "Censo_SUAS_2018_Gestao_Municipal_RH_divulgacao.xlsx"
)

ge_2018 <- ler_compactado(
  "../Censo SUAS 2018/Gestão Estadual.zip",
  "Censo_SUAS_2018_Gestão_Estadual_Dados_Gerais_divulgaçao.xlsx"
)

gerh_2018 <- ler_compactado(
  "../Censo SUAS 2018/Gestão Estadual.zip",
  "Censo_SUAS_2018_Gestão_Estadual_RH_divulgação.xlsx"
)

fmas_2018 <- ler_compactado(
  "../Censo SUAS 2018/12_Fundo Municipal.zip",
  "Censo_SUAS_2018_FM_Dados_Gerais_divulgação.xlsx"
)

fmasrh_2018 <- ler_compactado(
  "../Censo SUAS 2018/12_Fundo Municipal.zip",
  "Censo_SUAS_2018_FM_RH_divulgação.xlsx"
)

feas_2018 <- ler_compactado(
  "../Censo SUAS 2018/Fundo Estadual.zip",
  "Censo_SUAS_2018_Dados_gerais_FE_divulgação.xlsx"
)

cmun_2018 <- ler_compactado(
  "../Censo SUAS 2018/Conselho Municipal(4).zip",
  "Censo SUAS 2018_Conselho_Municipal_Dados_Gerais_divulgacao.xlsx"
)

cmunrh_2018 <- ler_compactado(
  "../Censo SUAS 2018/Conselho Municipal(4).zip",
  "Censo SUAS 2018 _Conselho Municipal_RH_divulgacao.xlsx"
)

cest_2018 <- ler_compactado(
  "../Censo SUAS 2018/Conselho Estadual(3).zip",
  "Censo SUAS 2018_Conselho Estadual_Dados_Gerais_divulgacao.xlsx"
)

cestrh_2018 <- ler_compactado(
  "../Censo SUAS 2018/Conselho Estadual(3).zip",
  "Censo SUAS 2018_Conselho_Estadual_RH_divulgacao.xlsx"
)

# ------------------------------------------------------------------------------
# Censo SUAS 2019
# ------------------------------------------------------------------------------
cras_2019 <- ler_compactado(
  "../Censo SUAS 2019/CRAS(5).zip",
  "Censo_SUAS_2019_dados_gerais_RH_CRAS_divulgação.xls"
)

crasrh_2019 <- ler_compactado(
  "../Censo SUAS 2019/CRAS(5).zip",
  "Censo_SUAS_2019_CRAS_RH_divulgação.xlsx"
)

creas_2019 <- ler_compactado(
  "../Censo SUAS 2019/CREAS(2).zip",
  "Censo_SUAS_2019_CREAS_Dados_Gerais_divulgacao.xlsx"
)

creasrh_2019 <- ler_compactado(
  "../Censo SUAS 2019/CREAS(2).zip",
  "Censo_SUAS_2019_RH_CREAS_divulgação.xlsx"
)

cpop_2019 <- ler_compactado(
  "../Censo SUAS 2019/Centro POP(2).zip",
  "Censo_SUAS_2019_Centro_POP_ Dados_Gerais.xlsx"
)

cpoprh_2019 <- ler_compactado(
  "../Censo SUAS 2019/Centro POP(2).zip",
  "Censo_SUAS_2019_Centro_POP_RH.xlsx"
)

unac_2019 <- ler_compactado(
  "../Censo SUAS 2019/Acolhimento.zip",
  "Censo_SUAS_2019_DG_Acolhimento.xlsx"
)

unacrh_2019 <- ler_compactado(
  "../Censo SUAS 2019/Acolhimento.zip",
  "Censo_SUAS_2019_RH_Acolhimento.xlsx"
)

ceconv_2019 <- ler_compactado(
  "../Censo SUAS 2019/Centro_Convivencia_Divulgação_2019.zip",
  "Censo_SUAS_2019_Centro_Convivencia_Dados_Gerais.csv",
  tsv = TRUE
)

cedia_2019 <- ler_compactado(
  "../Censo SUAS 2019/Centro Dia.zip",
  "Censo_SUAS_2019_Dados_Gerais_RH_Centro_DIA_divulgação.xlsx"
)

cediarh_2019 <- ler_compactado(
  "../Censo SUAS 2019/Centro Dia.zip",
  "Censo_SUAS_2019_Centro_DIA_RH_divulgação.xlsx"
)

famacol_2019 <- ler_compactado(
  "../Censo SUAS 2019/Familia_Acolhedora.zip",
  "Censo_SUAS_2019_Familia_Acolhedora_Dados_Gerais_RH_divulgacao.xlsx"
)

famacolrh_2019 <- ler_compactado(
  "../Censo SUAS 2019/Familia_Acolhedora.zip",
  "Censo_SUAS_2019_Familia_Acolhedora_equipe_RH_divulgaçao.xlsx"
)

gm_2019 <- ler_compactado(
  "../Censo SUAS 2019/Censo_SUAS_2019_Gestão_Municipal_divulgacao.zip",
  "Censo_SUAS_2019_Gestão_Municipal_dados_gerais_divulgacao.xlsx"
)

gmrh_2019 <- ler_compactado(
  "../Censo SUAS 2019/Censo_SUAS_2019_Gestão_Municipal_divulgacao.zip",
  "Censo_SUAS_2019_Gestao_Municipal_RH_divulgacao.xlsx"
)

ge_2019 <- ler_compactado(
  "../Censo SUAS 2019/Gestão Estadual(2).zip",
  "Censo_SUAS_2019_dados_gerais_GE_RH_divulgação.xlsx"
)

gerh_2019 <- ler_compactado(
  "../Censo SUAS 2019/Gestão Estadual(2).zip",
  "Censo_SUAS_2019_RH_GE_divulgação.xlsx"
)

fmas_2019 <- ler_compactado(
  "../Censo SUAS 2019/Fundo Municipal(1).zip",
  "Censo_SUAS_2019_Fundo_Municipal_Dados_Gerais.xls"
)

fmasrh_2019 <- ler_compactado(
  "../Censo SUAS 2019/Fundo Municipal(1).zip",
  "Censo_SUAS_2019_Fundo_Municipal_RH.xls"
)

feas_2019 <- ler_compactado(
  "../Censo SUAS 2019/Censo_SUAS_2019_Fundo_estadual.zip",
  "Censo_SUAS_2019_Fundo_Estadual_dados_gerais_divulgacao.xlsx"
)

cmun_2019 <- ler_compactado(
  "../Censo SUAS 2019/Conselho Municipal(5).zip",
  "Censo_SUAS_2019_Dados_gerais_RH_Conselho_Municipal_divulgação.xlsx"
)

cmunrh_2019 <- ler_compactado(
  "../Censo SUAS 2019/Conselho Municipal(5).zip",
  "Censo_Suas_2019_RH_Conselho_Municipal_divulgação.xlsx"
)

cest_2019 <- ler_compactado(
  "../Censo SUAS 2019/Conselho Estadual(4).zip",
  "Censo_SUAS_2019_dados_gerais_RH_Conselho_Estadual_divulgação.xlsx"
)

cestrh_2019 <- ler_compactado(
  "../Censo SUAS 2019/Conselho Estadual(4).zip",
  "Censo_SUAS_2019_RH_Conselho_Estadual_divulgaçao.xlsx"
)

# ------------------------------------------------------------------------------
# Censo SUAS 2020
# ------------------------------------------------------------------------------
cras_2020 <- ler_compactado(
  "../Censo SUAS 2020/Censo_SUAS_2020_CRAS_dados_gerais (1).zip",
  "Censo_SUAS_2020_CRAS_dados_gerais (1).xlsx"
)

crasrh_2020 <- ler_compactado(
  "../Censo SUAS 2020/1_CRAS_2020.zip",
  "Censo_SUAS_2020_CRAS_RH.xlsx"
)

creas_2020 <- ler_compactado(
  "../Censo SUAS 2020/Censo_SUAS_CREAS_2020_Divulgação_revisado_Dados_Gerais.zip",
  "Censo_SUAS_CREAS_2020_Dados_Gerais_divulgacao_revisado.xlsx"
)

creasrh_2020 <- ler_compactado(
  "../Censo SUAS 2020/Censo_SUAS_CREAS_2020_Divulgação_revisado_Dados_Gerais.zip",
  "Censo_SUAS_CREAS_2020_RH_divulgacao.xlsx"
)

cpop_2020 <- ler_compactado(
  "../Censo SUAS 2020/3_CENTRO_POP_2020.zip",
  "CensoSUAS_2020_Dados_Gerais_Centro_POP.xlsx"
)

cpoprh_2020 <- ler_compactado(
  "../Censo SUAS 2020/3_CENTRO_POP_2020.zip",
  "CensoSUAS_2020_RH_Centro_POP.xlsx"
)

unac_2020 <- ler_compactado(
  "../Censo SUAS 2020/Censo_SUAS_2020_Unidade_de_Acolhimento.zip",
  "Censo_SUAS_2020_DG_Acolhimento.xlsx"
)

unacrh_2020 <- ler_compactado(
  "../Censo SUAS 2020/Censo_SUAS_2020_Unidade_de_Acolhimento.zip",
  "Censo_SUAS_2020_RH_Acolhimento.xlsx"
)

ceconv_2020 <- ler_compactado(
  "../Censo SUAS 2020/CENTRO_CONVIVENCIA.zip",
  "Censo_SUAS_2020_Centro_Convivencia_dados_gerais.xlsx"
)

ceconvrh_2020 <- ler_compactado(
  "../Censo SUAS 2020/CENTRO_CONVIVENCIA.zip",
  "Censo_SUAS_2020_Centro_Convivencia_RH.xlsx"
) %>%
  mutate(Regiao := case_when(Regiao == "Região Centro Oeste"~"Região Centro-Oeste", TRUE~Regiao))

cedia_2020 <- ler_compactado(
  "../Censo SUAS 2020/6_CENTRO_DIA.rar",
  "Censo_SUAS_2020_Centro_Dia_Dados_Gerais.xls"
)

cediarh_2020 <- ler_compactado(
  "../Censo SUAS 2020/6_CENTRO_DIA.rar",
  "Censo_SUAS_2020_Centro_Dia_RH.xlsx"
)

famacol_2020 <- ler_compactado(
  "../Censo SUAS 2020/7_FAMILIA_ACOLHEDORA(2).rar",
  "Censo _SUAS_2020_Familia_Acolhedora_Dados_Gerais.xlsx"
)

famacolrh_2020 <- ler_compactado(
  "../Censo SUAS 2020/7_FAMILIA_ACOLHEDORA(2).rar",
  "Censo_SUAS_2020_Familia_Acolhedora_Familia_RH.xlsx"
)

posto_cadunico_2020 <- ler_compactado(
  "../Censo SUAS 2020/Censo_SUAS_2020_Postos_Cadastro_Único_Dados_Gerais.zip",
  "Censo_SUAS_2020_Postos_Cadastro_Único_Dados_Gerais.xlsx"
)

posto_cadunicorh_2020 <- ler_compactado(
  "../Censo SUAS 2020/8_POSTO_CADASTRAMENTO.rar",
  "Censo_SUAS_2020_Postos_Cadastro_Único_RH.xlsx"
)

gm_2020 <- ler_compactado(
  "../Censo SUAS 2020/9_GESTAO_MUNICIPAL(1).rar",
  "Censo_SUAS_2020_Gestão_Municipal_dados gerais.xlsx"
)

gmrh_2020 <- ler_compactado(
  "../Censo SUAS 2020/9_GESTAO_MUNICIPAL(1).rar",
  "Censo_SUAS_2020_Gestão_Municipal_RH.xlsx"
)

ge_2020 <- ler_compactado(
  "../Censo SUAS 2020/GESTAO_ESTADUAL.zip",
  "Censo_SUAS_2020_dados_gerais_Gestão_Estadual.xlsx"
)

gerh_2020 <- ler_compactado(
  "../Censo SUAS 2020/GESTAO_ESTADUAL.zip",
  "Censo_SUAS_2020_RH_Gestão_Estadual.xlsx"
)

fmas_2020 <- ler_compactado(
  "../Censo SUAS 2020/11_FUNDO_MUNICIPAL.rar",
  "Censo_SUAS_2020_Fundo_Municipal_dados_gerais_divulgação.xlsx"
)

fmasrh_2020 <- ler_compactado(
  "../Censo SUAS 2020/11_FUNDO_MUNICIPAL.rar",
  "Censo_SUAS_2020_Fundo_Municipal_RH.xlsx"
)

feas_2020 <- ler_compactado(
  "../Censo SUAS 2020/12_FUNDO_ESTADUAL.rar",
  "Censo_SUAS_2020_FE_dados_gerais_divulgação.xlsx"
)

feasrh_2020 <- ler_compactado(
  "../Censo SUAS 2020/12_FUNDO_ESTADUAL.rar",
  "Censo_SUAS_2020_Fundo_Estadual_RH.xlsx"
)

cmun_2020 <- ler_compactado(
  "../Censo SUAS 2020/CONSELHO MUNICIPAL.zip",
  "Censo_SUAS_2020_Conselho_municipal_Dados_Gerais.xlsx"
)

cmunrh_2020 <- ler_compactado(
  "../Censo SUAS 2020/CONSELHO MUNICIPAL.zip",
  "Censo_SUAS_2020_Conselho_municipal_RH.xlsx"
)

cest_2020 <- ler_compactado(
  "../Censo SUAS 2020/CONSELHO ESTADUAL.zip",
  "Censo_SUAS_2020_Dados_Gerais_Conselho_Estadual.xlsx"
)

cestrh_2020 <- ler_compactado(
  "../Censo SUAS 2020/CONSELHO ESTADUAL.zip",
  "Censo_SUAS_2020_RH_Conselho_Estadual.xlsx"
)

# ------------------------------------------------------------------------------
# Censo SUAS 2021
# ------------------------------------------------------------------------------
cras_2021 <- ler_compactado(
  "../Censo SUAS 2021/1 - CRAS(1).zip",
  "Censo_SUAS_2021_CRAS_Dados_Gerais.xlsx"
)

crasrh_2021 <- ler_compactado(
  "../Censo SUAS 2021/1 - CRAS(1).zip",
  "Censo_SUAS_2021_CRAS_RH.xlsx"
)

creas_2021 <- ler_compactado(
  "../Censo SUAS 2021/2 - CREAS(1).zip",
  "Censo_SUAS_2021_CREAS_Dados_Gerais_Divulgação.xlsx"
)

creasrh_2021 <- ler_compactado(
  "../Censo SUAS 2021/2 - CREAS(1).zip",
  "Censo_SUAS_2021_CREAS_RH.xlsx"
)

cpop_2021 <- ler_compactado(
  "../Censo SUAS 2021/3 - CENTRO POP.zip",
  "Censo_SUAS_2021_CPOP_Dados_Gerais_divulgação.xlsx"
)

cpoprh_2021 <- ler_compactado(
  "../Censo SUAS 2021/3 - CENTRO POP.zip",
  "Censo_SUAS_2021_Centro_POP_RH.xlsx"
)

unac_2021 <- ler_compactado(
  "../Censo SUAS 2021/4 - UNIDADE DE ACOLHIMENTO(3).zip",
  "Censo_SUAS_2021_Unidade_Acolhimento_Dados_Gerais_Divulgação.xlsx"
)

unacrh_2021 <- ler_compactado(
  "../Censo SUAS 2021/4 - UNIDADE DE ACOLHIMENTO(3).zip",
  "Censo_SUAS_2021_Unidade_Acolhimento_RH.xlsx"
)

ceconv_2021 <- ler_compactado(
  "../Censo SUAS 2021/5 - CENTRO DE CONVIVENCIA(2).zip",
  "Censo_SUAS_2021_Centro_Convivencia_Dados_Gerais_Divulgação.xls"
)

ceconvrh_2021 <- ler_compactado(
  "../Censo SUAS 2021/5 - CENTRO DE CONVIVENCIA(2).zip",
  "Censo_SUAS_2021_Centro_Convivencia_Dados_Gerais_Divulgação.xls"
)

cedia_2021 <- ler_compactado(
  "../Censo SUAS 2021/6 - CENTRO DIA(1).zip",
  "Censo_SUAS_2021_Centro_Dia_Dados_Gerais_Divulgação.xls"
)

cediarh_2021 <- ler_compactado(
  "../Censo SUAS 2021/6 - CENTRO DIA(1).zip",
  "Censo_SUAS_2021_Centro_Dia_RH.xls"
)

famacol_2021 <- ler_compactado(
  "../Censo SUAS 2021/7 - FAMILIA ACOLHEDORA.zip",
  "Censo_SUAS_2021_Familia_Acolhedora_Dados_Gerais_Divulgação.xlsx"
)

famacolrh_2021 <- ler_compactado(
  "../Censo SUAS 2021/7 - FAMILIA ACOLHEDORA.zip",
  "Censo_SUAS_2021_Familia_Acolhedora_Familia_RH.xlsx"
)

posto_cadunico_2021 <- ler_compactado(
  "../Censo SUAS 2021/8 - POSTO DE CADASTRAMENTO.zip",
  "Censo_SUAS_2021_Posto_Cadastramento_Dados_Gerais_Divulgação.xlsx"
)

posto_cadunicorh_2021 <- ler_compactado(
  "../Censo SUAS 2021/8 - POSTO DE CADASTRAMENTO.zip",
  "Censo_SUAS_Posto_Cadastramento_RH.xlsx"
)

gm_2021 <- ler_compactado(
  "../Censo SUAS 2021/9 - GESTAO MUNICIPAL.zip",
  "Censo_SUAS_2021_Gestão_Municipal_Dados_Gerais_Divulgação.xlsx"
)

gmrh_2021 <- ler_compactado(
  "../Censo SUAS 2021/9 - GESTAO MUNICIPAL.zip",
  "Censo_SUAS_Gestão_Municipal_RH.xlsx"
)

ge_2021 <- ler_compactado(
  "../Censo SUAS 2021/10 - GESTAO ESTADUAL.zip",
  "Censo_SUAS_2021_Gestão_Estadual_Dados_Gerais_Divulgaçao.xlsx"
) %>%
  filter(IBGE < 53) # No arquivo tem uma linha em branco com o código do município de Fortaleza

gerh_2021 <- ler_compactado(
  "../Censo SUAS 2021/10 - GESTAO ESTADUAL.zip",
  "Censo_SUAS_2021_Gestão_Estadual_RH.xlsx"
)
# ATENÇÃO: Verificar por que no arquivo de RH de 2021 têm dados com o código do município de Fortaleza-CE, além dos dados com o código do Ceará

fmas_2021 <- ler_compactado(
  "../Censo SUAS 2021/11 - FUNDO MUNICIPAL.zip",
  "Censo_SUAS_2021_Fundo_Municipal_Dados_Gerais_Divulgação.xlsx"
)

fmasrh_2021 <- ler_compactado(
  "../Censo SUAS 2021/11 - FUNDO MUNICIPAL.zip",
  "Censo_SUAS_2021_Fundo_Municipal_RH.xlsx"
)

feas_2021 <- ler_compactado(
  "../Censo SUAS 2021/12 - FUNDO ESTADUAL.zip",
  "Censo_SUAS_2021_Fundo_Estadual_Dados_Gerais_Divulgação.xlsx"
)

feasrh_2021 <- ler_compactado(
  "../Censo SUAS 2021/12 - FUNDO ESTADUAL.zip",
  "Censo_SUAS_2021_Fundo_Estadual_RH.xlsx"
)

cmun_2021 <- ler_compactado(
  "../Censo SUAS 2021/13 - CONSELHO MUNICIPAL.zip",
  "Censo_SUAS_2021_Conselho_Municipal_Dados_Gerais_Divulgação.xlsx"
)

cmunrh_2021 <- ler_compactado(
  "../Censo SUAS 2021/13 - CONSELHO MUNICIPAL.zip",
  "Censo_SUAS_2021_Conselho_Municipal_RH.xlsx"
)

cest_2021 <- ler_compactado(
  "../Censo SUAS 2021/14 - CONSELHO ESTADUAL.zip",
  "Censo_SUAS_2021_Conselho_Estadual_Dados_Gerais_Divulgação.xlsx"
)

cestrh_2021 <- ler_compactado(
  "../Censo SUAS 2021/14 - CONSELHO ESTADUAL.zip",
  "Censo_SUAS_2021_Conselho_Estadual_RH.xlsx"
)

# ------------------------------------------------------------------------------
# Censo SUAS 2022
# ------------------------------------------------------------------------------
cras_2022 <- ler_compactado(
  "../Censo SUAS 2022/1_CRAS.rar",
  "Censo_SUAS_2022_CRAS_Dados_Gerais_Divulgação.xlsx"
)

crasrh_2022 <- ler_compactado(
  "../Censo SUAS 2022/1_CRAS.rar",
  "Censo_SUAS_2022_CRAS_RH.xlsx"
)

creas_2022 <- ler_compactado(
  "../Censo SUAS 2022/2 - CREAS.rar",
  "Censo_SUAS_ 2022_ CREAS_Dados_ Gerais.xlsx"
)

creasrh_2022 <- ler_compactado(
  "../Censo SUAS 2022/2 - CREAS.rar",
  "Censo_SUAS_ 2022_CREAS_RH.xlsx"
)

cpop_2022 <- ler_compactado(
  "../Censo SUAS 2022/3 - CENTRO POP.rar",
  "Censo_SUAS_2022_Centro_POP_dados_gerais.xlsx"
)

cpoprh_2022 <- ler_compactado(
  "../Censo SUAS 2022/3 - CENTRO POP.rar",
  "Censo_SUAS_2022_Centro_POP_RH.xlsx"
)

unac_2022 <- ler_compactado(
  "../Censo SUAS 2022/4 - UNIDADE DE ACOLHIMENTO(1).rar",
  "Censo_SUAS_2022 _ Unidades_de_Acolhimento_dados_gerais.xlsx"
)

unacrh_2022 <- ler_compactado(
  "../Censo SUAS 2022/4 - UNIDADE DE ACOLHIMENTO(1).rar",
  "Censo_SUAS_2022 _ Unidades_de_Acolhimento_RH.xlsx"
)

ceconv_2022 <- ler_compactado(
  "../Censo SUAS 2022/5 - CENTRO DE CONVIVENCIA.rar",
  "Censo_SUAS_ 2022_ Centros_de_Convivência_dados_gerais.xlsx"
)

ceconvrh_2022 <- ler_compactado(
  "../Censo SUAS 2022/5 - CENTRO DE CONVIVENCIA.rar",
  "Censo_SUAS_ 2022_ Centros_de_Convivência_RH.xlsx"
)

cedia_2022 <- ler_compactado(
  "../Censo SUAS 2022/6 - CENTRO DIA(1).rar",
  "Censo_SUAS_2022_Centro_Dia_dados_gerais.xlsx"
)

cediarh_2022 <- ler_compactado(
  "../Censo SUAS 2022/6 - CENTRO DIA(1).rar",
  "Censo_SUAS_2022_Centro_Dia_RH.xlsx"
)

famacol_2022 <- ler_compactado(
  "../Censo SUAS 2022/7 - FAMILIA ACOLHEDORA.rar",
  "Censo_SUAS_2022_Familia_Acolhedora_dados_gerais.xlsx"
)

famacolrh_2022 <- ler_compactado(
  "../Censo SUAS 2022/7 - FAMILIA ACOLHEDORA.rar",
  "Censo_SUAS_2022_Familia_Acolhedora_FAM_RH.xlsx"
)

posto_cadunico_2022 <- ler_compactado(
  "../Censo SUAS 2022/8 - POSTO DE CADASTRAMENTO.rar",
  "Censo _SUAS_ 2022_Posto_cadastramento_Dados_Gerais.xlsx"
)

posto_cadunicorh_2022 <- ler_compactado(
  "../Censo SUAS 2022/8 - POSTO DE CADASTRAMENTO.rar",
  "Censo _SUAS_ 2022_Posto_cadastramentoo_RH.xlsx"
)

gm_2022 <- ler_compactado(
  "../Censo SUAS 2022/9 - GESTÃO MUNICIPAL.rar",
  "Censo_SUAS_2022_Gestão_Municipal_dados_gerais.xlsx"
)

gmrh_2022 <- ler_compactado(
  "../Censo SUAS 2022/9 - GESTÃO MUNICIPAL.rar",
  "Censo_SUAS_2022_Gestão_Municipal_RH.xlsx"
)

ge_2022 <- ler_compactado(
  "../Censo SUAS 2022/10 - GESTAO ESTADUAL(1).rar",
  "Censo_SUAS_2022_Gestão_Estadual_Dados_gerais.xlsx"
)

gerh_2022 <- ler_compactado(
  "../Censo SUAS 2022/10 - GESTAO ESTADUAL(1).rar",
  "Censo_SUAS_2022_Gestão_Estadual_RH.xlsx"
)

fmas_2022 <- ler_compactado(
  "../Censo SUAS 2022/11 - FUNDO MUNICIPAL.rar",
  "Censo_SUAS_2022 - Fundo Municipal_dados_gerais.xlsx"
)

fmasrh_2022 <- ler_compactado(
  "../Censo SUAS 2022/11 - FUNDO MUNICIPAL.rar",
  "Censo_SUAS_2022 - Fundo Municipal_RH.xlsx"
)

feas_2022 <- ler_compactado(
  "../Censo SUAS 2022/12 - FUNDO ESTADUAL.rar",
  "Censo_SUAS_2022_ Fundo_Estadual_Dados_gerais.xlsx"
)

feasrh_2022 <- ler_compactado(
  "../Censo SUAS 2022/12 - FUNDO ESTADUAL.rar",
  "Censo_SUAS_2022_Fundo_Estadual_RH.xlsx"
)

cmun_2022 <- ler_compactado(
  "../Censo SUAS 2022/13 - CONSELHO MUNICIPAL.rar",
  "Censo_SUAS_2022_Conselho_Municipal_Dados_gerais.xlsx"
)

cmunrh_2022 <- ler_compactado(
  "../Censo SUAS 2022/13 - CONSELHO MUNICIPAL.rar",
  "Censo_SUAS_2022_Conselho_Municipal_RH.xlsx"
)

cest_2022 <- ler_compactado(
  "../Censo SUAS 2022/14 - CONSELHO ESTADUAL.rar",
  "Censo_SUAS_2022_Conselho_Estadual_dados_gerais.xlsx"
)

cestrh_2022 <- ler_compactado(
  "../Censo SUAS 2022/14 - CONSELHO ESTADUAL.rar",
  "Censo_SUAS_2022_Conselho_Estadual_RH.xlsx"
)

# ------------------------------------------------------------------------------
# Censo SUAS 2023
# ------------------------------------------------------------------------------
cras_2023 <- ler_compactado(
  "../Censo SUAS 2023/1 - CRAS(4).rar",
  "Censo_SUAS_2023_CRAS_Dados_Gerais.csv"
)

crasrh_2023 <- ler_compactado(
  "../Censo SUAS 2023/1 - CRAS(4).rar",
  "Censo_SUAS_2023_CRAS_RH.csv"
)

creas_2023 <- ler_compactado(
  "../Censo SUAS 2023/2 - CREAS(5).rar",
  "Censo_SUAS_2023_CREAS_Dados_Gerais.csv"
)

creasrh_2023 <- ler_compactado(
  "../Censo SUAS 2023/2 - CREAS(5).rar",
  "Censo_SUAS_2023_CREAS_RH.csv"
)

cpop_2023 <- ler_compactado(
  "../Censo SUAS 2023/3 - CENTRO POP(1).rar",
  "Censo_SUAS_2023_Centro_POP_Dados_Gerais.csv"
)

cpoprh_2023 <- ler_compactado(
  "../Censo SUAS 2023/3 - CENTRO POP(1).rar",
  "Censo_SUAS_2023_Centro_POP_RH.csv"
)

unac_2023 <- ler_compactado(
  "../Censo SUAS 2023/4-UNIDADE-DE-ACOLHIMENTO.zip",
  "Censo_SUAS_2023_Unidade_Acolhimento_Dados_Gerais.csv"
)

unacrh_2023 <- ler_compactado(
  "../Censo SUAS 2023/4-UNIDADE-DE-ACOLHIMENTO.zip",
  "Censo_SUAS_2023_Unidade_Acolhimento_RH.csv"
)

ceconv_2023 <- ler_compactado(
  "../Censo SUAS 2023/5 - CENTRO DE CONVIVENCIA(2).rar",
  "Censo_SUAS_2023_Centro_Convivencia_Dados_Gerais.csv"
)

ceconvrh_2023 <- ler_compactado(
  "../Censo SUAS 2023/5 - CENTRO DE CONVIVENCIA(2).rar",
  "Censo_SUAS_2023_Centro_Convivencia_RH.csv"
)

cedia_2023 <- ler_compactado(
  "../Censo SUAS 2023/6 - CENTRO DIA(4).rar",
  "Censo_SUAS_2023_Centro_Dia_Dados_Gerais.csv"
)

cediarh_2023 <- ler_compactado(
  "../Censo SUAS 2023/6 - CENTRO DIA(4).rar",
  "Censo_SUAS_2023_Centro_Dia_RH.csv"
)

famacol_2023 <- ler_compactado(
  "../Censo SUAS 2023/7 - FAMILIA ACOLHEDORA(1).rar",
  "Censo_SUAS_2023_Familia_Acolhedora_Dados_Gerais.xlsx"
)

famacolrh_2023 <- ler_compactado(
  "../Censo SUAS 2023/7 - FAMILIA ACOLHEDORA(1).rar",
  "Censo_SUAS_2023_Familia_Acolhedora_Equipe_RH.xlsx"
)

posto_cadunico_2023 <- ler_compactado(
  "../Censo SUAS 2023/8 - POSTO DE CADASTRAMENTO(1).rar",
  "Censo_SUAS_2023_ Posto_Cadastro_Unico_Dados_Gerais.csv"
)

posto_cadunicorh_2023 <- ler_compactado(
  "../Censo SUAS 2023/8 - POSTO DE CADASTRAMENTO(1).rar",
  "Censo_SUAS_2023_ Posto_Cadastro_Unico_RH.csv"
)

gm_2023 <- ler_compactado(
  "../Censo SUAS 2023/9 - GESTÃO MUNICIPAL(1).rar",
  "Censo_SUAS_2023_Gestão_Municipal_Dados_Gerais.csv"
)

gmrh_2023 <- ler_compactado(
  "../Censo SUAS 2023/9 - GESTÃO MUNICIPAL(1).rar",
  "Censo_SUAS_2023_Gestão_Municipal_RH.csv"
)

ge_2023 <- ler_compactado(
  "../Censo SUAS 2023/10 - GESTAO ESTADUAL(3).rar",
  "Censo_SUAS_2023_Gestão_Estadual_Dados_Gerais.csv"
)

gerh_2023 <- ler_compactado(
  "../Censo SUAS 2023/10 - GESTAO ESTADUAL(3).rar",
  "Censo_SUAS_2023_Gestão_Estadual_RH.csv"
)

fmas_2023 <- ler_compactado(
  "../Censo SUAS 2023/11 - FUNDO MUNICIPAL(1).rar",
  "Censo_SUAS_2023_Fundo_Municipal_Dados_Gerais.csv"
)

fmasrh_2023 <- ler_compactado(
  "../Censo SUAS 2023/11 - FUNDO MUNICIPAL(1).rar",
  "Censo_SUAS_2023_Fundo_Municipal_RH.csv"
)

feas_2023 <- ler_compactado(
  "../Censo SUAS 2023/12 - FUNDO ESTADUAL(1).rar",
  "Censo_SUAS_2023_Fundo_Estadual_Dados_Gerais.csv"
)

feasrh_2023 <- ler_compactado(
  "../Censo SUAS 2023/12 - FUNDO ESTADUAL(1).rar",
  "Censo_SUAS_2023_Fundo_Estadual_RH.csv"
)

cmun_2023 <- ler_compactado(
  "../Censo SUAS 2023/13 - CONSELHO MUNICIPAL(1).rar",
  "Censo_SUAS_2023_Conselho_Municipal_Dados_Gerais.csv"
)

cmunrh_2023 <- ler_compactado(
  "../Censo SUAS 2023/13 - CONSELHO MUNICIPAL(1).rar",
  "Censo_SUAS_2023_Conselho_Municipal_RH.csv"
)

cest_2023 <- ler_compactado(
  "../Censo SUAS 2023/14 - CONSELHO ESTADUAL(1).rar",
  "Censo_SUAS_2023_Conselho_Estadual_Dados_Gerais.csv"
)

cestrh_2023 <- ler_compactado(
  "../Censo SUAS 2023/14 - CONSELHO ESTADUAL(1).rar",
  "Censo_SUAS_2023_Conselho_Estadual_RH.csv"
)

# ------------------------------------------------------------------------------
# Censo SUAS 2024
# ------------------------------------------------------------------------------
cras_2024 <- ler_compactado(
  "../Censo SUAS 2024/1_CRAS(3).rar",
  "Censo_SUAS_2024_CRAS_Dados_Gerais.csv"
)

crasrh_2024 <- ler_compactado(
  "../Censo SUAS 2024/1_CRAS(3).rar",
  "Censo_SUAS_2024_CRAS_RH.csv"
)

creas_2024 <- ler_compactado(
  "../Censo SUAS 2024/2_CREAS(1).rar",
  "Censo_SUAS_2024_CREAS_Dados_Gerais.xlsx"
)

creasrh_2024 <- ler_compactado(
  "../Censo SUAS 2024/2_CREAS(1).rar",
  "Censo_SUAS_2024_CREAS_RH.xlsx"
)

cpop_2024 <- ler_compactado(
  "../Censo SUAS 2024/3_CENTRO POP(5).rar",
  "Censo_SUAS_2024_Centro_POP_Dados_Gerais.xlsx"
)

cpoprh_2024 <- ler_compactado(
  "../Censo SUAS 2024/3_CENTRO POP(5).rar",
  "Censo_SUAS_2024_Centro_POP_RH.xlsx"
)

unac_2024 <- ler_compactado(
  "../Censo SUAS 2024/4 - UNIDADE DE ACOLHIMENTO(5).rar",
  "Censo_SUAS_2024_Unidade_Acolhimento_Dados_Gerais.csv"
)

unacrh_2024 <- ler_compactado(
  "../Censo SUAS 2024/4 - UNIDADE DE ACOLHIMENTO(5).rar",
  "Censo_SUAS_2024_Unidade_Acolhimento_RH.csv"
)

ceconv_2024 <- ler_compactado(
  "../Censo SUAS 2024/5 - CENTRO DE CONVIVENCIA(4).rar",
  "Censo_SUAS_2024_Centro_Convivencia_Dados_Gerais.csv"
)

ceconvrh_2024 <- ler_compactado(
  "../Censo SUAS 2024/5 - CENTRO DE CONVIVENCIA(4).rar",
  "Censo_SUAS_2024_Centro_Convivencia_RH.csv"
)

cedia_2024 <- ler_compactado(
  "../Censo SUAS 2024/6_CENTRO DIA(1).rar",
  "Censo_SUAS_2024_Centro_Dia_Dados_Gerais.xlsx"
)

cediarh_2024 <- ler_compactado(
  "../Censo SUAS 2024/6_CENTRO DIA(1).rar",
  "Censo_SUAS_2024_Centro_Dia_RH.xlsx"
)

famacol_2024 <- ler_compactado(
  "../Censo SUAS 2024/7_FAMÍLIA ACOLHEDORA(1).rar",
  "Censo_SUAS_2024_Familia_Acolhedora_Dados_Gerais.xlsx"
)

famacolrh_2024 <- ler_compactado(
  "../Censo SUAS 2024/7_FAMÍLIA ACOLHEDORA(1).rar",
  "Censo_SUAS_2024_Familia_Acolhedora_RH_Equipe.xlsx"
)

posto_cadunico_2024 <- ler_compactado(
  "../Censo SUAS 2024/8_POSTO DE CADASTRAMENTO(4).rar",
  "Censo_SUAS_2024_ Posto_Cadastro_Unico_Dados_Gerais.csv"
)

posto_cadunicorh_2024 <- ler_compactado(
  "../Censo SUAS 2024/8_POSTO DE CADASTRAMENTO(4).rar",
  "Censo_SUAS_2024_ Posto_Cadastro_Unico_RH.csv"
)

gm_2024 <- ler_compactado(
  "../Censo SUAS 2024/9_GESTÃO MUNICIPAL(2).rar",
  "Censo_SUAS_2024_Gestão_Municipal_Dados_Gerais.xlsx"
)

gmrh_2024 <- ler_compactado(
  "../Censo SUAS 2024/9_GESTÃO MUNICIPAL(2).rar",
  "Censo_SUAS_2024_Gestão_Municipal_RH.xlsx"
)

ge_2024 <- ler_compactado(
  "../Censo SUAS 2024/10_GESTÃO ESTADUAL(2).rar",
  "Censo_SUAS_2024_Gestão_Estadual_Dados_Gerais.xlsx"
)

gerh_2024 <- ler_compactado(
  "../Censo SUAS 2024/10_GESTÃO ESTADUAL(2).rar",
  "Censo_SUAS_2024_Gestão_Estadual_RH.xlsx"
)

fmas_2024 <- ler_compactado(
  "../Censo SUAS 2024/11_FUNDO MUNICIPAL(1).rar",
  "Censo_SUAS_2024_Fundo_Municipal_Dados_Gerais.xlsx"
)

fmasrh_2024 <- ler_compactado(
  "../Censo SUAS 2024/11_FUNDO MUNICIPAL(1).rar",
  "Censo_SUAS_2024_Fundo_Municipal_RH.xlsx"
)

feas_2024 <- ler_compactado(
  "../Censo SUAS 2024/12_FUNDO ESTADUAL(1).rar",
  "Censo_SUAS_2024_Fundo_Estadual_Dados_Gerais.xlsx"
)

feasrh_2024 <- ler_compactado(
  "../Censo SUAS 2024/12_FUNDO ESTADUAL(1).rar",
  "Censo_SUAS_2024_Fundo_Estadual_RH.xlsx"
)

cmun_2024 <- ler_compactado(
  "../Censo SUAS 2024/13_CONSELHO MUNICIPAL(1).rar",
  "Censo_SUAS_2024_Conselho_Municipal_Dados_Gerais.xlsx"
)

cmunrh_2024 <- ler_compactado(
  "../Censo SUAS 2024/13_CONSELHO MUNICIPAL(1).rar",
  "Censo_SUAS_2024_Conselho_Municipal_RH.csv"
)

cest_2024 <- ler_compactado(
  "../Censo SUAS 2024/14_CONSELHO ESTADUAL(1).rar",
  "Censo_SUAS_2024_Conselho_Estadual_Dados_Gerais.xlsx"
)

cestrh_2024 <- ler_compactado(
  "../Censo SUAS 2024/14_CONSELHO ESTADUAL(1).rar",
  "Censo_SUAS_2024_Conselho_Estadual_RH.xlsx"
)

# ------------------------------------------------------------------------------
# Índices de desenvolvimento
# ------------------------------------------------------------------------------
idconselho_2014 <- read_excel("../ID CONSELHO/IDConselho2014_alterado_08-12-2016.xlsx")
idconselho_2015 <- read_excel("../ID CONSELHO/ID CONSELHO - 2015.xlsx")
idconselho_2016 <- read_excel("../ID CONSELHO/ID_Conselho_2016.xlsx", skip=4)
idconselho_2017 <- read_excel("../ID CONSELHO/ID CONSELHO - 2017.xlsx")
idconselho_2018 <- read_excel("../ID CONSELHO/ID CONSELHO - 2018.xlsx")
idconselho_2019 <- read_excel("../ID CONSELHO/IDCONSELHO_2019_divulgacao.xlsx", skip=4, guess_max=7)
idconselho_2020 <- read_excel("../ID CONSELHO/IDCONSELHO_2020_divulgacao.xlsx", skip=4, guess_max=12)
idconselho_2021 <- read_excel("../ID CONSELHO/IDCONSELHO_2021_divulgacao.xlsx", skip=4, guess_max=140)
idconselho_2022 <- read_excel("../ID CONSELHO/IDConselho_Municipal_2022_divulgacao.xlsx", sheet = "IDConselho_Municipal_2022_divul", skip=4)
idconselho_2023 <- read_excel("../ID CONSELHO/IDConselho_Municipal_2023_divulgacao.xlsx", skip=4)
idconselho_2024 <- read_excel("../ID CONSELHO/IDConselho_Municipal_2024_divulgacao(1).xlsx", skip=4)

idcras_2014 <- read_excel("../ID CRAS/NOVO_IDCRAS_2014_divulgação_retificado_07_10_2016.xlsx")
idcras_2015 <- read_excel("../ID CRAS/NOVO_IDCRAS_2015_divulgação_retificado_07_10_2016.xlsx")
idcras_2016 <- read_excel("../ID CRAS/IDCRAS_2016_FINAL_(01062017).xlsx", sheet = "IDCRAS 2016", skip=6)
idcras_2017 <- read_excel("../ID CRAS/IDCRAS_2017_DIVULGAÇÃO_atualizado__030523.xlsx", sheet = 2, skip=6)
idcras_2018 <- read_excel("../ID CRAS/IDCRAS_2018_DIVULGAÇÃO_atualizado_280423.xlsx", skip=6)
idcras_2019 <- read_excel("../ID CRAS/IDCRAS_2019_DIVULGAÇÃO_atualizado_280423.xlsx", skip=6)
idcras_2020 <- read_excel("../ID CRAS/IDCRAS_2020_DIVULGAÇÃO_atualizado_280423(1).xlsx", skip=6)
idcras_2021 <- read_excel("../ID CRAS/IDCRAS_2021_DIVULGAÇÃO_atulaizado_280423(1).xlsx", skip=6)
idcras_2022 <- read_excel("../ID CRAS/IDCRAS_2022_DIVULGAÇÃO_atualizado_280423(1).xlsx", skip=6)
idcras_2023 <- read_excel("../ID CRAS/IDCRAS_2023_DIVULGAÇÃO_retificado EV_260824(1).xlsx", skip=6)
idcras_2024 <- read_excel("../ID CRAS/IDCRAS_2024_DIVULGAÇÃO(1).xlsx", skip=6)

idcreas_2014 <- read_excel("../ID CREAS/IDCREAS_2014_DIVULGACAO_site.xlsx")
idcreas_2015 <- read_excel("../ID CREAS/ID_CREAS_2015_divulgacao_site.xlsx")
idcreas_2016 <- read_excel("../ID CREAS/IDCREAS_2016_DIVULGAÇÃO.xlsx", sheet = "IDCREAS 2016")
idcreas_2017 <- read_excel("../ID CREAS/IDCREAS_2017_DIVULGAÇÃO.xlsx", skip=6)
idcreas_2018 <- read_excel("../ID CREAS/IDCREAS2018_divulgacao(2).xlsx", skip=7)
idcreas_2019 <- read_excel("../ID CREAS/IDCREAS2019_divulgacao.xlsx", skip=7)
idcreas_2020 <- read_excel("../ID CREAS/IDCREAS2020_divulgacao.xlsx", skip=7)
idcreas_2021 <- read_excel("../ID CREAS/IDCREAS2021_divulgacao_retificado191022(1).xlsx", skip=7)
idcreas_2022 <- read_excel("../ID CREAS/IDCREAS2022_divulgacao_retificado290124.xlsx", skip=6)
idcreas_2023 <- read_excel("../ID CREAS/IDCREAS2023_divulgacao_retificado090824.xlsx", skip=6)

niveis_ID <- c(1, 2, 3, 4, 5)

# ------------------------------------------------------------------------------
#Número de municipios no Brasil e por região. Fonte: Anuário Estatístico do Brasil 2024, IBGE (https://anuario.ibge.gov.br/2024/territorio/divisao-territorial.html).
# ------------------------------------------------------------------------------
#c(Norte, Nordeste, Sudeste, Sul, Centro-Oeste, Brasil)
municipios_2007 <- c(449, 1793, 1668, 1188, 466, 5564)
municipios_2008 <- c(449, 1793, 1668, 1188, 466, 5564)
municipios_2009 <- c(449, 1794, 1668, 1188, 466, 5565)
municipios_2010 <- c(449, 1794, 1668, 1188, 466, 5565)
municipios_2011 <- c(449, 1794, 1668, 1188, 466, 5565)
municipios_2012 <- c(449, 1794, 1668, 1188, 466, 5565)
municipios_2013 <- c(450, 1794, 1668, 1191, 467, 5570)
municipios_2014 <- c(450, 1794, 1668, 1191, 467, 5570)
municipios_2015 <- c(450, 1794, 1668, 1191, 467, 5570)
municipios_2016 <- c(450, 1794, 1668, 1191, 467, 5570)
municipios_2017 <- c(450, 1794, 1668, 1191, 467, 5570)
municipios_2018 <- c(450, 1794, 1668, 1191, 467, 5570)
municipios_2019 <- c(450, 1794, 1668, 1191, 467, 5570)
municipios_2020 <- c(450, 1794, 1668, 1191, 467, 5570)
municipios_2021 <- c(450, 1794, 1668, 1191, 467, 5570)
municipios_2022 <- c(450, 1794, 1668, 1191, 467, 5570)
municipios_2023 <- c(450, 1794, 1668, 1191, 467, 5570) 
municipios_2024 <- c(450, 1794, 1668, 1191, 467, 5570) 
municipios_2025 <- c(450, 1794, 1668, 1191, 468, 5571) 

# ------------------------------------------------------------------------------
# População dos municípios estimada pelo IBGE
# ------------------------------------------------------------------------------
pop_municipios_2016 <- read_excel("../Estimativa População IBGE/estimativa_dou_2016_20160913.xlsx", sheet = "Municípios (limpo)")
pop_municipios_2017 <- read_excel("../Estimativa População IBGE/estimativa_dou_2017.xls", sheet = "Municípios (limpo)")
pop_municipios_2021 <- read_ods("../Estimativa População IBGE/estimativa_dou_2021.ods", sheet = "Municípios (limpo)")

f_porte_populacional = function(df, populacao){
  populacao <- enquo(populacao)
  
  df %>%
    mutate("Porte" = case_when(!! populacao <= 20000~"Pequeno I",
                               !! populacao <= 50000~"Pequeno II",
                               !! populacao <= 100000~"Médio",
                               !! populacao <= 900000~"Grande",
                               !! populacao > 900000~"Metrópole",
                               is.na(!! populacao)~"Município não especificado")) %>%
    mutate(Porte = factor(Porte, levels = c("Pequeno I",
                                            "Pequeno II",
                                            "Médio",
                                            "Grande",
                                            "Metrópole",
                                            "Município não especificado")))
}

porte_municipios <- pop_municipios_2021 %>%
  f_porte_populacional(`POPULAÇÃO ESTIMADA`) %>%
  mutate(IBGE = as.numeric(paste0(`COD. UF`, `COD. MUNIC`))) %>%
  mutate(IBGE = str_sub(IBGE, end = 6)) %>%
  select(IBGE, Porte)

