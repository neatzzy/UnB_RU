# language: pt

Funcionalidade: Autenticação do estudante
  Como estudante que já possui uma conta
  Quero entrar no sistema usando minha matrícula e senha
  Para acessar novamente os serviços da minha conta.

  Contexto:
    Dado que a data atual é 16/10/2026

  Cenário: Entrar com matrícula e senha corretas
    Dado que tenho uma conta de estudante cadastrada
    Quando informo minha matrícula e senha corretas
    E solicito a entrada como estudante
    Então devo ser autenticado na minha conta de estudante
    E devo ser direcionado à página inicial
    E devo visualizar a opção de sair da conta

  Cenário: Recusar entrada com senha incorreta
    Dado que tenho uma conta de estudante cadastrada
    Quando informo minha matrícula com uma senha incorreta
    E solicito a entrada como estudante
    Então não devo ser autenticado como estudante
    E devo permanecer na página de login do estudante
    E devo ver a mensagem "Matrícula ou senha incorreta."

  Cenário: Recusar entrada com matrícula não cadastrada
    Dado que não existe conta de estudante com a matrícula "241020804"
    Quando informo a matrícula "241020804" e uma senha no login do estudante
    E solicito a entrada como estudante
    Então não devo ser autenticado como estudante
    E devo permanecer na página de login do estudante
    E devo ver a mensagem "Matrícula ou senha incorreta."

  Esquema do Cenário: Recusar login com campos obrigatórios vazios
    Dado que tenho uma conta de estudante cadastrada
    Quando envio o login do estudante com matrícula "<matricula>" e senha "<senha>"
    Então não devo ser autenticado como estudante
    E devo permanecer na página de login do estudante
    E devo ver a mensagem "Matrícula e senha são obrigatórias."

    Exemplos:
      | matricula | senha      |
      |           | Teste@1234 |
      | 241020803 |            |
      |           |            |

  Cenário: Encerrar a sessão e proteger a área do estudante
    Dado que tenho uma conta de estudante cadastrada
    E que entrei na minha conta de estudante
    Quando solicito a saída da conta de estudante
    Então minha sessão de estudante deve ser encerrada
    E não devo acessar a área do estudante sem entrar novamente

  Cenário: Estudante autenticado não acessa a área do funcionário
    Dado que tenho uma conta de estudante cadastrada
    E que entrei na minha conta de estudante
    Quando tento abrir a área do funcionário
    Então devo ser enviado ao login do funcionário
    E minha sessão de estudante deve continuar ativa
