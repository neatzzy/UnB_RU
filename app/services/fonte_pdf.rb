# Fonte usada nos PDFs gerados pelo sistema. A DejaVu cobre acentos e
# caracteres que as fontes padrão do Prawn não exibem.
module FontePdf
  # Nome da família registrada no documento.
  NOME = "DejaVu".freeze

  # Registra e ativa a fonte DejaVu (normal e negrito) no documento.
  #
  # Argumento: +documento+ (Prawn::Document).
  # Retorno: nenhum valor relevante.
  # Efeitos: altera a fonte do documento; lê os arquivos .ttf de app/assets/fonts.
  def self.aplicar(documento)
    documento.font_families.update(
      NOME => {
        normal: caminho("DejaVuSans.ttf"),
        bold: caminho("DejaVuSans-Bold.ttf")
      }
    )
    documento.font NOME
  end

  # Monta o caminho absoluto de um arquivo de fonte.
  #
  # Argumento: +arquivo+ (nome do .ttf).
  # Retorno: caminho completo (String).
  # Efeitos: nenhum.
  def self.caminho(arquivo)
    Rails.root.join("app/assets/fonts", arquivo).to_s
  end
end
