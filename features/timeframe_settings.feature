# language: pt
@wip
Funcionalidade: Configurações dos intervalos de tempo do FastPass
    Como administrador
    Quero configurar a tolerância de atraso e a liberação antecipada do FastPass, e ativar ou desativar a tolerância
    Para que as catracas sigam as regras de pontualidade que eu escolher

    Contexto:
        Dado que estou logado como admin
        E estou na página "Turnos e Time-frames"

    # Cenários Positivos
    Cenário: Definir a tolerância de atraso e a liberação antecipada
        Quando preencho "fastpass-tolerance" com "3"
        E preencho "fastpass-early-release" com "2"
        E clico no botão de salvar configuração
        Então devo ver uma tolerância de atraso de "3" minutos
        E devo ver uma liberação antecipada de "2" minutos

    Cenário: Desativar a tolerância de atraso
        Dado que a tolerância de atraso do FastPass está ativada
        Quando desmarco a caixa de seleção da tolerância de atraso
        E clico no botão de salvar configuração
        Então devo ver a tolerância de atraso desativada

    Cenário: Ativar a tolerância de atraso
        Dado que a tolerância de atraso do FastPass está desativada
        Quando marco a caixa de seleção da tolerância de atraso
        E clico no botão de salvar configuração
        Então devo ver a tolerância de atraso ativada

    # Cenários Negativos
    Esquema do Cenário: Configuração inválida do FastPass
        Quando preencho "<campo>" com "<valor>"
        E clico no botão de salvar configuração
        Então devo ver uma mensagem de configuração inválida do FastPass

        Exemplos:
            | campo                  | valor | motivo          |
            | fastpass-tolerance     | -1    | negativo        |
            | fastpass-tolerance     | abc   | não é um número |
            | fastpass-early-release | -1    | negativo        |
            | fastpass-early-release | abc   | não é um número |
