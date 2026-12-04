# language: pt
@wip
Funcionalidade: Remoção de intervalos de tempo
    Como administrador
    Quero remover os intervalos de tempo do FastPass
    Para que os alunos só se inscrevam em intervalos de tempo que realmente existem

    Contexto:
        Dado que estou logado como admin
        E o turno de almoço vai das "11:15" às "14:15"
        E o turno de almoço tem um intervalo de tempo de "12:00" a "12:15"
        E estou na página "Turnos e Time-frames"

    # Cenários Positivos
    Cenário: Remover um intervalo de tempo
        Quando clico no botão de remover do intervalo de tempo de "12:00" a "12:15"
        E confirmo
        Então não devo ver o intervalo de tempo de "12:00" a "12:15" no turno de almoço

    # Cenários Negativos
    Cenário: Desistir no meio da remoção
        Quando clico no botão de remover do intervalo de tempo de "12:00" a "12:15"
        E cancelo
        Então devo ver o intervalo de tempo de "12:00" a "12:15" no turno de almoço

    Cenário: Intervalo de tempo com alunos inscritos
        Dado que há alunos inscritos no intervalo de tempo de "12:00" a "12:15"
        Quando clico no botão de remover do intervalo de tempo de "12:00" a "12:15"
        E confirmo
        Então devo ver o intervalo de tempo de "12:00" a "12:15" no turno de almoço
        E devo ver uma mensagem de intervalo de tempo com alunos inscritos
