# Gera o PDF com as recargas e refeições do estudante.
# Usa os dados do extrato recebido, sem fazer uma nova consulta.
class GerarPdfDoExtrato
  # Erro usado quando não há registros para exportar.
  class SemRegistros < StandardError; end

  # Inicia a geração do PDF.
  # Recebe: um ExtratoDoEstudante.
  # Retorna: o conteúdo binário do PDF.
  # Não altera o banco nem salva um arquivo em disco.
  def self.executar(extrato:)
    new(extrato: extrato).executar
  end

  # Formata um valor como moeda brasileira.
  # Recebe: um valor numérico.
  # Retorna: uma String, como "R$ 15,00".
  # Não altera o banco.
  def self.formatar_valor(valor)
    ActiveSupport::NumberHelper.number_to_currency(
      valor,
      unit: "R$ ",
      separator: ",",
      delimiter: "."
    )
  end

  # Guarda o extrato que será usado no documento.
  # Recebe: um ExtratoDoEstudante.
  # O objeto criado será usado por .executar.
  # Não altera o extrato nem o banco.
  def initialize(extrato:)
    @extrato = extrato
  end

  # Monta o PDF a partir do extrato.
  # Não recebe argumentos.
  # Retorna: o conteúdo binário do PDF.
  # Cria o documento em memória. Lança SemRegistros se o extrato estiver vazio.
  def executar
    if @extrato.vazio?
      raise SemRegistros, "Não há recargas nem refeições para exportar."
    end

    criar_documento
    escrever_cabecalho
    escrever_identificacao
    escrever_recargas
    escrever_refeicoes
    numerar_paginas

    @documento.render
  end

  private

  # Prepara o tamanho da página e a fonte compartilhada do sistema.
  # Não recebe argumentos.
  # O retorno não é utilizado; guarda o documento em @documento.
  # Cria o PDF em memória e lê os arquivos de fonte por FontePdf.
  def criar_documento
    @documento = Prawn::Document.new(
      page_size: "A4",
      margin: 40
    )

    FontePdf.aplicar(@documento)
  end

  # Escreve o nome do sistema e o título.
  # Não recebe argumentos.
  # O retorno não é utilizado.
  # Altera o conteúdo e a cor do documento em memória.
  def escrever_cabecalho
    @documento.fill_color "073B80"
    @documento.text "UnB RU", size: 22, style: :bold
    @documento.text "Extrato e histórico do estudante", size: 16
    @documento.fill_color "172336"
  end

  # Escreve nome, matrícula e horário da emissão.
  # Não recebe argumentos; usa o estudante do extrato.
  # O retorno não é utilizado.
  # Acrescenta a identificação ao documento.
  def escrever_identificacao
    @documento.move_down 20
    @documento.text "Estudante: #{@extrato.estudante.nome}"
    @documento.text "Matrícula: #{@extrato.estudante.matricula}"
    @documento.text "Emitido em: #{Time.current.strftime('%d/%m/%Y %H:%M')}"
  end

  # Escreve a seção de recargas.
  # Não recebe argumentos; usa as recargas do extrato.
  # O retorno não é utilizado.
  # Acrescenta as recargas ou a mensagem de lista vazia ao documento.
  def escrever_recargas
    escrever_secao(
      titulo: "Recargas",
      registros: @extrato.recargas,
      mensagem_vazia: "Nenhuma recarga encontrada"
    ) do |recarga|
      linha_recarga(recarga)
    end
  end

  # Escreve a seção de refeições.
  # Não recebe argumentos; usa os consumos do extrato.
  # O retorno não é utilizado.
  # Acrescenta as refeições ou a mensagem de lista vazia ao documento.
  def escrever_refeicoes
    escrever_secao(
      titulo: "Refeições",
      registros: @extrato.consumos,
      mensagem_vazia: "Nenhum histórico de refeições encontrado"
    ) do |consumo|
      linha_consumo(consumo)
    end
  end

  # Escreve uma seção com título e registros.
  # Recebe: título, registros, mensagem de lista vazia e bloco que monta cada linha.
  # O retorno não é utilizado.
  # Acrescenta o texto e os espaçamentos ao documento.
  def escrever_secao(titulo:, registros:, mensagem_vazia:)
    @documento.move_down 20
    @documento.text titulo, size: 15, style: :bold
    @documento.move_down 10

    if registros.empty?
      @documento.text mensagem_vazia
    else
      registros.each do |registro|
        @documento.text yield(registro)
        @documento.move_down 6
      end
    end
  end

  # Monta a linha de uma recarga.
  # Recebe: uma recarga confirmada.
  # Retorna: uma String com data, hora e valor.
  # Não altera o documento nem o banco.
  def linha_recarga(recarga)
    data = recarga.confirmada_em.strftime("%d/%m/%Y %H:%M")
    valor = self.class.formatar_valor(recarga.valor)

    "#{data} | #{valor}"
  end

  # Monta a linha de uma refeição.
  # Recebe: um consumo.
  # Retorna: uma String com data, hora, restaurante e valor debitado.
  # Não altera o documento nem o banco.
  def linha_consumo(consumo)
    data = consumo.ocorrido_em.strftime("%d/%m/%Y %H:%M")
    valor = self.class.formatar_valor(consumo.valor_debitado)

    "#{data} | #{consumo.restaurante} | #{valor}"
  end

  # Acrescenta a numeração das páginas.
  # Não recebe argumentos.
  # O retorno não é utilizado.
  # Altera o rodapé das páginas do documento.
  def numerar_paginas
    @documento.number_pages(
      "Página <page> de <total>",
      at: [ 0, 0 ],
      align: :right,
      size: 9
    )
  end
end
