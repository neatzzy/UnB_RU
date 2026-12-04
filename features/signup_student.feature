# language: pt
Funcionalidade: Cadastro de estudante
    Como um estudante novo
    Eu quero usar a minha matrícula para criar uma conta no sistema
    Para que eu possa ter acesso ao restaurante

    Contexto:
        Dado que estou na página "Cadastro Estudantil"

    # Cenários positivos
    Cenário: Cadastrar corretamente uma conta nova
        Quando preencho "student_user" corretamente
        E preencho "student_name" corretamente
        E preencho "student_password" corretamente
        E clico no botão de registrar
        Então devo estar cadastrado
        E devo estar na página "Portal do Estudante"
        E devo estar sem saldo

    # Cenários negativos
    Cenário: Conta já existente
        Dado que existem estudantes
        E que conheço um estudante
        Quando preencho "student_user" com os dados que conheço
        E preencho "student_name" corretamente
        E preencho "student_password" corretamente
        E clico no botão de registrar
        Então devo ver uma mensagem de estudante existente

    Esquema do Cenário: Dados inválidos
        Quando preencho "<correto1>" corretamente
        E preencho "<correto2>" corretamente
        E preencho "<incorreto>" incorretamente
        E clico no botão de registrar
        Então devo ver uma mensagem de <mensagem>

        Exemplos:
        | correto1     | correto2         | incorreto        | mensagem                     |
        | student_user | student_name     | student_password | senha muito curta            |
        | student_user | student_password | student_name     | nome do estudante está vazio |
        | student_name | student_password | student_user     | matrícula inválida           |
