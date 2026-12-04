# language: pt
@wip
Funcionalidade: Gerenciamento de Turnos e Intervalos de Tempo
    Como administrador
    Quero criar quantos intervalos de tempo (time-frames) para o FastPass eu desejar,
    para qualquer refeição e com qualquer duração,
    para que eu possa organizar a distribuição dos FastPasses.

    Contexto:
        Dado que estou logado como admin
        E estou na página "Turnos e Time-frames"
        E o turno de almoço vai das "11:15" às "14:15"

    # Cenários Positivos
    Esquema do Cenário: Criar um intervalo de tempo para o FastPass
        Quando eu crio um intervalo de tempo para o almoço, de "<início>" a "<fim>"
        E clico no botão de salvar configuração
        Então devo ver o intervalo de tempo de "<início>" a "<fim>" no turno de almoço

        Exemplos:
            | início | fim   |
            | 11:30  | 11:45 |
            | 12:00  | 12:40 |
            | 11:15  | 14:15 |

    Cenário: Criar vários intervalos de tempo no mesmo turno
        Quando eu crio um intervalo de tempo para o almoço, de "11:30" a "11:45"
        E crio um intervalo de tempo para o almoço, de "12:00" a "12:30"
        E clico no botão de salvar configuração
        Então devo ver 2 intervalos de tempo no turno de almoço

    # Cenários Negativos
    Esquema do Cenário: Intervalo de tempo inválido
        Quando eu crio um intervalo de tempo para o almoço, de "<início>" a "<fim>"
        E clico no botão de salvar configuração
        Então devo ver uma mensagem de intervalo de tempo inválido

        Exemplos:
            | início | fim   | motivo                         |
            | 10:00  | 10:30 | fora do turno de almoço        |
            | 14:00  | 14:30 | termina após o turno de almoço |
            | 12:30  | 12:00 | termina antes de começar       |
            | 12:00  | 12:00 | duração zero                   |
