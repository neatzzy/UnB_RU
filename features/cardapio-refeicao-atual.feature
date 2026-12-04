# language: pt
# issue 10

Funcionalidade: Cardápio do dia
  Como estudante
  Quero consultar café da manhã, almoço e jantar a qualquer horário
  Para conhecer as opções e planejar minha ida ao RU.

  Contexto:
    Dado que a data atual é 16/10/2026

  Cenário: Visualizar as opções de uma refeição cadastrada
    Dado que existe um cardápio para a refeição atual
    Quando acesso o cardápio
    Então devo visualizar a opção padrão
    E devo visualizar a opção ovolactovegetariana
    E devo visualizar a opção vegetariana estrita

  Cenário: Consultar as três refeições fora do horário de serviço
    Dado que o horário atual é "16:00"
    Quando acesso o cardápio
    Então devo visualizar café da manhã, almoço e jantar
    E devo visualizar as opções das três refeições

  Cenário: Informar indisponibilidade quando não há refeições cadastradas nem JSON
    Dado que os dados do cardápio do dia estão indisponíveis
    Quando acesso o cardápio
    Então devo ser informado que o cardápio está temporariamente indisponível

  Cenário: Consultar o JSON semanal quando não há refeições cadastradas para hoje
    Dado que não há refeições cadastradas para hoje no banco
    E que o JSON semanal de demonstração está disponível
    E que o horário atual é "16:00"
    Quando acesso o cardápio
    Então devo visualizar café da manhã, almoço e jantar
    E devo visualizar as seguintes opções da programação semanal:
      | refeição      | padrão              | ovolactovegetariana | vegetariana estrita |
      | Café da manhã | Pão com queijo      | Cuscuz com ovo     | Cuscuz com legumes  |
      | Almoço        | Frango ao molho     | Omelete de forno   | Grão-de-bico        |
      | Jantar        | Peixe assado        | Panqueca de ricota | Ensopado de lentilha |
    E a consulta não deve cadastrar refeições no banco

  Cenário: Exibir a refeição cadastrada no banco em vez da versão semanal
    Dado que não há refeições cadastradas para hoje no banco
    E que o JSON semanal de demonstração está disponível
    E que o almoço de hoje foi cadastrado no banco com opções atualizadas
    Quando acesso o cardápio
    Então devo visualizar as opções atualizadas do almoço
    E não devo visualizar as opções antigas do almoço no JSON

  Cenário: Completar com o JSON as refeições ausentes no banco
    Dado que não há refeições cadastradas para hoje no banco
    E que o JSON semanal de demonstração está disponível
    E que o almoço de hoje foi cadastrado no banco com opções atualizadas
    Quando acesso o cardápio
    Então devo visualizar as três refeições do dia
    E devo visualizar as opções atualizadas do almoço
    E devo visualizar café da manhã e jantar do JSON semanal
    E não devo visualizar as opções antigas do almoço no JSON

  Cenário: Consultar o JSON com aviso quando a consulta ao banco falha
    Dado que o JSON semanal de demonstração está disponível
    E que a consulta das refeições no banco está indisponível
    Quando acesso o cardápio
    Então devo visualizar as três refeições do dia
    E devo visualizar aviso de que a programação vem do JSON semanal

  Cenário: Informar indisponibilidade quando banco e JSON falham
    Dado que o JSON semanal está indisponível
    E que a consulta das refeições no banco está indisponível
    Quando acesso o cardápio
    Então devo ser informado que o cardápio está temporariamente indisponível
