# Lançamento do extrato do aluno: débito de refeição (valor negativo) ou recarga (valor positivo).
class Transacao < ApplicationRecord
  belongs_to :aluno, class_name: "User", inverse_of: :transacoes
  belongs_to :restaurante, optional: true
  belongs_to :refeicao, optional: true
  belongs_to :catraca, optional: true

  validates :data_hora, :tipo, presence: true
  validates :valor, presence: true, numericality: true

  scope :debitos, -> { where(valor: ...0) }
  scope :creditos, -> { where(arel_table[:valor].gt(0)) }
  scope :no_periodo, ->(inicio, fim) { where(data_hora: inicio.beginning_of_day..fim.end_of_day) }
  scope :recentes, -> { order(data_hora: :desc, id: :desc) }

  # Diz se é um débito de refeição.
  #
  # Argumentos:: nenhum.
  # Retorno:: +true+ ou +false+.
  # Efeitos colaterais:: nenhum.
  def debito? = valor.negative?
  # Diz se é uma recarga.
  #
  # Argumentos:: nenhum.
  # Retorno:: +true+ ou +false+.
  # Efeitos colaterais:: nenhum.
  def recarga? = valor.positive?

  # Onde a transação aconteceu, como aparece no extrato.
  #
  # Argumentos:: nenhum.
  # Retorno:: String como "RU Darcy Ribeiro - Piso 2", só o nome do restaurante, ou "Recarga de saldo".
  # Efeitos colaterais:: nenhum.
  def local
    if catraca
      "#{catraca.restaurante.nome} - Piso #{catraca.piso}"
    elsif restaurante
      restaurante.nome
    else
      "Recarga de saldo"
    end
  end

  # Complemento do local no extrato.
  #
  # Argumentos:: nenhum.
  # Retorno:: "Catraca 04" quando houve catraca, "Crédito em carteira" para recarga, ou +nil+.
  # Efeitos colaterais:: nenhum.
  def detalhe_local
    if catraca
      format("Catraca %02d", catraca.numero)
    elsif recarga?
      "Crédito em carteira"
    end
  end
end
