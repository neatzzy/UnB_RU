# Configuração dos turnos do FastPass pela administração. As faixas de cada
# turno são criadas em +FaixasFastpassController+.
class TurnosFastpassController < ApplicationController
  include GravaERedireciona

  before_action :exigir_administrador

  # GET /admin/turnos_fastpass
  #
  # Lista os turnos, do mais recente para o mais antigo, com suas faixas, e
  # exibe os formulários de turno, faixa e resultado do sorteio.
  # Argumentos: nenhum.
  # Retorno: renderiza +index+.
  # Efeitos: nenhum no banco.
  def index
    @turnos = TurnoFastpass.includes(:faixas_fastpass).order(data: :desc, inicio: :asc)
  end

  # POST /admin/turnos_fastpass
  #
  # Define o horário de um turno em uma data.
  # Argumentos: +params[:data]+, +params[:tipo_refeicao]+, +params[:inicio]+
  # e +params[:fim]+ ("HH:MM").
  # Retorno: redireciona à listagem com aviso de sucesso ou com os erros de
  # validação (horário inválido, turno já configurado para a data etc.).
  # Efeitos: grava o turno se for válido.
  def create
    turno = TurnoFastpass.new(
      data: params[:data],
      tipo_refeicao: params[:tipo_refeicao],
      inicio: params[:inicio],
      fim: params[:fim]
    )

    gravar_e_redirecionar(turno, turnos_fastpass_index_path, "Turno configurado com sucesso!")
  end
end
