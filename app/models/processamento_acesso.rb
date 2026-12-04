# Decisão de uma leitura de catraca, identificada pela chave da leitura (#6). Guarda se o comando
# chegou à catraca, para reenviar sem novo débito.
class ProcessamentoAcesso < ApplicationRecord
  self.table_name = "processamentos_acesso"
  belongs_to :catraca
  belongs_to :aluno, class_name: "User", optional: true
  belongs_to :historico_catraca, optional: true
  belongs_to :transacao, optional: true
  validates :chave, :matricula, :data_hora, :motivo, presence: true
  validates :modo, inclusion: { in: %w[FastPass Comum] }

  # Comando que vai para a catraca.
  #
  # Argumentos:: nenhum.
  # Retorno:: +:liberar+ ou +:bloquear+.
  # Efeitos colaterais:: nenhum.
  def comando = liberado? ? :liberar : :bloquear

  # Liberado com débito feito, mas sem confirmação da catraca. É um estado próprio: mostrar
  # "ACESSO BLOQUEADO" levava o operador a ler o QR de novo, o que abre outra chave e debita a
  # refeição mais uma vez. A entrega é retomada reenviando a mesma chave.
  #
  # Argumentos:: nenhum.
  # Retorno:: +true+ ou +false+.
  # Efeitos colaterais:: nenhum.
  def entrega_pendente? = liberado? && !comando_enviado_em?

  # Texto mostrado no terminal para cada estado.
  RESULTADOS = { liberado: "ACESSO LIBERADO", pendente: "COMANDO PENDENTE",
                 bloqueado: "ACESSO BLOQUEADO" }.freeze

  # Estado da leitura para o terminal.
  #
  # Argumentos:: nenhum.
  # Retorno:: +:liberado+, +:pendente+ ou +:bloqueado+.
  # Efeitos colaterais:: nenhum.
  def estado
    return :pendente if entrega_pendente?

    liberado? ? :liberado : :bloqueado
  end

  # Texto do estado para o terminal.
  #
  # Argumentos:: nenhum.
  # Retorno:: String como "ACESSO LIBERADO".
  # Efeitos colaterais:: nenhum.
  def resultado = RESULTADOS.fetch(estado)

  # Envia o comando à catraca uma única vez. Funciona como caixa de saída: falha do dispositivo
  # pode ser tentada de novo sem novo débito, e o adaptador deduplica a mesma chave.
  #
  # Argumentos:: +dispositivo+ (opcional), o adaptador de catraca.
  # Retorno:: nenhum.
  # Efeitos colaterais:: com dispositivo disponível e catraca online, manda o comando e grava
  #                      +comando_enviado_em+.
  def enviar_comando!(dispositivo: Catracas.dispositivo)
    with_lock do
      entregar_comando(dispositivo) if pode_enviar?(dispositivo)
    end
  end

  private

  # Diz se o comando pode ir agora: ainda não foi enviado, o dispositivo está disponível e a
  # catraca continua online.
  #
  # Argumentos:: +dispositivo+, o adaptador de catraca.
  # Retorno:: +true+ ou +false+.
  # Efeitos colaterais:: nenhum.
  def pode_enviar?(dispositivo)
    !comando_enviado_em? && dispositivo.disponivel? && catraca.reload.online?
  end

  # Manda o comando ao dispositivo.
  #
  # Argumentos:: +dispositivo+, o adaptador de catraca.
  # Retorno:: nenhum.
  # Efeitos colaterais:: se o dispositivo aceitar, grava +comando_enviado_em+.
  def entregar_comando(dispositivo)
    update!(comando_enviado_em: Time.current) if dispositivo.enviar(catraca: catraca, comando: comando, evento_id: chave)
  end
end
