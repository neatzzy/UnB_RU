# Inscrição do estudante no FastPass: uma inscrição gratuita por dia e turno,
# em uma faixa existente, enquanto o sorteio do turno estiver aberto.
class InscricoesFastpassController < ApplicationController
  before_action :exigir_estudante

  # GET /estudante/fastpass/inscricoes
  #
  # Lista os turnos com faixas e as inscrições do estudante, com o resultado.
  # Argumentos: nenhum.
  # Retorno: renderiza +index+.
  # Efeitos: nenhum no banco.
  def index
    @turnos = TurnoFastpass.includes(:faixas_fastpass).order(:data, :inicio)
    @inscricoes = usuario_atual.inscricoes_fastpass.includes(:turno_fastpass, :faixa_fastpass, :notificacao_fastpass)
      .order(created_at: :desc)
  end

  # POST /estudante/fastpass/inscricoes
  #
  # Inscreve o estudante na faixa escolhida.
  # Argumentos: +params[:faixa_fastpass_id]+ e +params[:turno_fastpass_id]+
  # opcional.
  # Retorno: redireciona à lista de inscrições com aviso de sucesso ou com o
  # motivo da recusa (faixa inexistente ou de outro turno, inscrição repetida,
  # sorteio já confirmado).
  # Efeitos: grava a inscrição. Não desconta saldo.
  def create
    faixa = FaixaFastpass.find_by(id: params[:faixa_fastpass_id])
    motivo = impedimento(faixa)

    if motivo
      recusar(motivo)
    else
      responder_inscricao(registrar_inscricao(faixa.turno_fastpass, faixa))
    end
  rescue ActiveRecord::RecordNotUnique
    recusar("Você já possui inscrição para este dia e turno.")
  end

  private

  # Motivo para recusar a faixa escolhida, se houver.
  #
  # Argumentos: +faixa+ encontrada ou +nil+.
  # Retorno: mensagem de recusa (faixa inexistente ou de outro turno) ou +nil+.
  # Efeitos: nenhum.
  def impedimento(faixa)
    return "A faixa escolhida não existe." unless faixa

    "A faixa não pertence ao turno escolhido." unless turno_escolhido?(faixa.turno_fastpass)
  end

  # Responde conforme a inscrição foi gravada ou não.
  #
  # Argumentos: +inscricao+ devolvida por +registrar_inscricao+.
  # Retorno: redireciona à lista com aviso de sucesso ou com os erros.
  # Efeitos: nenhum no banco.
  def responder_inscricao(inscricao)
    if inscricao.persisted?
      redirect_to inscricoes_fastpass_path, notice: "Inscrição no FastPass registrada."
    else
      recusar(inscricao.errors.full_messages.to_sentence)
    end
  end

  # Indica se a faixa pertence ao turno informado na requisição.
  #
  # Argumentos: +turno+ da faixa escolhida.
  # Retorno: +true+ se não houver turno informado ou se for o mesmo.
  # Efeitos: nenhum.
  def turno_escolhido?(turno)
    turno_id = params[:turno_fastpass_id].presence
    turno_id.nil? || turno_id.to_s == turno.id.to_s
  end

  # Cria a inscrição do estudante atual.
  #
  # Argumentos: +turno+ e +faixa+.
  # Retorno: a +InscricaoFastpass+, persistida ou com erros de validação.
  # Efeitos: grava a inscrição válida sob o mesmo bloqueio do turno usado na
  # confirmação do sorteio, para que as duas operações não se cruzem.
  def registrar_inscricao(turno, faixa)
    turno.with_lock do
      usuario_atual.inscricoes_fastpass.create(turno_fastpass: turno, faixa_fastpass: faixa)
    end
  end

  # Filtro: só estudantes autenticados acessam as inscrições.
  #
  # Argumentos: nenhum.
  # Retorno: nenhum, se for estudante; senão redireciona ao login do estudante.
  # Efeitos: nenhum no banco.
  def exigir_estudante
    return if usuario_atual&.estudante?

    redirect_to login_estudante_path,
      alert: "Você precisa se autenticar como estudante para continuar."
  end

  # Volta à lista de inscrições com o motivo da recusa.
  #
  # Argumentos: +mensagem+ exibida ao estudante.
  # Retorno: redireciona com +alert+.
  # Efeitos: nenhum no banco.
  def recusar(mensagem)
    redirect_to inscricoes_fastpass_path, alert: mensagem
  end
end
