module Estudante
  # Inscrição do aluno logado numa janela do FastPass (#13).
  class InscricoesFastpassController < BaseController
    before_action :exigir_aluno

    # Inscreve o aluno na janela escolhida, para hoje.
    #
    # Argumentos:: nenhum; lê <tt>params[:time_frame_id]</tt>.
    # Retorno:: nenhum.
    # Efeitos colaterais:: grava a inscrição e redireciona para o FastPass com aviso de sucesso. Sem
    #                      janela escolhida, com as inscrições do turno encerradas ou com outra
    #                      inscrição no turno, redireciona com o alerta do motivo.
    def create
      time_frame = TimeFrame.find_by(id: params[:time_frame_id])
      return redirect_to(fastpass_path, alert: "Escolha um horário") unless time_frame

      inscricao = current_user.inscricoes_fastpass.new(time_frame: time_frame, data: Date.current)
      redirect_to fastpass_path, **resultado_da_inscricao(inscricao)
    end

    # Cancela uma inscrição do aluno logado; a de outro aluno dá 404. Depois do sorteio, ou na última
    # hora antes do turno, o resultado fica valendo (InscricaoFastpass#cancelavel?). A regra fica
    # aqui, e não num callback do model, para não travar o descarte em cascata quando o admin muda o
    # horário do turno.
    #
    # Argumentos:: nenhum; lê <tt>params[:id]</tt>.
    # Retorno:: nenhum.
    # Efeitos colaterais:: apaga a inscrição e redireciona com "Inscrição cancelada". Se não puder
    #                      cancelar, redireciona com o alerta.
    def destroy
      inscricao = current_user.inscricoes_fastpass.find(params[:id])

      if inscricao.cancelavel?
        inscricao.destroy!
        redirect_to fastpass_path, notice: "Inscrição cancelada"
      else
        redirect_to fastpass_path, alert: "O sorteio já foi realizado. Não é possível cancelar esta inscrição"
      end
    end

    private

    # Tenta a inscrição e monta a mensagem do flash. Na última hora antes do turno o resultado já
    # saiu, e quem se inscrevesse não poderia cancelar.
    #
    # Argumentos:: +inscricao+, ainda não gravada.
    # Retorno:: Hash com +notice:+ ou +alert:+.
    # Efeitos colaterais:: grava a inscrição quando ela é aceita.
    def resultado_da_inscricao(inscricao)
      if inscricao.resultado_liberado?
        { alert: "As inscrições para o #{inscricao.time_frame.tipo_refeicao.nome} de hoje já foram encerradas" }
      elsif salvar(inscricao)
        { notice: "Inscrição no sorteio realizada com sucesso" }
      else
        { alert: inscricao.errors.full_messages.to_sentence }
      end
    end

    # Grava a inscrição. Dois envios ao mesmo tempo passam os dois pela validação; o índice único do
    # banco barra o segundo, que recebe a mesma mensagem da validação.
    #
    # Argumentos:: +inscricao+.
    # Retorno:: +true+ se gravou, +false+ se não.
    # Efeitos colaterais:: grava a inscrição. Com duplicata, adiciona +:ja_inscrito_no_turno+ em
    #                      <tt>errors[:base]</tt>.
    def salvar(inscricao)
      inscricao.save
    rescue ActiveRecord::RecordNotUnique
      inscricao.errors.add(:base, :ja_inscrito_no_turno, turno: inscricao.time_frame.tipo_refeicao.nome)
      false
    end
  end
end
