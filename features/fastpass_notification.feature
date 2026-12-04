# language: pt
@wip
Funcionalidade: Notificação do sorteio
    Como estudante
    Eu quero ser notificado se ganhei ou não um FastPass
    uma hora antes de as catracas abrirem para a refeição,
    para que eu possa planejar quando ir ao RU

    Contexto:
        Dado que sou um estudante

    # Cenários positivos
    Esquema do Cenário: Estudante sorteado é notificado
        Dado que entrei no sorteio do FastPass do <refeicao>
        E que fui sorteado
        Quando são <hora_da_notificacao>
        Então devo receber uma notificação de que ganhei um FastPass

        Exemplos:
            | refeicao      | abertura | hora_da_notificacao |
            | café da manhã | 07:00    | 06:00               |
            | almoço        | 11:15    | 10:15               |
            | jantar        | 17:30    | 16:30               |

    Esquema do Cenário: Estudante não sorteado é notificado
        Dado que entrei no sorteio do FastPass do <refeicao>
        E que não fui sorteado
        Quando são <hora_da_notificacao>
        Então devo receber uma notificação de que não ganhei um FastPass

        Exemplos:
            | refeicao      | abertura | hora_da_notificacao |
            | café da manhã | 07:00    | 06:00               |
            | almoço        | 11:15    | 10:15               |
            | jantar        | 17:30    | 16:30               |

    # Cenários negativos
    Cenário: Estudante não inscrito não é notificado
        Dado que não entrei no sorteio do FastPass do almoço
        Quando são 10:15
        Então não devo receber nenhuma notificação do FastPass

    Cenário: Nenhuma notificação antes da hora certa
        Dado que entrei no sorteio do FastPass do almoço
        Quando são 10:00
        Então ainda não devo receber nenhuma notificação do FastPass
