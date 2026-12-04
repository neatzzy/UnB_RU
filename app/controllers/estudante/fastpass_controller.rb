module Estudante
  # Sorteio do FastPass: o aluno escolhe uma janela por turno (#13) e vê o resultado a partir de
  # 1 hora antes do turno (#14).
  class FastpassController < BaseController
    before_action :exigir_aluno

    # Mostra os turnos com janelas, a inscrição do aluno em cada um e os resultados já divulgados.
    #
    # Argumentos:: nenhum.
    # Retorno:: nenhum.
    # Efeitos colaterais:: renderiza a página. Com duas inscrições no mesmo turno, grava um aviso no log.
    def show
      @turnos = turnos_com_janelas
      inscricoes = inscricoes_de_hoje
      @inscricoes = inscricoes.index_by { |inscricao| inscricao.time_frame.tipo_refeicao_id }
      avisar_inscricao_duplicada(inscricoes)
      @resultados = resultados_divulgados
    end

    private

    # Turnos que têm janelas do FastPass, em ordem de horário.
    #
    # Argumentos:: nenhum.
    # Retorno:: Array de TipoRefeicao.
    # Efeitos colaterais:: nenhum.
    def turnos_com_janelas
      TipoRefeicao.where(id: TimeFrame.select(:tipo_refeicao_id)).includes(:time_frames).em_ordem
    end

    # Inscrições do aluno logado para hoje.
    #
    # Argumentos:: nenhum.
    # Retorno:: Array de InscricaoFastpass.
    # Efeitos colaterais:: nenhum.
    def inscricoes_de_hoje
      current_user.inscricoes_fastpass.where(data: Date.current).includes(time_frame: :tipo_refeicao).to_a
    end

    # Inscrições cujo resultado já foi divulgado, na ordem dos turnos.
    #
    # Argumentos:: nenhum.
    # Retorno:: Array de InscricaoFastpass.
    # Efeitos colaterais:: nenhum.
    def resultados_divulgados
      @turnos.filter_map { |turno| @inscricoes[turno.id] }.select(&:resultado_liberado?)
    end

    # A página mostra uma inscrição por turno. Se a corrida descrita em InscricaoFastpass criar duas
    # no mesmo turno, uma fica escondida, e o log deixa isso visível.
    #
    # Argumentos:: +inscricoes+, todas as de hoje.
    # Retorno:: nenhum.
    # Efeitos colaterais:: nesse caso, grava um aviso no log.
    def avisar_inscricao_duplicada(inscricoes)
      return if inscricoes.size == @inscricoes.size

      Rails.logger.warn("FastPass: aluno #{current_user.id} tem mais de uma inscrição no mesmo turno em #{Date.current}")
    end
  end
end
