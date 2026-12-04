module Admin
  # Gestão dos turnos (tipos de refeição) e dos time-frames do FastPass (#16). A edição acontece
  # na própria página da lista, por isso edit e update renderizam +index+.
  class TurnosController < BaseController
    before_action :carregar_turnos
    before_action :carregar_turno_em_edicao, only: %i[edit update]

    # Lista os turnos com os horários e as janelas do FastPass.
    #
    # Argumentos:: nenhum.
    # Retorno:: nenhum.
    # Efeitos colaterais:: renderiza a lista.
    def index
    end

    # Abre a edição de horário de um turno. Não existe tela própria: o formulário aparece na lista.
    #
    # Argumentos:: nenhum; lê <tt>params[:id]</tt>.
    # Retorno:: nenhum.
    # Efeitos colaterais:: renderiza a lista com o formulário do turno.
    def edit
      render :index
    end

    # Atualiza o horário de início e de fim do turno.
    #
    # Argumentos:: nenhum; lê <tt>params[:id]</tt> e <tt>params[:tipo_refeicao]</tt>.
    # Retorno:: nenhum.
    # Efeitos colaterais:: grava o horário e redireciona para a lista com aviso de sucesso. Mudar o
    #                      horário apaga as janelas do turno e as inscrições nelas. Se for inválido,
    #                      renderiza a lista com o erro e status 422.
    def update
      if @turno_em_edicao.update(turno_params)
        redirect_to admin_turnos_path, notice: "Turno atualizado com sucesso"
      else
        flash.now[:alert] = "Não foi possível atualizar o turno"
        render :index, status: :unprocessable_entity
      end
    end

    # Gera as janelas do FastPass de um turno com a granularidade e a tolerância informadas.
    #
    # Argumentos:: nenhum; lê <tt>params[:configuracao]</tt> (+id+, +granularidade_minutos+ e
    #              +tolerancia_minutos+).
    # Retorno:: nenhum.
    # Efeitos colaterais:: grava a configuração, recria as janelas se a granularidade mudou (apagando
    #                      as inscrições nas antigas) e redireciona para a lista com aviso de sucesso.
    #                      Se for inválida, renderiza a lista com o erro e status 422.
    def configurar_time_frames
      dados = params.expect(configuracao: [ :id, :granularidade_minutos, :tolerancia_minutos ])
      @turno_de_referencia = TipoRefeicao.find(dados[:id])

      if @turno_de_referencia.configurar_time_frames(granularidade: dados[:granularidade_minutos],
                                                     tolerancia: dados[:tolerancia_minutos])
        redirect_to admin_turnos_path, notice: "Time-frames gerados com sucesso"
      else
        flash.now[:alert] = "Não foi possível gerar os time-frames"
        render :index, status: :unprocessable_entity
      end
    end

    private

    # Carrega os turnos direto do banco: a lista mostra sempre os horários salvos, mesmo quando o
    # turno em edição tem valores inválidos ainda não gravados.
    #
    # Argumentos:: nenhum.
    # Retorno:: Array de TipoRefeicao, em ordem de horário.
    # Efeitos colaterais:: define +@turnos+.
    def carregar_turnos
      @turnos = TipoRefeicao.includes(:time_frames).em_ordem
    end

    # Carrega o turno da URL para edit e update.
    #
    # Argumentos:: nenhum; lê <tt>params[:id]</tt>.
    # Retorno:: o TipoRefeicao.
    # Efeitos colaterais:: define +@turno_em_edicao+. Id inexistente responde 404.
    def carregar_turno_em_edicao
      @turno_em_edicao = TipoRefeicao.find(params[:id])
    end

    # Campos aceitos do formulário de horário.
    #
    # Argumentos:: nenhum; lê <tt>params[:tipo_refeicao]</tt>.
    # Retorno:: os parâmetros +hora_inicio+ e +hora_fim+.
    # Efeitos colaterais:: nenhum.
    def turno_params
      params.expect(tipo_refeicao: [ :hora_inicio, :hora_fim ])
    end
  end
end
