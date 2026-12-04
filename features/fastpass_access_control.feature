# language: pt
@wip
Funcionalidade: Validação rigorosa de FastPass
    Como aplicação de controle
    Quero verificar se um aluno com FastPass chegou dentro do seu intervalo de tempo
    Para que eu possa permitir a entrada e debitar o saldo apenas no momento correto

    Contexto:
        Dado que a catraca está no modo FastPass
        E o administrador definiu a liberação antecipada do FastPass para "2" minutos
        E o administrador definiu a tolerância de atraso do FastPass para "3" minutos
        E a aluna "Anna" foi designada para o intervalo das "12:15" às "12:30"
        E a aluna "Anna" possui "13,50" de crédito

    # Cenários Positivos
    Cenário: Aluna chega dentro do intervalo de tempo
        Quando a aluna "Anna" escaneia seu QR Code às "12:20"
        Então a catraca deve permitir a entrada
        E a aluna "Anna" deve ficar com "9,00" de crédito

    Cenário: Aluna chega durante o período de liberação antecipada
        Quando a aluna "Anna" escaneia seu QR Code às "12:13"
        Então a catraca deve permitir a entrada

    Cenário: Aluna chega atrasada, mas dentro da tolerância de atraso
        Dado que o administrador ativou a tolerância de atraso do FastPass
        Quando a aluna "Anna" escaneia seu QR Code às "12:33"
        Então a catraca deve permitir a entrada

    # Cenários Negativos
    Cenário: Aluna chega após o intervalo de tempo
        Quando a aluna "Anna" escaneia seu QR Code às "12:36"
        Então a catraca deve bloquear a entrada
        E devo ver a mensagem de "fora do intervalo de tempo"
        E a aluna "Anna" deve continuar com "13,50" de crédito

    Cenário: Aluna chega antes do intervalo de tempo
        Quando a aluna "Anna" escaneia seu QR Code às "12:00"
        Então a catraca deve bloquear a entrada
        E devo ver a mensagem de "fora do intervalo de tempo"
        E a aluna "Anna" deve continuar com "13,50" de crédito

    Cenário: Aluna chega atrasada com a tolerância de atraso desativada
        Dado que o administrador desativou a tolerância de atraso do FastPass
        Quando a aluna "Anna" escaneia seu QR Code às "12:33"
        Então a catraca deve bloquear a entrada
        E devo ver a mensagem de "fora do intervalo de tempo"

    Cenário: Aluno sem FastPass
        Dado que o aluno "Bruno" não foi sorteado
        Quando o aluno "Bruno" escaneia o QR Code às "12:20"
        Então a catraca deve bloquear a entrada
        E devo ver a mensagem de ausência de FastPass

    Cenário: Aluno com FastPass, mas sem saldo suficiente
        Dado que a aluna "Anna" possui "0,00" de crédito
        Quando a aluna "Anna" escaneia seu QR Code às "12:20"
        Então a catraca deve bloquear a entrada
        E devo ver a mensagem de saldo insuficiente
