# Executa pela fila a verificação dos PIX vencidos.
class CancelarPixExpiradosJob < ActiveJob::Base
  queue_as :default

  # Chama o serviço que cancela PIX pendentes fora do prazo.
  # Não recebe argumentos.
  # Retorna: o resultado de CancelarPixExpirados.executar.
  # O serviço atualiza as recargas vencidas no banco, sem alterar o saldo.
  def perform
    CancelarPixExpirados.executar
  end
end
