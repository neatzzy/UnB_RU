# Job agendado para uma hora antes do turno, que entrega as notificações do
# resultado do FastPass por meio de +NotificarResultadosFastpass+.
class NotificarResultadosFastpassJob < ApplicationJob
  # Executa a entrega das notificações.
  #
  # Argumentos: +turno_id+ opcional; sem ele, processa todos os turnos.
  # Retorno: nenhum relevante.
  # Efeitos: cria notificações; ignora um turno que não existe mais.
  def perform(turno_id = nil)
    if turno_id
      turno = TurnoFastpass.find_by(id: turno_id)
      NotificarResultadosFastpass.executar(turno: turno) if turno
    else
      NotificarResultadosFastpass.executar
    end
  end
end
