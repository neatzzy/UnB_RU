# Extrato de um aluno (#3): transações de um período com os filtros da tela, paginação e os totais
# dos indicadores. Não é uma tabela do banco.
class Extrato
  # Lançamentos por página na tabela.
  POR_PAGINA = 10

  # O aluno dono do extrato e os filtros já interpretados: +data_inicial+, +data_final+, +tipo+,
  # +restaurante_id+, +metodo+ e +pagina+.
  attr_reader :aluno, :data_inicial, :data_final, :tipo, :restaurante_id, :metodo, :pagina

  # Monta o extrato com os filtros da tela. Data ausente ou inválida cai no mês corrente.
  #
  # Argumentos:: +aluno+ (User) e +filtros+ (opcional): +data_inicial+, +data_final+, +tipo+,
  #              +restaurante_id+, +metodo+ e +pagina+.
  # Retorno:: o novo Extrato.
  # Efeitos colaterais:: nenhum.
  def initialize(aluno, filtros = {})
    @aluno = aluno
    definir_periodo(filtros)
    @tipo, @restaurante_id, @metodo = filtros.values_at(:tipo, :restaurante_id, :metodo).map(&:presence)
    @pagina = [ filtros[:pagina].to_i, 1 ].max
  end

  # Transações do período, base dos indicadores.
  #
  # Argumentos:: nenhum.
  # Retorno:: relação de Transacao.
  # Efeitos colaterais:: nenhum.
  def no_periodo
    aluno.transacoes.no_periodo(data_inicial, data_final)
  end

  # Transações do período com os demais filtros, base da tabela.
  #
  # Argumentos:: nenhum.
  # Retorno:: relação de Transacao.
  # Efeitos colaterais:: nenhum.
  def filtradas
    escopo = no_periodo
    escopo = escopo.where(tipo: tipo) if tipo
    escopo = escopo.where(restaurante_id: restaurante_id) if restaurante_id
    escopo = escopo.where(metodo: metodo) if metodo
    escopo
  end

  # Lançamentos da página atual da tabela, do mais recente para o mais antigo.
  #
  # Argumentos:: nenhum.
  # Retorno:: relação de Transacao com no máximo POR_PAGINA lançamentos.
  # Efeitos colaterais:: nenhum.
  def transacoes
    filtradas.recentes.includes(:restaurante, catraca: :restaurante)
             .offset((pagina - 1) * POR_PAGINA).limit(POR_PAGINA)
  end

  # Total de lançamentos filtrados.
  #
  # Argumentos:: nenhum.
  # Retorno:: Integer.
  # Efeitos colaterais:: nenhum.
  def total_registros = filtradas.count
  # Número de páginas da tabela, no mínimo 1.
  #
  # Argumentos:: nenhum.
  # Retorno:: Integer.
  # Efeitos colaterais:: nenhum.
  def total_paginas = [ (total_registros.to_f / POR_PAGINA).ceil, 1 ].max
  # Posição do primeiro lançamento da página.
  #
  # Argumentos:: nenhum.
  # Retorno:: Integer, 0 sem lançamentos.
  # Efeitos colaterais:: nenhum.
  def primeiro_da_pagina = total_registros.zero? ? 0 : (pagina - 1) * POR_PAGINA + 1
  # Posição do último lançamento da página.
  #
  # Argumentos:: nenhum.
  # Retorno:: Integer.
  # Efeitos colaterais:: nenhum.
  def ultimo_da_pagina = [ pagina * POR_PAGINA, total_registros ].min

  # Indicador: total gasto com refeições no período.
  #
  # Argumentos:: nenhum.
  # Retorno:: BigDecimal, positivo.
  # Efeitos colaterais:: nenhum.
  def total_gasto = -no_periodo.debitos.sum(:valor)
  # Indicador: quantos débitos houve no período.
  #
  # Argumentos:: nenhum.
  # Retorno:: Integer.
  # Efeitos colaterais:: nenhum.
  def quantidade_debitos = no_periodo.debitos.count
  # Indicador: refeições no período, igual ao número de débitos.
  #
  # Argumentos:: nenhum.
  # Retorno:: Integer.
  # Efeitos colaterais:: nenhum.
  def total_refeicoes = quantidade_debitos
  # Indicador: refeições por tipo no período.
  #
  # Argumentos:: nenhum.
  # Retorno:: Hash do tipo para a quantidade.
  # Efeitos colaterais:: nenhum.
  def refeicoes_por_tipo = no_periodo.debitos.group(:tipo).order(:tipo).count
  # Indicador: total recarregado no período.
  #
  # Argumentos:: nenhum.
  # Retorno:: BigDecimal.
  # Efeitos colaterais:: nenhum.
  def total_recarregado = no_periodo.creditos.sum(:valor)
  # Indicador: quantas recargas houve no período.
  #
  # Argumentos:: nenhum.
  # Retorno:: Integer.
  # Efeitos colaterais:: nenhum.
  def quantidade_recargas = no_periodo.creditos.count

  # Opções do filtro de tipo, tiradas de todo o histórico do aluno.
  #
  # Argumentos:: nenhum.
  # Retorno:: Array de String.
  # Efeitos colaterais:: nenhum.
  def tipos_disponiveis = aluno.transacoes.distinct.order(:tipo).pluck(:tipo)
  # Opções do filtro de método, tiradas de todo o histórico do aluno.
  #
  # Argumentos:: nenhum.
  # Retorno:: Array de String.
  # Efeitos colaterais:: nenhum.
  def metodos_disponiveis = aluno.transacoes.where.not(metodo: nil).distinct.order(:metodo).pluck(:metodo)
  # Opções do filtro de restaurante: onde o aluno já teve lançamento.
  #
  # Argumentos:: nenhum.
  # Retorno:: relação de Restaurante.
  # Efeitos colaterais:: nenhum.
  def restaurantes_disponiveis = Restaurante.where(id: aluno.transacoes.select(:restaurante_id)).order(:nome)

  # Diz se algum filtro além do período está preenchido.
  #
  # Argumentos:: nenhum.
  # Retorno:: +true+ ou +false+.
  # Efeitos colaterais:: nenhum.
  def filtros_ativos? = [ tipo, restaurante_id, metodo ].any?

  # Filtros atuais, para montar os links de paginação e de exportação.
  #
  # Argumentos:: nenhum.
  # Retorno:: Hash sem os filtros vazios.
  # Efeitos colaterais:: nenhum.
  def parametros
    { data_inicial: data_inicial.iso8601, data_final: data_final.iso8601,
      tipo: tipo, restaurante_id: restaurante_id, metodo: metodo }.compact
  end

  private

  # Define o período. Data ausente ou inválida cai no mês corrente.
  #
  # Argumentos:: +filtros+, os mesmos de #initialize.
  # Retorno:: nenhum.
  # Efeitos colaterais:: define +@data_inicial+ e +@data_final+.
  def definir_periodo(filtros)
    hoje = Date.current
    @data_inicial = interpretar_data(filtros[:data_inicial]) || hoje.beginning_of_month
    @data_final = interpretar_data(filtros[:data_final]) || hoje.end_of_month
  end

  # Converte uma data dos filtros. Aceita "2024-05-01" (campo de data) e "01/05/2024".
  #
  # Argumentos:: +valor+, o texto da data.
  # Retorno:: Date, ou +nil+ com data vazia ou inválida.
  # Efeitos colaterais:: nenhum.
  def interpretar_data(valor)
    return if valor.blank?

    Date.parse(valor.to_s)
  rescue Date::Error
    nil
  end
end
