# language: pt
@wip
Funcionalidade: Passe FastPass
    Como um estudante que foi contemplado no sorteio do FastPass
    Quero visualizar meu passe FastPass e liberar minha vaga caso não possa comparecer
    Para saber quando e por onde entrar, e para que outro estudante possa utilizar a vaga

    Contexto:
        Dado que estou logado como estudante
        E possuo um passe FastPass para o almoço
        E estou na página "Sorteio e Gestão do FastPass"

    # Cenários Positivos
    Cenário: Visualizar meu passe FastPass
        Então devo ver o horário do meu FastPass
        E devo ver a catraca designada para o meu FastPass
        E devo ver o código QR do meu FastPass

    Cenário: Liberar minha vaga
        Quando clico no botão para liberar minha vaga
        Então devo ver uma mensagem confirmando a liberação da vaga do FastPass
        E não devo mais ver o código QR do meu FastPass

    # Cenários Negativos
    Cenário: Perder o horário agendado sem liberar a vaga
        Dado que o horário do meu FastPass já passou
        E não utilizei o meu passe FastPass
        Então devo ver uma mensagem informando que o FastPass está bloqueado por 24 horas
