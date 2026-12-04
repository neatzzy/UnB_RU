# language: pt
Funcionalidade: Controle de acesso básico
    Como a aplicação
    Eu quero verificar se um estudante tem saldo suficiente antes de permitir a entrada
    Para que então eu possa debitá-lo

    Contexto:
        Dado que sou a aplicação
        E que existem estudantes com saldo suficiente
        E que existem estudantes sem saldo suficiente

    # Cenários positivos
    Cenário: Debitar estudante com saldo
        Quando verifico um estudante com saldo suficiente
        Então devo enviar uma mensagem de acesso liberado
        E o saldo do estudante deve ter uma refeição a menos
        E o extrato do estudante deve mostrar uma entrada de refeição

    # Cenários negativos
    Cenário: Bloquear estudante sem saldo
        Quando verifico um estudante sem saldo suficiente
        Então devo enviar uma mensagem de bloqueio de estudante
        E o saldo do estudante não deve mudar
        E o extrato do estudante não deve mostrar entradas

    Cenário: Bloquear estudantes não cadastrados
        Quando verifico um estudante não cadastrado
        Então devo enviar uma mensagem de estudante não cadastrado
