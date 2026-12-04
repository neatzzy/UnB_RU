# language: pt

Funcionalidade: Consulta pública do portal do RU
  Como visitante sem conta
  Quero consultar a página inicial e o cardápio
  Para planejar minha ida ao restaurante antes de me cadastrar.

  Contexto:
    Dado que a data atual é 16/10/2026

  @feliz
  Cenário: Consultar o portal e o cardápio sem entrar na conta
    Dado que não estou autenticado como estudante
    Quando abro a página inicial do RU
    Então devo visualizar o portal sem login
    Quando abro o cardápio do dia
    Então devo visualizar café da manhã, almoço e jantar

  @triste
  Cenário: Exigir login para abrir a área do estudante
    Dado que não estou autenticado como estudante
    Quando tento abrir a área do estudante
    Então devo ser direcionado ao login do estudante
