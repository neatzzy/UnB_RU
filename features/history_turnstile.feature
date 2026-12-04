# language: pt
@wip
Funcionalidade: Histórico local de acessos da catraca
    Como operador
    Quero visualizar os acessos registrados na catraca que estou operando
    Para que eu possa auditar o fluxo local

    Contexto:
        Dado que existem restaurantes com catracas
        E eu sou um operador
        E tenho uma catraca
        E estou na página "Histórico Local de Acessos"

    # Cenários positivos
    Cenário: Visualizar o histórico da minha catraca
        Dado que minha catraca possui um histórico
        Então devo visualizar o histórico da minha catraca
        E devo ver os acessos mais recentes primeiro

    Cenário: Entradas bloqueadas exibem o motivo
        Dado que um estudante foi bloqueado na minha catraca por algum motivo
        Então devo visualizar um registro de entrada bloqueada na catraca
        E devo ver o motivo desse bloqueio

    # Cenários negativos
    Cenário: Catraca ainda sem registros de entrada
        Dado que minha catraca não possui histórico
        Então devo visualizar uma mensagem informando que não há histórico para a catraca