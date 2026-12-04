# language: pt
Funcionalidade: Login como estudante
    Como um estudante frequente
    Eu quero entrar na minha conta
    Para que eu possa ver meu saldo e meu extrato e entrar no restaurante

    Contexto:
        Dado que existem estudantes
        E que estou na página "Autenticação do Estudante"

    # Cenários positivos
    Cenário: Entrar corretamente em uma conta existente
        Dado que conheço um estudante
        Quando preencho "student-user" com os dados que conheço
        E preencho "student-pass" com os dados que conheço
        E clico no botão de login
        Então devo estar autenticado
        E devo estar na página "Portal do Estudante"
        E devo ver meu saldo

    # Cenários negativos
    Cenário: Matrícula de estudante inválida
        Quando preencho "student-user" incorretamente
        E preencho "student-pass" corretamente
        E clico no botão de login
        Então devo estar na página "Autenticação do Estudante"
        E devo ver uma mensagem de matrícula inválida

    Cenário: Senha incorreta
        Dado que conheço um estudante
        Quando preencho "student-user" com os dados que conheço
        E preencho "student-pass" com dados desconhecidos
        E clico no botão de login
        Então devo estar na página "Autenticação do Estudante"
        E devo ver uma mensagem de credenciais incorretas

    Cenário: Matrícula de estudante inexistente
        Dado que conheço todos os estudantes
        Quando preencho "student-user" com dados desconhecidos
        E preencho "student-pass" corretamente
        E clico no botão de login
        Então devo estar na página "Autenticação do Estudante"
        E devo ver uma mensagem de credenciais incorretas
