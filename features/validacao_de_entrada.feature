# language: pt
# issue 6

Funcionalidade: Validar a entrada pela catraca comum do RU
  Como aplicação de controle
  Quero validar a matrícula e, quando a refeição for cobrada, conferir o saldo
  Para liberar passagens autorizadas e cobrar a refeição no momento do acesso

  Contexto:
    Dado que o valor da refeição do RU é de R$ 2,50

  Esquema do Cenário: Liberar a catraca e debitar a refeição quando há saldo suficiente
    Dado que o estudante "Cleiton" possui a matrícula "251024222" e um saldo de R$ <saldo inicial>
    Quando o sistema lê a identificação da matrícula "251024222"
    Então a catraca deve ser liberada
    E o saldo da conta do estudante "Cleiton" deve ser atualizado para R$ <saldo final>

    Exemplos:
      | saldo inicial | saldo final |
      | 15,00         | 12,50       |
      | 2,50          | 0,00        |

  Cenário: Bloquear a catraca sem debitar quando o saldo é insuficiente
    Dado que o estudante "Cleiton" possui a matrícula "251024222" e um saldo de R$ 2,00
    Quando o sistema lê a identificação da matrícula "251024222"
    Então a catraca deve permanecer bloqueada
    E o sistema deve exibir a mensagem "Saldo insuficiente"
    E nenhum valor deve ser debitado da conta

  Cenário: Bloquear a catraca quando a matrícula não está cadastrada
    Dado que não existe conta cadastrada com a matrícula "251024222"
    Quando o sistema lê a identificação da matrícula "251024222"
    Então a catraca deve permanecer bloqueada
    E o sistema deve exibir a mensagem "Matrícula não encontrada"
    E nenhum valor deve ser debitado
