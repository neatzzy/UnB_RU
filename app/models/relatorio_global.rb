# Consulta do Relatório Global de Acessos (#9), usada pela tela e pelo PDF (#12).
class RelatorioGlobal
  include ActiveModel::Model
  include ActiveModel::Attributes

  attribute :restaurante_id, :integer
  attribute :catraca_id, :integer
  attribute :data_inicial, :date
  attribute :data_final, :date
  attribute :pagina, :integer, default: 1

  # Acessos por página na tela.
  POR_PAGINA = 50

  validate :periodo_em_ordem

  # Linha da consolidação por restaurante.
  Consolidacao = Struct.new(:restaurante, :acessos, :liberados, :fastpass, :arrecadacao)
  # Linha da consolidação por catraca.
  ConsolidacaoDaCatraca = Struct.new(:catraca, :acessos, :liberados, :fastpass, :arrecadacao)

  # Todos os acessos dos filtros: base dos totais e do PDF, que é o documento de auditoria.
  #
  # Argumentos:: nenhum.
  # Retorno:: relação de HistoricoCatraca, do mais recente para o mais antigo; vazia com
  #           filtros inválidos.
  # Efeitos colaterais:: nenhum.
  def acessos
    @acessos ||= consultar
  end

  # Acessos da página atual. A tela mostra uma página por vez porque o histórico cresce a
  # cada leitura de catraca.
  #
  # Argumentos:: nenhum.
  # Retorno:: relação de HistoricoCatraca com no máximo POR_PAGINA acessos.
  # Efeitos colaterais:: nenhum.
  def acessos_da_pagina
    acessos.offset((pagina_atual - 1) * POR_PAGINA).limit(POR_PAGINA)
  end

  # Página pedida, limitada às que existem.
  #
  # Argumentos:: nenhum.
  # Retorno:: Integer.
  # Efeitos colaterais:: nenhum.
  def pagina_atual = (pagina || 1).clamp(1, total_paginas)

  # Número de páginas da tela, no mínimo 1.
  #
  # Argumentos:: nenhum.
  # Retorno:: Integer.
  # Efeitos colaterais:: nenhum.
  def total_paginas = [ (total_acessos.to_f / POR_PAGINA).ceil, 1 ].max

  # Posição do primeiro acesso da página, para o "Exibindo 1-50 de 120 acessos".
  #
  # Argumentos:: nenhum.
  # Retorno:: Integer, 0 sem acessos.
  # Efeitos colaterais:: nenhum.
  def primeiro_da_pagina = total_acessos.zero? ? 0 : (pagina_atual - 1) * POR_PAGINA + 1

  # Posição do último acesso da página.
  #
  # Argumentos:: nenhum.
  # Retorno:: Integer.
  # Efeitos colaterais:: nenhum.
  def ultimo_da_pagina = [ pagina_atual * POR_PAGINA, total_acessos ].min

  # Total de acessos dos filtros, liberados e bloqueados.
  #
  # Argumentos:: nenhum.
  # Retorno:: Integer.
  # Efeitos colaterais:: nenhum.
  def total_acessos = @total_acessos ||= acessos.count

  # Refeições servidas: só os acessos liberados.
  #
  # Argumentos:: nenhum.
  # Retorno:: Integer.
  # Efeitos colaterais:: nenhum.
  def refeicoes_servidas = acessos.liberados.count

  # Acessos pelo modo FastPass, liberados ou bloqueados.
  #
  # Argumentos:: nenhum.
  # Retorno:: Integer.
  # Efeitos colaterais:: nenhum.
  def acessos_fastpass = acessos.fastpass.count

  # Soma das tarifas dos acessos liberados.
  #
  # Argumentos:: nenhum.
  # Retorno:: BigDecimal.
  # Efeitos colaterais:: nenhum.
  def arrecadacao = acessos.liberados.sum(:tarifa)

  # Totais por restaurante, em ordem alfabética.
  #
  # Argumentos:: nenhum.
  # Retorno:: Array de Consolidacao.
  # Efeitos colaterais:: nenhum.
  def consolidacao
    somas = somar_por("catracas.restaurante_id")

    Restaurante.where(id: somas.keys).order(:nome).map do |restaurante|
      Consolidacao.new(restaurante, *somas[restaurante.id])
    end
  end

  # Totais por catraca, pedidos na #9, na ordem da gestão: unidade, piso e número.
  #
  # Argumentos:: nenhum.
  # Retorno:: Array de ConsolidacaoDaCatraca.
  # Efeitos colaterais:: nenhum.
  def consolidacao_por_catraca
    somas = somar_por("historicos_catraca.catraca_id")
    catracas = Catraca.where(id: somas.keys).includes(:restaurante).joins(:restaurante)

    catracas.order("restaurantes.nome", :piso, :numero).map do |catraca|
      ConsolidacaoDaCatraca.new(catraca, *somas[catraca.id])
    end
  end

  # Restaurante do filtro.
  #
  # Argumentos:: nenhum.
  # Retorno:: Restaurante, ou +nil+ sem filtro.
  # Efeitos colaterais:: nenhum.
  def restaurante = (Restaurante.find_by(id: restaurante_id) if restaurante_id)

  # Catraca do filtro.
  #
  # Argumentos:: nenhum.
  # Retorno:: Catraca, ou +nil+ sem filtro.
  # Efeitos colaterais:: nenhum.
  def catraca = (Catraca.find_by(id: catraca_id) if catraca_id)

  # Filtros preenchidos, em texto, para repassar ao botão de exportação.
  #
  # Argumentos:: nenhum.
  # Retorno:: Hash sem +pagina+ e sem os filtros vazios.
  # Efeitos colaterais:: nenhum.
  def parametros
    attributes.except("pagina").compact.transform_values(&:to_s)
  end

  private

  # Soma os acessos agrupados por uma coluna, no banco, sem carregar os acessos.
  #
  # Argumentos:: +coluna+, como <tt>"catracas.restaurante_id"</tt>.
  # Retorno:: Hash <tt>{ id => [acessos, liberados, fastpass, arrecadação] }</tt>.
  # Efeitos colaterais:: nenhum.
  def somar_por(coluna)
    grupos = acessos.unscope(:order, :includes).group(coluna)
    parciais = somas_parciais(grupos)

    grupos.count.to_h do |id, total|
      [ id, [ total, *parciais.map { |soma| soma.fetch(id, 0) } ] ]
    end
  end

  # Liberados, FastPass e arrecadação de cada grupo, na ordem dos campos das consolidações.
  #
  # Argumentos:: +grupos+, a relação de acessos já agrupada.
  # Retorno:: Array com três Hash por id.
  # Efeitos colaterais:: nenhum.
  def somas_parciais(grupos)
    [ grupos.liberados.count, grupos.fastpass.count, grupos.liberados.sum(:tarifa) ]
  end

  # Monta a consulta dos acessos com os filtros.
  #
  # Argumentos:: nenhum.
  # Retorno:: relação de HistoricoCatraca, ou +none+ com filtros inválidos.
  # Efeitos colaterais:: nenhum.
  def consultar
    return HistoricoCatraca.none if invalid?

    consulta = HistoricoCatraca.joins(:catraca).includes(:aluno, catraca: :restaurante)
    filtrar_por_periodo(filtrar_por_local(consulta)).order(data_hora: :desc, id: :desc)
  end

  # Aplica os filtros de restaurante e de catraca, se preenchidos.
  #
  # Argumentos:: +consulta+, a relação de HistoricoCatraca.
  # Retorno:: a relação filtrada.
  # Efeitos colaterais:: nenhum.
  def filtrar_por_local(consulta)
    consulta = consulta.where(catracas: { restaurante_id: restaurante_id }) if restaurante_id
    consulta = consulta.where(catraca_id: catraca_id) if catraca_id
    consulta
  end

  # Aplica o período. As datas são inclusivas: do começo do dia inicial ao fim do dia final.
  #
  # Argumentos:: +consulta+, a relação de HistoricoCatraca.
  # Retorno:: a relação filtrada.
  # Efeitos colaterais:: nenhum.
  def filtrar_por_periodo(consulta)
    consulta = consulta.where(data_hora: data_inicial.beginning_of_day..) if data_inicial
    consulta = consulta.where(data_hora: ..data_final.end_of_day) if data_final
    consulta
  end

  # Validação: a data inicial não pode passar da final.
  #
  # Argumentos:: nenhum.
  # Retorno:: nenhum.
  # Efeitos colaterais:: com período invertido, adiciona o erro em <tt>errors[:base]</tt>.
  def periodo_em_ordem
    return unless data_inicial && data_final && data_inicial > data_final

    errors.add(:base, "A data inicial deve ser anterior à data final")
  end
end
