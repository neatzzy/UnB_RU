require "prawn"

# Esqueleto comum dos PDFs (ExtratoPdf e RelatorioGlobalPdf): página A4, fonte padrão, numeração
# no rodapé e textos convertidos para Windows-1252. Quem inclui o módulo implementa
# +escrever_conteudo+ usando +@pdf+ e #escrever.
module DocumentoPdf
  include ActionView::Helpers::NumberHelper

  # Margens da página em pontos: superior, direita, inferior e esquerda.
  MARGENS = [ 42, 40, 48, 40 ].freeze

  # Monta o PDF.
  #
  # Argumentos:: nenhum.
  # Retorno:: String com o conteúdo binário do PDF.
  # Efeitos colaterais:: nenhum.
  def render
    @pdf = Prawn::Document.new(page_size: "A4", margin: MARGENS)
    @pdf.font "Helvetica"
    escrever_conteudo
    @pdf.number_pages "Página <page> de <total>", at: [ 0, -22 ], align: :right, size: 9
    @pdf.render
  end

  private

  # Abre uma página nova quando não cabe mais um bloco da altura informada.
  #
  # Argumentos:: +altura+, em pontos.
  # Retorno:: nenhum.
  # Efeitos colaterais:: pode abrir uma página nova no +@pdf+.
  def garantir_espaco(altura)
    @pdf.start_new_page if @pdf.cursor < altura
  end

  # Escreve um parágrafo no documento.
  #
  # Argumentos:: +valor+, o texto; +opcoes+ do Prawn, como +size:+ e +style:+.
  # Retorno:: nenhum.
  # Efeitos colaterais:: escreve no +@pdf+.
  def escrever(valor, **opcoes)
    @pdf.text texto(valor), **opcoes
  end

  # Converte o texto para Windows-1252. As fontes padrão do PDF cobrem os acentos do português
  # nesse alfabeto; caracteres fora dele viram "?" sem interromper a exportação.
  #
  # Argumentos:: +valor+.
  # Retorno:: String em Windows-1252.
  # Efeitos colaterais:: nenhum.
  def texto(valor)
    valor.to_s.encode("Windows-1252", invalid: :replace, undef: :replace, replace: "?")
  end
end
