# Helpers da tela de turnos e time-frames (#16).
module TurnosHelper
  # Faixa de horário de turnos e time-frames.
  #
  # Argumentos:: +inicio+ e +fim+ (horários).
  # Retorno:: String como "11:15 - 14:15".
  # Efeitos colaterais:: nenhum.
  def faixa_de_horario(inicio, fim)
    "#{inicio.strftime('%H:%M')} - #{fim.strftime('%H:%M')}"
  end

  # Aviso mostrado antes de mudar o horário de um turno: isso apaga as janelas dele
  # (TipoRefeicao#descartar_time_frames) e, em cascata, as inscrições nelas.
  #
  # Argumentos:: +turno+.
  # Retorno:: String com quantas janelas e inscrições serão apagadas, ou +nil+ quando o turno não
  #           tem janelas.
  # Efeitos colaterais:: nenhum.
  def aviso_de_descarte(turno)
    janelas = turno.time_frames.size
    return if janelas.zero?

    inscricoes = turno.inscricoes_fastpass.count
    perdas = pluralize(janelas, "janela", plural: "janelas") + " do FastPass deste turno"
    perdas += " e #{pluralize(inscricoes, 'inscrição', plural: 'inscrições')} de alunos nelas" if inscricoes.positive?

    "Mudar o horário apaga #{perdas}. Depois será preciso gerar as janelas de novo."
  end

  # Aviso mostrado antes de gerar janelas com outra granularidade, o que apaga as janelas do turno
  # e as inscrições nelas. O turno é escolhido no próprio formulário, por isso o aviso não traz contagem.
  #
  # Argumentos:: +turnos+, todos os da tela.
  # Retorno:: String, ou +nil+ enquanto nenhum turno tem janelas.
  # Efeitos colaterais:: nenhum.
  def aviso_de_reconfiguracao(turnos)
    return unless turnos.any? { |turno| turno.time_frames.any? }

    "Se a granularidade mudar, as janelas do turno escolhido e as inscrições de alunos nelas serão apagadas, " \
      "e as janelas geradas de novo. Deseja continuar?"
  end
end
