# Cancela os PIX pendentes cujo prazo já terminou.
class CancelarPixExpirados
  # Procura e cancela os PIX vencidos.
  # Não recebe argumentos.
  # Retorna: quantidade de registros atualizados.
  # No banco: altera a situação e updated_at, sem mudar o saldo.
  def self.executar
    Recarga
      .where(forma_pagamento: "pix", situacao: "pendente")
      .where("expira_em <= ?", Time.current)
      .update_all(
        situacao: "cancelada",
        updated_at: Time.current
      )
  end
end
