# frozen_string_literal: true

# Exportacao em PDF do extrato e historico de refeicoes do estudante (Issue #11).
class ExportacaoHistorico
  # Mensagem de falha para erro na geração do PDF
  MSG_FALHA = 'Não foi possível gerar o extrato em PDF. Tente novamente mais tarde.'

  # Faixas de horário para cada tipo de refeição
  FAIXAS_REFEICAO = {
    'Café da Manhã' => 6...11,
    'Almoço' => 11...16,
    'Jantar' => 16...23
  }.freeze

  # Rótulos para os filtros
  ROTULOS_FILTROS = {
    periodo_referencia: 'Período de referência',
    tipo_refeicao: 'Tipo de refeição',
    restaurante: 'Restaurante'
  }.freeze

  # Resultado da exportacao, com o PDF e nome do arquivo ou erro e status HTTP.
  Resultado = Struct.new(:pdf, :arquivo, :erro, :status, keyword_init: true) do
    # Cria um resultado de erro sem PDF.
    # args: erro (String) com a mensagem e status (Symbol) HTTP, 422 por padrao.
    # retorna: Resultado com erro e status.
    # efeito: nenhum.
    def self.recusado(erro, status = :unprocessable_content)
      new(erro: erro, status: status)
    end

    # Indica se a exportacao foi concluida sem erros.
    # args: nenhum.
    # retorna: Boolean (true quando nao ha erro).
    # efeito: nenhum.
    def sucesso?
      erro.blank?
    end
  end

  # Agrupa recargas e refeicoes filtradas para evitar passagem repetida de pares.
  Dados = Struct.new(:recargas, :refeicoes, keyword_init: true)

  # Formata um valor numerico em reais (R$ 0,00).
  # args: valor (Numeric ou nil).
  # retorna: String formatada em moeda brasileira.
  # efeito: nenhum.
  def self.valor_br(valor)
    format('R$ %.2f', valor.to_d).tr('.', ',')
  end

  # Formata uma linha de recarga para a tabela do PDF.
  # args: recarga (Recarga).
  # retorna: String com data, metodo, valor e status.
  # efeito: nenhum.
  def self.linha_recarga(recarga)
    metodo = recarga.metodo == 'pix' ? 'PIX' : 'Cartão de crédito'
    [I18n.l(recarga.created_at, format: '%d/%m/%Y %H:%M'), metodo,
     valor_br(recarga.valor), recarga.status.capitalize].join(' | ')
  end

  # Formata uma linha de refeicao para a tabela do PDF.
  # args: acesso (Access).
  # retorna: String com data, restaurante, catraca e valor cobrado.
  # efeito: nenhum.
  def self.linha_refeicao(acesso)
    [I18n.l(acesso.occurred_at, format: '%d/%m/%Y %H:%M'), acesso.restaurant.name,
     acesso.catraca, valor_br(acesso.valor_cobrado)].join(' | ')
  end

  # Prepara a exportacao com o usuario e os filtros opcionais.
  # args: usuario (User) e filtros (Hash) com data_inicial, data_final, periodo_referencia, tipo_refeicao e restaurante.
  # retorna: instancia de ExportacaoHistorico.
  # efeito: nenhum.
  def initialize(usuario:, filtros: {})
    @usuario = usuario
    @filtros = filtros.symbolize_keys.transform_values { |valor| valor.to_s.strip.presence }.compact
  end

  # Busca o extrato filtrado e gera o documento PDF.
  # args: nenhum.
  # retorna: Resultado com pdf e nome do arquivo, ou erro com status 422/500.
  # efeito: consulta o banco de dados e registra erro no log em caso de falha na geracao.
  def call
    extrato = ExtratoHistorico.new(usuario: @usuario, data_inicial: @filtros[:data_inicial],
                                   data_final: @filtros[:data_final]).call
    return Resultado.recusado(extrato.erro) unless extrato.valido?

    dados = Dados.new(recargas: extrato.recargas, refeicoes: filtrar_refeicoes(extrato.refeicoes))
    gerar(dados)
  end

  private

  # Aplica filtros opcionais de restaurante e tipo de refeicao sobre os acessos.
  # args: refeicoes (Array de Access).
  # retorna: Array de Access filtrado.
  # efeito: nenhum.
  def filtrar_refeicoes(refeicoes)
    lista = filtrar_por_restaurante(refeicoes)
    filtrar_por_tipo_refeicao(lista)
  end

  # Filtra as refeicoes pelo nome do restaurante selecionado.
  # args: refeicoes (Array de Access).
  # retorna: Array de Access correspondente ao restaurante.
  # efeito: nenhum.
  def filtrar_por_restaurante(refeicoes)
    restaurante = @filtros[:restaurante]
    return refeicoes unless restaurante

    nome_base = restaurante.sub(/\s*\(.*\)\z/, '').strip
    refeicoes.select { |acesso| acesso.restaurant.name.casecmp?(nome_base) }
  end

  # Filtra as refeicoes pela faixa de horario do tipo de refeicao.
  # args: refeicoes (Array de Access).
  # retorna: Array de Access dentro da faixa horaria.
  # efeito: nenhum.
  def filtrar_por_tipo_refeicao(refeicoes)
    faixa = FAIXAS_REFEICAO[@filtros[:tipo_refeicao]]
    return refeicoes unless faixa

    refeicoes.select { |acesso| faixa.cover?(acesso.occurred_at.in_time_zone.hour) }
  end

  # Invoca o GeradorPdf tratando falhas internas.
  # args: dados (Dados) com recargas e refeicoes.
  # retorna: Resultado com PDF ou erro 500.
  # efeito: registra no Rails.logger em caso de excecao.
  def gerar(dados)
    Resultado.new(pdf: GeradorPdf.gerar(linhas: linhas(dados)), arquivo: "extrato_historico_#{@usuario.matricula}.pdf")
  rescue StandardError => erro # rubocop:disable Naming/RescuedExceptionsVariableName
    Rails.logger.error("falha ao gerar o pdf do extrato: #{erro.class} #{erro.message}")
    Resultado.recusado(MSG_FALHA, :internal_server_error)
  end

  # Monta todas as linhas de texto do documento PDF.
  # args: dados (Dados).
  # retorna: Array de String.
  # efeito: nenhum.
  def linhas(dados)
    cabecalho(dados) + secao_recargas(dados.recargas) + secao_refeicoes(dados.refeicoes)
  end

  # Monta o cabecalho com dados do estudante, filtros e resumo financeiro.
  # args: dados (Dados).
  # retorna: Array de String.
  # efeito: nenhum.
  def cabecalho(dados)
    refeicoes = dados.refeicoes
    total_gasto = refeicoes.sum { |acesso| acesso.valor_cobrado.to_d }
    total_recarregado = dados.recargas.select(&:aprovada?).sum(&:valor)

    ['Extrato e Histórico de Refeições', "Estudante: #{@usuario.nome} (#{@usuario.matricula})",
     *filtros_aplicados, "Total Gasto no Mês: #{ExportacaoHistorico.valor_br(total_gasto)}",
     "Refeições Realizadas: #{refeicoes.size}",
     "Total Recarregado: #{ExportacaoHistorico.valor_br(total_recarregado)}", '']
  end

  # Lista os filtros ativos para exibicao no cabecalho do PDF.
  # args: nenhum.
  # retorna: Array de String com os filtros aplicados.
  # efeito: nenhum.
  def filtros_aplicados
    linhas_filtros = ROTULOS_FILTROS.filter_map do |chave, rotulo|
      valor = @filtros[chave]
      "#{rotulo}: #{valor}" if valor
    end
    data_ini = @filtros[:data_inicial]
    data_fim = @filtros[:data_final]
    linhas_filtros << "Período: #{data_ini || '...'} a #{data_fim || '...'}" if data_ini || data_fim
    linhas_filtros
  end

  # Monta a secao de recargas do PDF.
  # args: recargas (Array de Recarga).
  # retorna: Array de String.
  # efeito: nenhum.
  def secao_recargas(recargas)
    itens = recargas.map { |recarga| self.class.linha_recarga(recarga) }
    ['Extrato de Recargas', 'Data e hora | Método | Valor | Status',
     *(itens.presence || ['Nenhuma recarga encontrada']), '']
  end

  # Monta a secao de refeicoes do PDF.
  # args: refeicoes (Array de Access).
  # retorna: Array de String.
  # efeito: nenhum.
  def secao_refeicoes(refeicoes)
    itens = refeicoes.map { |acesso| self.class.linha_refeicao(acesso) }
    ['Histórico de Refeições', 'Data e hora | Restaurante | Catraca | Valor',
     *(itens.presence || ['Nenhuma refeição encontrada'])]
  end
end