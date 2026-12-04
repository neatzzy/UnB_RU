# language: pt
# História de usuário: https://github.com/neatzzy/UnB_RU/issues/8

Funcionalidade: Gestão de restaurantes e catracas
  Como administrador
  Quero cadastrar os restaurantes e as catracas de cada um
  Para que os funcionários possam selecioná-las ao iniciar a operação

  Regras: restaurantes e catracas usam IDs de 1 a 6; todo restaurante é
  cadastrado com uma catraca inicial; uma catraca pertence a um só restaurante.

  Contexto:
    Dado que estou autenticado como administrador
    E que estou na gestão de restaurantes

  @feliz
  Cenário: Cadastrar restaurante com a catraca inicial
    Quando cadastro o restaurante 1 "RU Central" com a catraca inicial 1
    Então devo ver a mensagem "Restaurante cadastrado com sucesso!"
    E o restaurante 1 "RU Central" deve aparecer com as catracas "1 - Catraca 1"

  @feliz
  Cenário: Cadastrar outra catraca em um restaurante existente
    Dado que existe o restaurante 1 "RU Central" com a catraca 1
    Quando cadastro a catraca 2 "Catraca Norte" no restaurante "RU Central"
    Então devo ver a mensagem "Catraca cadastrada com sucesso!"
    E o restaurante 1 "RU Central" deve aparecer com as catracas "1 - Catraca 1, 2 - Catraca Norte"

  @triste
  Cenário: Recusar restaurante com ID já cadastrado
    Dado que existe o restaurante 1 "RU Central" com a catraca 1
    Quando cadastro o restaurante 1 "RU Norte" com a catraca inicial 2
    Então devo ver a mensagem "O restaurante já existe"
    E o restaurante "RU Norte" não deve ser cadastrado
    E a catraca 2 não deve ser cadastrada

  @triste
  Cenário: Recusar catraca com ID já cadastrado
    Dado que existe o restaurante 1 "RU Central" com a catraca 1
    Quando cadastro a catraca 1 "Catraca Repetida" no restaurante "RU Central"
    Então devo ver a mensagem "A catraca já existe"
    E o restaurante 1 "RU Central" deve aparecer com as catracas "1 - Catraca 1"

  @triste
  Esquema do Cenário: Recusar restaurante com ID fora do intervalo de 1 a 6
    Quando cadastro o restaurante <id> "RU Teste" com a catraca inicial 1
    Então devo ver a mensagem "O ID é inválido"
    E o restaurante "RU Teste" não deve ser cadastrado

    Exemplos:
      | id |
      | 0  |
      | 7  |

  @triste
  Esquema do Cenário: Recusar catraca inicial com ID fora do intervalo de 1 a 6
    Quando cadastro o restaurante 1 "RU Teste" com a catraca inicial <id>
    Então devo ver a mensagem "O ID é inválido"
    E o restaurante "RU Teste" não deve ser cadastrado

    Exemplos:
      | id |
      | 0  |
      | 7  |

  @triste
  Cenário: Recusar catraca inicial que já pertence a outro restaurante
    Dado que existe o restaurante 1 "RU Central" com a catraca 1
    Quando cadastro o restaurante 2 "RU Norte" com a catraca inicial 1
    Então devo ver a mensagem "A catraca já está sendo utilizada"
    E o restaurante "RU Norte" não deve ser cadastrado
    E o restaurante 1 "RU Central" deve aparecer com as catracas "1 - Catraca 1"

  @triste
  Cenário: Recusar restaurante sem catraca inicial
    Quando cadastro o restaurante 1 "RU Central" sem catraca inicial
    Então devo ver a mensagem "O restaurante precisa de uma catraca"
    E o restaurante "RU Central" não deve ser cadastrado

  @triste
  Cenário: Recusar a remoção de restaurante com catracas
    Dado que existe o restaurante 1 "RU Central" com a catraca 1
    Quando removo o restaurante "RU Central"
    Então devo ver a mensagem "Não é possível remover um restaurante com catracas associadas."
    E o restaurante 1 "RU Central" deve aparecer com as catracas "1 - Catraca 1"

  @triste
  Cenário: Impedir a gestão de restaurantes por funcionário comum
    Quando entro como funcionário comum e tento abrir a gestão de restaurantes
    Então devo ver a mensagem "Faça login como administrador para continuar."
    E não devo ver a gestão de restaurantes
