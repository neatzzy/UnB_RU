# language: pt
@wip
Funcionalidade: Modo da catraca
    Como operador
    Eu quero alternar a minha catraca entre o modo comum e o modo exclusivo FastPass
    Para que o corredor expresso só deixe entrar estudantes com FastPass quando for preciso

    Contexto:
        Dado que existem restaurantes com catracas
        E que sou um operador
        E que eu tenho uma catraca
        E que estou na página "Terminal de Validação"

    # Cenários positivos
    Cenário: Mudar para o modo FastPass
        Dado que a refeição atual tem janelas de FastPass
        Quando clico no botão de modo FastPass
        Então a minha catraca deve estar no modo FastPass

    Cenário: Voltar para o modo comum
        Dado que a minha catraca está no modo FastPass
        Quando clico no botão de modo comum
        Então a minha catraca deve estar no modo Operando

    # Cenários negativos
    Cenário: Modo exclusivo FastPass numa refeição sem FastPass
        Dado que a refeição atual não tem janelas de FastPass
        Quando clico no botão de modo FastPass
        Então devo ver uma mensagem de refeição sem FastPass
        E a minha catraca deve estar no modo Operando
