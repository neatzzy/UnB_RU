# Consulta dos acessos das catracas para o relatório global de operação.
class RelatorioOperacao
  # Filtros de turno aceitos; qualquer outro valor vira "Todos".
  TURNOS = [ "Todos", "Café", "Almoço", "Jantar" ].freeze

  # Filtros aplicados (+data+, +turno+ normalizado, +campus+) e a relação de +acessos+.
  attr_reader :data, :turno, :campus, :acessos

  # Monta a consulta filtrada.
  #
  # Argumentos: +data+ (Date), +turno+ (um dos TURNOS) e +campus+ (nome).
  # Retorno: a instância com +acessos+ do mais recente ao mais antigo.
  # Efeitos: nenhum; a consulta é preguiçosa.
  def initialize(data:, turno:, campus:)
    @data = data
    @turno = TURNOS.include?(turno) ? turno : "Todos"
    @campus = campus
    @acessos = Acesso.na_data(data)
      .do_turno(@turno)
      .do_campus(campus)
      .includes(:ponto_acesso, :user)
      .mais_recentes
  end

  # Indica se não houve operação no período.
  #
  # Argumentos: nenhum.
  # Retorno: +true+ se não há acessos.
  # Efeitos: consulta o banco.
  def vazio?
    acessos.empty?
  end

  # Acessos liberados do período.
  #
  # Argumentos: nenhum.
  # Retorno: Array de +Acesso+ liberados.
  # Efeitos: nenhum.
  def liberados
    acessos.select(&:liberado?)
  end

  # Acessos bloqueados do período.
  #
  # Argumentos: nenhum.
  # Retorno: Array de +Acesso+ bloqueados.
  # Efeitos: nenhum.
  def bloqueados
    acessos.reject(&:liberado?)
  end

  # Soma dos valores debitados nas entradas liberadas.
  #
  # Argumentos: nenhum.
  # Retorno: total (BigDecimal ou 0).
  # Efeitos: nenhum.
  def total_arrecadado
    liberados.sum(&:valor_debitado)
  end

  # Agrupa os acessos pelo nome do restaurante.
  #
  # Argumentos: nenhum.
  # Retorno: Hash { nome do restaurante => [Acesso] }.
  # Efeitos: nenhum.
  def restaurantes
    acessos.group_by { |acesso| acesso.ponto_acesso.restaurante.nome }
  end
end
