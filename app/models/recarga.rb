# Representa uma recarga salva no banco e ligada a um usuário.
# Valida os dados e agenda a verificação de vencimento do PIX.
class Recarga < ApplicationRecord
  belongs_to :user

  after_create_commit :agendar_cancelamento_pix

  validates :valor, numericality: {
    greater_than: 0,
    less_than_or_equal_to: 500
  }

  validates :forma_pagamento, inclusion: {
    in: %w[pix cartao]
  }

  validates :situacao, inclusion: {
    in: %w[pendente confirmada cancelada]
  }

  validates :codigo_pix, :expira_em,
    presence: true,
    if: :pix?

  validates :confirmada_em,
    presence: true,
    if: :confirmada?

  # Confere se a forma de pagamento é PIX.
  # Não recebe argumentos.
  # Retorna: true ou false.
  # Não altera o banco.
  def pix?
    forma_pagamento == "pix"
  end

  # Confere se a recarga está confirmada.
  # Não recebe argumentos.
  # Retorna: true ou false.
  # Não altera o banco.
  def confirmada?
    situacao == "confirmada"
  end

  # Confere se o prazo do PIX já terminou.
  # Não recebe argumentos.
  # Retorna: true ou false.
  # Não cancela a recarga nem altera o banco.
  def expirada?
    pix? && expira_em.present? && Time.current >= expira_em
  end

  private

  # Agenda a tarefa após a criação de um PIX pendente.
  # Não recebe argumentos; usa o vencimento da recarga.
  # O retorno não é utilizado pelo callback.
  # Envia a tarefa à fila para execução a partir de expira_em.
  def agendar_cancelamento_pix
    if pix? && situacao == "pendente"
      CancelarPixExpiradosJob
        .set(wait_until: expira_em)
        .perform_later
    end
  end
end
