# Confirmação manual do resultado do sorteio de um turno do FastPass.
#
# O administrador marca as inscrições sorteadas; as demais inscrições do turno
# ficam como não sorteadas. Depois da confirmação o resultado não pode mudar,
# e a notificação dos estudantes é agendada para uma hora antes do turno.
class ConfirmarResultadoFastpass
  # Erro de regra; a mensagem é exibida ao administrador.
  class Erro < StandardError; end

  # Registra o resultado do turno e agenda as notificações.
  #
  # Argumentos: +turno+ (+TurnoFastpass+) e +ids_sorteados+, IDs das
  # inscrições ganhadoras (texto ou número; vazio significa nenhum ganhador).
  # Retorno: o +turno+, com +sorteio_concluido_em+ preenchido.
  # Efeitos: dentro de um bloqueio do turno, grava +sorteado+ em cada
  # inscrição e a data de conclusão; agenda +NotificarResultadosFastpassJob+.
  # Lança +Erro+ se o resultado já foi confirmado, se algum ID não for de uma
  # inscrição do turno ou se algum ID não for número.
  def self.executar(turno:, ids_sorteados:)
    ids = converter_ids(ids_sorteados)
    turno.with_lock { registrar_resultado(turno, ids) }
    agendar_notificacao(turno)
    turno
  end

  # Converte os IDs recebidos do formulário em inteiros sem repetição.
  #
  # Argumentos: +ids_sorteados+, lista, valor único ou +nil+.
  # Retorno: Array de Integer.
  # Efeitos: lança +Erro+ se algum valor não for um número inteiro.
  def self.converter_ids(ids_sorteados)
    Array(ids_sorteados).map { |id| Integer(id.to_s, 10) }.uniq
  rescue ArgumentError, TypeError
    raise Erro, "Informe inscrições válidas para o sorteio."
  end

  # Grava o resultado do turno; deve rodar com o turno bloqueado.
  #
  # Argumentos: +turno+ e +ids+ das inscrições sorteadas.
  # Retorno: nenhum relevante.
  # Efeitos: marca as inscrições e conclui o sorteio; lança +Erro+ se o
  # resultado já foi confirmado ou se algum ID não pertence ao turno.
  def self.registrar_resultado(turno, ids)
    raise Erro, "O resultado deste turno já foi confirmado." if turno.sorteio_concluido_em?

    inscricoes = turno.inscricoes_fastpass.to_a
    validar_inscricoes!(inscricoes, ids)

    inscricoes.each { |inscricao| inscricao.update!(sorteado: ids.include?(inscricao.id)) }
    turno.update!(sorteio_concluido_em: Time.current)
  end

  # Confere se todos os IDs sorteados são de inscrições do turno.
  #
  # Argumentos: +inscricoes+ do turno e +ids+ sorteados.
  # Retorno: nenhum relevante.
  # Efeitos: lança +Erro+ se algum ID não pertencer ao turno.
  def self.validar_inscricoes!(inscricoes, ids)
    raise Erro, "Inscrição de outro turno ou inexistente." unless (ids - inscricoes.map(&:id)).empty?
  end

  # Agenda a notificação do resultado para uma hora antes do turno.
  #
  # Argumentos: +turno+.
  # Retorno: o job enfileirado.
  # Efeitos: enfileira +NotificarResultadosFastpassJob+ no Solid Queue.
  def self.agendar_notificacao(turno)
    NotificarResultadosFastpassJob.set(wait_until: turno.inicio_em - 1.hour).perform_later(turno.id)
  end

  private_class_method :converter_ids, :registrar_resultado, :validar_inscricoes!, :agendar_notificacao
end
