# language: pt
Funcionalidade: Ver qual FastPass está ativo
    Como estudante
    Eu quero ver qual FastPass está ativo, qual está aberto para entrar no sorteio, qual está inativo e qual está com uso pendente

    Contexto:
        Dado que sou um estudante
        E que estou na página "Sorteio e Gestão do FastPass"

    # Cenários positivos
    # Depois do fim da refeição, antes do resultado do sorteio
    Cenário: Café da manhã aberto, almoço inativo, jantar inativo
        Dado que é depois do fim do jantar e antes do sorteio do café da manhã
        Então devo ver o FastPass do café da manhã aberto
        E devo ver a hora do resultado do sorteio do café da manhã
        E devo ver o FastPass do almoço inativo
        E devo ver o FastPass do jantar inativo

    Cenário: Café da manhã inativo, almoço aberto, jantar inativo
        Dado que é depois do fim do café da manhã e antes do sorteio do almoço
        Então devo ver o FastPass do almoço aberto
        E devo ver a hora do resultado do sorteio do almoço
        E devo ver o FastPass do café da manhã inativo
        E devo ver o FastPass do jantar inativo

    Cenário: Café da manhã inativo, almoço inativo, jantar aberto
        Dado que é depois do fim do almoço e antes do sorteio do jantar
        Então devo ver o FastPass do jantar aberto
        E devo ver a hora do resultado do sorteio do jantar
        E devo ver o FastPass do café da manhã inativo
        E devo ver o FastPass do almoço inativo

    # Depois do resultado do sorteio, antes do início da refeição
    Cenário: Café da manhã pendente, almoço aberto, jantar inativo
        Dado que é depois do sorteio do café da manhã e antes do início do café da manhã
        Então devo ver o FastPass do almoço aberto
        E devo ver a hora do resultado do sorteio do almoço
        E devo ver o FastPass do café da manhã pendente
        E devo ver o FastPass do jantar inativo

    Cenário: Café da manhã inativo, almoço pendente, jantar aberto
        Dado que é depois do sorteio do almoço e antes do início do almoço
        Então devo ver o FastPass do jantar aberto
        E devo ver a hora do resultado do sorteio do jantar
        E devo ver o FastPass do almoço pendente
        E devo ver o FastPass do café da manhã inativo

    Cenário: Café da manhã aberto, almoço inativo, jantar pendente
        Dado que é depois do sorteio do jantar e antes do início do jantar
        Então devo ver o FastPass do café da manhã aberto
        E devo ver a hora do resultado do sorteio do café da manhã
        E devo ver o FastPass do jantar pendente
        E devo ver o FastPass do almoço inativo

    # Depois do início da refeição, antes do fim
    Cenário: Café da manhã ativo, almoço aberto, jantar inativo
        Dado que é depois do início do café da manhã e antes do fim do café da manhã
        Então devo ver o FastPass do almoço aberto
        E devo ver a hora do resultado do sorteio do almoço
        E devo ver o FastPass do café da manhã ativo
        E devo ver o FastPass do jantar inativo

    Cenário: Café da manhã inativo, almoço ativo, jantar aberto
        Dado que é depois do início do almoço e antes do fim do almoço
        Então devo ver o FastPass do jantar aberto
        E devo ver a hora do resultado do sorteio do jantar
        E devo ver o FastPass do almoço ativo
        E devo ver o FastPass do café da manhã inativo

    Cenário: Café da manhã aberto, almoço inativo, jantar ativo
        Dado que é depois do início do jantar e antes do fim do jantar
        Então devo ver o FastPass do café da manhã aberto
        E devo ver a hora do resultado do sorteio do café da manhã
        E devo ver o FastPass do jantar ativo
        E devo ver o FastPass do almoço inativo

    # Cenários negativos
    Cenário: Refeição sem janelas de FastPass
        Dado que o café da manhã não tem janelas de FastPass
        E que é depois do fim do jantar e antes do sorteio do café da manhã
        Então devo ver o FastPass do café da manhã indisponível
