# Uma leitura de catraca com aluno identificado, liberada ou bloqueada. É o que o histórico local
# (#7) e o relatório global (#9) mostram.
class HistoricoCatraca < ApplicationRecord
  self.table_name = "historicos_catraca"

  belongs_to :catraca
  belongs_to :aluno, class_name: "User", inverse_of: :historicos_catraca
  has_one :processamento_acesso, dependent: :nullify

  validates :data_hora, presence: true
  validates :modo_validacao, inclusion: { in: %w[FastPass Comum] }
  validates :status, inclusion: { in: %w[Liberado Bloqueado] }
  validates :tarifa, numericality: { greater_than_or_equal_to: 0 }

  scope :liberados, -> { where(status: "Liberado") }
  scope :fastpass, -> { where(modo_validacao: "FastPass") }
end
