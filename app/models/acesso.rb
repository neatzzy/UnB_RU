# Tentativa de entrada registrada em um ponto de acesso (catraca).
#
# Guarda a matrícula digitada, a refeição, o resultado ("Liberado" ou
# "Bloqueado"), o motivo do bloqueio e o valor debitado.
class Acesso < ApplicationRecord
  # Resultados possíveis de uma tentativa.
  RESULTADOS = %w[Liberado Bloqueado].freeze
  # Refeições servidas pelo RU.
  REFEICOES = %w[Café Almoço Jantar].freeze

  belongs_to :ponto_acesso
  belongs_to :user, optional: true

  validates :matricula, :ocorrido_em, :refeicao, :resultado,
    presence: true
  validates :resultado, inclusion: { in: RESULTADOS }
  validates :refeicao, inclusion: { in: REFEICOES }
  validates :valor_debitado, numericality: {
    greater_than_or_equal_to: 0
  }

  # Ordena do acesso mais recente ao mais antigo.
  scope :mais_recentes, -> { order(ocorrido_em: :desc, id: :desc) }
  # Filtra os acessos do dia informado (+data+).
  scope :na_data, ->(data) { where(ocorrido_em: data.all_day) }
  # Filtra pela refeição (+turno+); "Todos" não filtra.
  scope :do_turno, ->(turno) {
    turno == "Todos" ? all : where(refeicao: turno)
  }
  # Filtra pelos pontos de acesso do +campus+ informado.
  scope :do_campus, ->(campus) {
    joins(:ponto_acesso).where(pontos_acessos: { campus: campus })
  }

  # Indica se a entrada foi liberada.
  #
  # Argumentos: nenhum.
  # Retorno: +true+ se o resultado é "Liberado"; senão +false+.
  # Efeitos: nenhum.
  def liberado?
    resultado == "Liberado"
  end
end
