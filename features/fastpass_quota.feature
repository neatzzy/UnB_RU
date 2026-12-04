# language: pt
Funcionalidade: Cotas do FastPass
    Como administrador
    Eu quero definir quantas vagas de FastPass cada janela de horário oferece
    Para que o sorteio não dê mais passes do que as catracas aguentam

    Contexto:
        Dado que estou logado como admin
        E que a catraca do FastPass atende 40 estudantes a cada 15 minutos
        E que o turno do almoço tem uma janela de "12:00" até "12:15"
        E que estou na página "Vagas e Cotas FastPass"

    # Cenários positivos
    Cenário: Definir a cota de uma janela
        Quando defino a cota da janela de "12:00" até "12:15" como "40"
        E clico no botão de aplicar cotas ao próximo sorteio
        Então devo ver uma cota de "40" passes na janela de "12:00" até "12:15"

    Cenário: Voltar às cotas padrão
        Dado que a janela de "12:00" até "12:15" tem uma cota de "10" passes
        Quando clico no botão de redefinir padrões
        Então devo ver a cota padrão na janela de "12:00" até "12:15"

    Cenário: O sorteio dá no máximo a cota
        Dado que a janela de "12:00" até "12:15" tem uma cota de "2" passes
        E que 3 estudantes entraram no sorteio da janela de "12:00" até "12:15"
        Quando o sorteio acontece
        Então 2 estudantes devem ganhar um FastPass na janela de "12:00" até "12:15"

    # Cenários negativos
    Esquema do Cenário: Cota inválida
        Quando defino a cota da janela de "12:00" até "12:15" como "<cota>"
        E clico no botão de aplicar cotas ao próximo sorteio
        Então devo ver uma mensagem de cota inválida

        Exemplos:
            | cota | motivo                                |
            | 0    | menos de uma vaga                     |
            | -5   | negativa                              |
            | abc  | não é um número                       |
            | 41   | acima da capacidade segura da catraca |
