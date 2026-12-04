# Operações sobre os horários +inicio+ e +fim+ de turnos e faixas do FastPass.
#
# Os horários são guardados como texto no formato "HH:MM". Este módulo os
# converte para minutos desde a meia-noite e compara dois intervalos.
# É incluído por +TurnoFastpass+ e +FaixaFastpass+.
module HorarioEmMinutos
  extend ActiveSupport::Concern

  # Horário de início em minutos desde a meia-noite.
  #
  # Argumentos: nenhum; usa o atributo +inicio+ ("HH:MM").
  # Retorno: Integer (ex.: "11:30" vira 690).
  # Efeitos: nenhum.
  def inicio_minutos
    converter_para_minutos(inicio)
  end

  # Horário de fim em minutos desde a meia-noite.
  #
  # Argumentos: nenhum; usa o atributo +fim+ ("HH:MM").
  # Retorno: Integer.
  # Efeitos: nenhum.
  def fim_minutos
    converter_para_minutos(fim)
  end

  # Indica se o fim vem depois do início.
  #
  # Argumentos: nenhum; exige +inicio+ e +fim+ preenchidos.
  # Retorno: +true+ se a duração for positiva; +false+ se for zero ou negativa.
  # Efeitos: nenhum.
  def horario_crescente?
    fim_minutos > inicio_minutos
  end

  # Indica se este intervalo contém inteiramente o +outro+.
  #
  # Argumentos: +outro+, objeto que responde a +inicio_minutos+ e +fim_minutos+.
  # Retorno: +true+ se o +outro+ começa e termina dentro deste intervalo.
  # Efeitos: nenhum.
  def abrange?(outro)
    inicio_minutos <= outro.inicio_minutos && fim_minutos >= outro.fim_minutos
  end

  # Indica se este intervalo e o +outro+ têm algum minuto em comum.
  #
  # Intervalos que apenas se encostam (um termina quando o outro começa) não
  # se sobrepõem.
  # Argumentos: +outro+, objeto que responde a +inicio_minutos+ e +fim_minutos+.
  # Retorno: +true+ se houver sobreposição.
  # Efeitos: nenhum.
  def sobrepoe?(outro)
    inicio_minutos < outro.fim_minutos && fim_minutos > outro.inicio_minutos
  end

  private

  # Converte um horário "HH:MM" em minutos desde a meia-noite.
  #
  # Argumentos: +horario+, texto no formato "HH:MM".
  # Retorno: Integer.
  # Efeitos: nenhum.
  def converter_para_minutos(horario)
    horas, minutos = horario.to_s.split(":").map(&:to_i)
    (horas * 60) + minutos
  end
end
