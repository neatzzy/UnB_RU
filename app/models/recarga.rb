# Recarga de saldo do aluno (#2), de 1 a 50 refeições, por PIX ou cartão. O saldo só muda quando
# o pagamento é aprovado.
class Recarga < ApplicationRecord
  belongs_to :aluno, class_name: "User", inverse_of: :recargas
  belongs_to :transacao, optional: true

  enum :status, { pendente: "pendente", aprovada: "aprovada", recusada: "recusada" }, default: :pendente
  validates :chave, presence: true, uniqueness: true
  validates :metodo, inclusion: { in: %w[PIX Cartão] }
  validate :quantidade_valida
  before_validation :calcular_valor, on: :create

  # Confirma o pagamento com o provedor. É idempotente: só cobra se a recarga ainda estiver
  # pendente, e só o adaptador do servidor decide o resultado.
  #
  # Argumentos:: +provedor+ (opcional), o adaptador de pagamento.
  # Retorno:: a própria recarga.
  # Efeitos colaterais:: aprovada, credita o saldo do aluno e cria a Transacao; recusada, grava o
  #                      status. Sem resposta do provedor, continua pendente.
  def confirmar!(provedor: Pagamentos.provedor)
    with_lock do
      aplicar_resultado(provedor.cobrar(chave: chave, valor: valor, metodo: metodo)) if pendente?
    end
    self
  end

  private

  # Aplica a resposta do provedor. Sem resposta (+:pendente+), a recarga continua esperando nova confirmação.
  #
  # Argumentos:: +resultado+ (+:aprovado+, +:recusado+ ou +:pendente+).
  # Retorno:: nenhum.
  # Efeitos colaterais:: aprovado, ver #creditar!; recusado, grava o status +recusada+.
  def aplicar_resultado(resultado)
    case resultado
    when :aprovado then creditar!
    when :recusado then update!(status: :recusada)
    end
  end

  # Credita a recarga no saldo do aluno.
  #
  # Argumentos:: nenhum.
  # Retorno:: nenhum.
  # Efeitos colaterais:: aumenta o saldo do aluno, cria a transação de crédito e marca a recarga como aprovada.
  def creditar!
    aluno.with_lock do
      aluno.update!(saldo: aluno.saldo + valor)
      update!(status: :aprovada, transacao: registrar_credito)
    end
  end

  # Crédito que aparece no extrato do aluno.
  #
  # Argumentos:: nenhum.
  # Retorno:: a Transacao criada.
  # Efeitos colaterais:: grava a transação.
  def registrar_credito
    aluno.transacoes.create!(data_hora: Time.current, tipo: "Recarga de Saldo", valor: valor, metodo: metodo)
  end

  # Validação: a quantidade é um número inteiro entre 1 e 50.
  #
  # Argumentos:: nenhum.
  # Retorno:: nenhum.
  # Efeitos colaterais:: fora disso, adiciona o erro em <tt>errors[:base]</tt>.
  def quantidade_valida
    unless quantidade_before_type_cast.to_s.match?(/\A\d+\z/) && quantidade.between?(1, 50)
      errors.add(:base, "Informe uma quantidade entre 1 e 50 refeições")
    end
  end

  # Callback +before_validation+ na criação: o valor é a quantidade vezes a tarifa de referência
  # (TarifaRefeicao.referencia).
  #
  # Argumentos:: nenhum.
  # Retorno:: nenhum.
  # Efeitos colaterais:: preenche +valor+.
  def calcular_valor
    self.valor = quantidade.to_i * TarifaRefeicao.referencia
  end
end
