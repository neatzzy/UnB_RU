# language: pt
Funcionalidade: Login como operador
    Como um operador
    Eu quero entrar na minha conta
    Para que eu possa operar as catracas

    Contexto:
        Dado que existem operadores
        E que estou na página "Autenticação do Operador"

    # Cenários positivos
    Cenário: Login de operador válido
        Dado que conheço um operador
        Quando preencho "operator-user" com os dados que conheço
        E preencho "operator-pass" com os dados que conheço
        E clico no botão de login
        Então devo estar autenticado
        E devo estar na página "Configuração de Ponto"

    # Cenários negativos
    Cenário: Matrícula de operador inválida
        Quando preencho "operator-user" incorretamente
        E preencho "operator-pass" corretamente
        E clico no botão de login
        Então devo estar na página "Autenticação do Operador"
        E devo ver uma mensagem de matrícula inválida

    Cenário: Senha incorreta
        Dado que conheço um operador
        Quando preencho "operator-user" corretamente
        E preencho "operator-pass" incorretamente
        E clico no botão de login
        Então devo estar na página "Autenticação do Operador"
        E devo ver uma mensagem de credenciais incorretas

    Cenário: Matrícula de operador inexistente
        Dado que conheço todos os operadores
        Quando preencho "operator-user" com dados desconhecidos
        E preencho "operator-pass" corretamente
        E clico no botão de login
        Então devo estar na página "Autenticação do Operador"
        E devo ver uma mensagem de credenciais incorretas
