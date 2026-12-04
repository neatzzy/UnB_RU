# Consulta do relatório global de acessos da administração.
#
# Reúne os acessos de todas as catracas, do mais recente para o mais antigo,
# com filtro opcional por nome do restaurante e da catraca e agrupamento
# opcional por restaurante ou por catraca.
class ConsultarRelatorioGlobalAcessos
  # Como obter o nome do grupo de cada acesso, por tipo de agrupamento.
  CHAVES_DE_GRUPO = {
    "restaurante" => ->(acesso) { acesso.ponto_acesso.restaurante.nome },
    "catraca" => ->(acesso) { "#{acesso.ponto_acesso.restaurante.nome} - #{acesso.ponto_acesso.nome}" }
  }.freeze

  # Guarda os filtros da consulta; valores vazios são ignorados.
  #
  # Argumentos: +restaurante+ e +catraca+ (nomes) e +agrupar_por+
  # ("restaurante", "catraca" ou +nil+).
  # Retorno: a nova consulta.
  # Efeitos: nenhum.
  def initialize(restaurante: nil, catraca: nil, agrupar_por: nil)
    @restaurante = restaurante.presence
    @catraca = catraca.presence
    @agrupar_por = agrupar_por.presence
  end

  # Acessos que atendem aos filtros.
  #
  # Argumentos: nenhum; usa os filtros do construtor.
  # Retorno: relação de +Acesso+ ordenada do mais recente para o mais antigo,
  # com catraca e restaurante pré-carregados.
  # Efeitos: nenhum; a consulta só é executada quando a relação é lida.
  def registros
    escopo = Acesso.includes(ponto_acesso: :restaurante).mais_recentes
    if @restaurante
      escopo = escopo.joins(ponto_acesso: :restaurante).where(restaurantes: { nome: @restaurante })
    end
    if @catraca
      escopo = escopo.joins(:ponto_acesso).where(pontos_acessos: { nome: @catraca })
    end
    escopo
  end

  # Acessos filtrados, separados em grupos para a tela.
  #
  # Argumentos: nenhum; usa +agrupar_por+ do construtor.
  # Retorno: Hash cuja chave é o nome do restaurante, "Restaurante - Catraca"
  # ou "Todos" (sem agrupamento), e cujo valor é a lista de +Acesso+.
  # Efeitos: executa a consulta no banco.
  def agrupado
    lista = registros.to_a
    chave = CHAVES_DE_GRUPO[@agrupar_por]
    chave ? lista.group_by(&chave) : { "Todos" => lista }
  end
end
