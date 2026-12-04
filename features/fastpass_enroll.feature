# language: pt
@wip
Funcionalidade: Inscrição no FastPass
    Como estudante
    Eu quero me inscrever no programa gratuito do FastPass escolhendo uma janela por refeição, para entrar mais rápido no restaurante

    Contexto:
        Dado que sou um estudante
        E que estou na página "Sorteio e Gestão do FastPass"

    # Cenários positivos
    Cenário: Tentar entrar no sorteio do café da manhã (sem inscrição)
        Dado que são 04:45
        Quando escolho um restaurante válido
        E escolho uma janela válida
        E clico no botão de entrar no FastPass
        Então devo ver uma mensagem de inscrição no FastPass realizada

    # Cenários negativos
    Cenário: Tentar entrar no sorteio do café da manhã (já inscrito)
        Dado que são 05:02
        E que já estou inscrito no sorteio do FastPass
        Quando escolho um restaurante válido
        E escolho uma janela válida
        E clico no botão de entrar no FastPass
        Então devo ver uma mensagem de já inscrito no sorteio do FastPass

    Cenário: Tentar entrar no sorteio do café da manhã (depois do sorteio)
        Dado que é depois do sorteio do café da manhã e antes do início do café da manhã
        Quando escolho um restaurante válido
        E escolho uma janela válida
        E clico no botão de entrar no FastPass
        Então devo ver uma mensagem de sorteio do FastPass encerrado

    Cenário: Tentar entrar no sorteio do café da manhã (bloqueado por perder um FastPass)
        Dado que são 04:45
        E que perdi um FastPass nas últimas 24 horas sem liberar a minha vaga
        Quando escolho um restaurante válido
        E escolho uma janela válida
        E clico no botão de entrar no FastPass
        Então devo ver uma mensagem de FastPass bloqueado por 24 horas
