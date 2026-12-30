library(quarto)

# 1. Encontra automaticamente todas as pastas publicacao-20xx
pastas_livros <- list.dirs(path = ".", full.names = FALSE, recursive = FALSE)
pastas_livros <- grep("^publicacao-\\d{4}$", pastas_livros, value = TRUE)

# 2. Renderiza cada publicação na sua pasta padrão (_book)
for (pasta in pastas_livros) {
  message("Renderizando: ", pasta, "...")
  quarto_render(input = pasta, as_job = FALSE)
}

# 3. Renderiza o portal principal por último (copia os _book para _site)
message("Renderizando o portal principal...")
quarto_render(input = ".", as_job = FALSE)

message("Concluído! Portal e publicações atualizados em _site.")
