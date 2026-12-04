# Criação das faixas de horário de um turno do FastPass pela administração.
class FaixasFastpassController < ApplicationController
  include GravaERedireciona

  before_action :exigir_administrador

  # POST /admin/turnos_fastpass/:turnos_fastpass_id/faixas_fastpass
  #
  # Adiciona uma faixa ao turno.
  # Argumentos: +params[:turnos_fastpass_id]+, +params[:inicio]+ e
  # +params[:fim]+ ("HH:MM").
  # Retorno: redireciona à listagem de turnos com aviso de sucesso ou com os
  # erros de validação (sobreposição, fora do turno, horário inválido); 404 se
  # o turno não existir.
  # Efeitos: grava a faixa se for válida.
  def create
    turno = TurnoFastpass.find(params[:turnos_fastpass_id])
    faixa = turno.faixas_fastpass.build(inicio: params[:inicio], fim: params[:fim])

    gravar_e_redirecionar(faixa, turnos_fastpass_index_path, "Faixa adicionada com sucesso!")
  end
end
