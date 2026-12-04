# language: pt
# issue 4

Funcionalidade: Autenticação do funcionário
  Como funcionário do restaurante
  Quero fazer login na aplicação de controle
  Para autenticar minha sessão e operar o sistema de forma segura


  Cenário: Entrar no sistema do RU como funcionário
    Dado que cadastrei um funcionário com a matrícula SIAPE "123456-7"
    Quando preencho os campos com a Matrícula SIAPE "123456-7" e a Senha de Acesso "Teste@1234"
    Então a conta da matrícula "123456-7" deve entrar na área do funcionário

  Cenário: Encerrar a sessão do funcionário
    Dado que a funcionária "Aline" está cadastrada no sistema
    E que estou autenticado no sistema do RU
    Quando solicito o encerramento da sessão
    Então minha sessão deve ser encerrada
    E não devo mais acessar funcionalidades protegidas sem realizar novo login

  Cenário: Autenticar com usuário SIGAA cadastrado
    Dado que a funcionária "Aline" está cadastrada no sistema
    E que a funcionária "Aline" possui o usuário SIGAA "aline.ru" e a senha "Teste@1234"
    Quando informo o usuário SIGAA "aline.ru" e a senha "Teste@1234"
    Então a sessão da funcionária "Aline" deve ser autenticada
    E devo poder acessar as funcionalidades protegidas

  Cenário: Impedir acesso a funcionalidades protegidas antes do login
    Dado que não estou autenticado no sistema do RU
    Quando tento acessar uma funcionalidade protegida
    Então o acesso deve ser negado

  Cenário: Recusar identificador de funcionário não cadastrado
    Dado que não existe funcionário com a matrícula SIAPE "999999-9"
    Quando informo a matrícula SIAPE "999999-9" e a senha "Teste@1234"
    Então o login deve ser recusado
    E não devo acessar funcionalidades protegidas

  Cenário: Recusar acesso com a matrícula de outro funcionário
    Dado que "Aline" está cadastrada com a matrícula SIAPE "123456-7" e senha "Teste@1234"
    E que "Bruno" está cadastrado com a matrícula SIAPE "123456-8" e senha "Outra@1234"
    Quando informo a matrícula SIAPE "123456-7" e a senha "Outra@1234"
    Então o login deve ser recusado
    E não devo acessar a conta de "Aline"

  Esquema do Cenário: Recusar autenticação com senha inválida
    Dado que há um funcionário cadastrado com a matrícula "<matricula>" e a senha "<senha_cadastrada>"
    Quando preencho os campos com a Matrícula SIAPE "<matricula>" e a Senha de Acesso "<senha_fornecida>"
    Então o login deve ser recusado
    E devo ver uma mensagem genérica de credenciais inválidas

    Exemplos:
      | matricula | senha_cadastrada | senha_fornecida |
      | 123456-7 | Teste@1234      | teste1234       |
      | 123456-7 | Teste@1234      | TESTE@123       |
      | 123456-7 | Teste@1234      | test12345       |

  Cenário: Recusar a autenticação do estudante na área do funcionário
    Dado que existe uma conta estudantil para tentar o login de funcionário
    Quando preencho os campos de login com a matrícula estudantil e com a senha de acesso
    Então o login deve ser recusado
    E devo ver uma mensagem genérica de credenciais inválidas
    E devo ver que o acesso do estudante à área do funcionário é proibido

  Esquema do Cenário: Recusar autenticação com campos obrigatórios vazios
    Dado que estou na tela de login do sistema do RU
    Quando preencho a matrícula SIAPE/SIGAA com "<matricula>" e a senha de acesso com "<senha>"
    E solicito a autenticação
    Então o sistema deve impedir o login
    E deve informar que os campos obrigatórios precisam ser preenchidos

    Exemplos:
      | matricula | senha      |
      |           | Teste@1234 |
      | 123456-7 |            |
      |           |            |

  Cenário: Funcionário comum não acessa a gestão de restaurantes
    Dado que estou autenticado como funcionário comum
    Quando tento abrir a gestão de restaurantes
    Então devo ser enviado ao login de administrador
    E minha sessão de funcionário deve continuar ativa

  Cenário: Administrador entra pelo login de funcionário e acessa a gestão
    Dado que existe uma conta de administrador para o RU
    Quando entro pelo formulário de funcionário com essa conta
    E abro a gestão de restaurantes
    Então devo acessar a gestão como administrador

  Esquema do Cenário: Recusar login quando um identificador antigo pertence a duas contas
    Dado que duas contas antigas compartilham o identificador "123456-7"
    Quando tento entrar como funcionário com o identificador "123456-7" e senha "<senha>"
    Então o login de funcionário deve ser recusado sem criar sessão

    Exemplos:
      | senha      |
      | Teste@1234 |
      | Outra@1234 |
