# Gera o PDF do relatório global de operação das catracas.
class GerarPdfRelatorioOperacao
  # Lançado quando o período filtrado não tem nenhum acesso.
  class SemOperacao < StandardError; end

  # Gera o documento completo.
  #
  # Argumento: +relatorio+ (RelatorioOperacao) já filtrado.
  # Retorno: o conteúdo binário do PDF (String).
  # Efeitos: lê as fontes DejaVu; lança +SemOperacao+ se o relatório está vazio.
  def self.executar(relatorio:)
    raise SemOperacao, "Não há operação no período informado." if
      relatorio.vazio?

    documento = Prawn::Document.new(page_size: "A4", margin: 40)
    FontePdf.aplicar(documento)
    cabecalho(documento, relatorio)
    resumo(documento, relatorio)
    tabela(documento, relatorio)
    documento.number_pages(
      "Página <page> de <total>",
      at: [ 0, 0 ],
      align: :right,
      size: 9
    )
    documento.render
  end

  # Escreve título e filtros do relatório.
  #
  # Argumentos: +documento+ (Prawn::Document) e +relatorio+.
  # Retorno: nenhum valor relevante.
  # Efeitos: escreve no documento.
  def self.cabecalho(documento, relatorio)
    documento.fill_color "073B80"
    documento.text "RU UnB", size: 22, style: :bold
    documento.text "Relatório Global de Operação", size: 17, style: :bold
    documento.fill_color "172336"
    documento.move_down 14
    linhas_do_cabecalho(relatorio).each { |linha| documento.text linha }
  end

  # Linhas com os filtros do relatório e o momento da emissão.
  #
  # Argumentos: +relatorio+.
  # Retorno: Array de String.
  # Efeitos: nenhum.
  def self.linhas_do_cabecalho(relatorio)
    [
      "Data: #{relatorio.data.strftime('%d/%m/%Y')}",
      "Turno: #{relatorio.turno}",
      "Campus: #{relatorio.campus}",
      "Emitido em: #{Time.current.strftime('%d/%m/%Y %H:%M')}"
    ]
  end

  # Escreve os totais de acessos e a arrecadação.
  #
  # Argumentos: +documento+ (Prawn::Document) e +relatorio+.
  # Retorno: nenhum valor relevante.
  # Efeitos: escreve no documento.
  def self.resumo(documento, relatorio)
    documento.move_down 18
    documento.text "Resumo operacional", size: 14, style: :bold
    linhas_do_resumo(relatorio).each { |linha| documento.text linha }
  end

  # Linhas com os totais de acessos e a arrecadação.
  #
  # Argumentos: +relatorio+.
  # Retorno: Array de String.
  # Efeitos: nenhum.
  def self.linhas_do_resumo(relatorio)
    [
      "Acessos: #{relatorio.acessos.size}",
      "Liberados: #{relatorio.liberados.size}",
      "Bloqueados: #{relatorio.bloqueados.size}",
      "Arrecadação: #{formatar_valor(relatorio.total_arrecadado)}"
    ]
  end

  # Escreve uma linha por acesso.
  #
  # Argumentos: +documento+ (Prawn::Document) e +relatorio+.
  # Retorno: nenhum valor relevante.
  # Efeitos: escreve no documento.
  def self.tabela(documento, relatorio)
    documento.move_down 18
    documento.text "Registros", size: 14, style: :bold
    relatorio.acessos.each do |acesso|
      documento.move_down 6
      documento.text linha(acesso), size: 9
    end
  end

  # Formata um acesso como linha do relatório.
  #
  # Argumento: +acesso+ (Acesso).
  # Retorno: String "data | refeição | ponto | matrícula | resultado | valor".
  # Efeitos: nenhum.
  def self.linha(acesso)
    [
      acesso.ocorrido_em.strftime("%d/%m/%Y %H:%M"),
      acesso.refeicao,
      acesso.ponto_acesso.identificador,
      acesso.matricula,
      acesso.resultado,
      formatar_valor(acesso.valor_debitado)
    ].join(" | ")
  end

  # Formata um valor em reais.
  #
  # Argumento: +valor+ numérico.
  # Retorno: String no formato "R$ 1.234,50".
  # Efeitos: nenhum.
  def self.formatar_valor(valor)
    ActiveSupport::NumberHelper.number_to_currency(
      valor,
      unit: "R$ ",
      separator: ",",
      delimiter: "."
    )
  end
end
