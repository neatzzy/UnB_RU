# language: pt
Funcionalidade: Login como admin
    Como um administrador
    Eu quero entrar na minha conta
    Para que eu possa administrar restaurantes, catracas e relatórios

    Contexto:
        Dado que existem admins
        E que estou na página "Autenticação de Admin"

    # Cenários positivos
    Cenário: Login de admin válido
        Dado que conheço um admin
        Quando preencho "admin-user" com os dados que conheço
        E preencho "admin-pass" com os dados que conheço
        E clico no botão de login
        Então devo estar autenticado
        E devo estar na página "Gestão de Restaurantes e Catracas"

    # Cenários negativos
    Cenário: Matrícula de admin inválida
        Quando preencho "admin-user" incorretamente
        E preencho "admin-pass" corretamente
        E clico no botão de login
        Então devo estar na página "Autenticação de Admin"
        E devo ver uma mensagem de matrícula inválida

    Cenário: Senha incorreta
        Dado que conheço um admin
        Quando preencho "admin-user" corretamente
        E preencho "admin-pass" incorretamente
        E clico no botão de login
        Então devo estar na página "Autenticação de Admin"
        E devo ver uma mensagem de credenciais incorretas

    Cenário: Matrícula de admin inexistente
        Dado que conheço todos os admins
        Quando preencho "admin-user" com dados desconhecidos
        E preencho "admin-pass" corretamente
        E clico no botão de login
        Então devo estar na página "Autenticação de Admin"
        E devo ver uma mensagem de credenciais incorretas
