# Confirmação do resultado do sorteio do FastPass pela administração, a
# partir da tela de turnos. A regra fica em +ConfirmarResultadoFastpass+.
class ResultadosFastpassController < ApplicationController
  before_action :exigir_administrador

  # POST /admin/turnos_fastpass/:turno_fastpass_id/resultado
  #
  # Confirma os ganhadores do turno.
  # Argumentos: +params[:turno_fastpass_id]+ e +params[:ganhadores]+ (IDs
  # das inscrições sorteadas; ausente significa nenhum ganhador).
  # Retorno: redireciona à tela de turnos com aviso de sucesso ou com a
  # mensagem da regra violada; 404 se o turno não existir.
  # Efeitos: grava o resultado e agenda as notificações.
  def create
    turno = TurnoFastpass.find(params[:turno_fastpass_id])
    ConfirmarResultadoFastpass.executar(turno: turno, ids_sorteados: params[:ganhadores])
    redirect_to turnos_fastpass_index_path, notice: "Resultado do FastPass confirmado."
  rescue ConfirmarResultadoFastpass::Erro => erro
    redirect_to turnos_fastpass_index_path, alert: erro.message
  end
end
