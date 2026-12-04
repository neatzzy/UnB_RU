# Fábricas e login usados pelos specs da operação da catraca.
module CatracaHelpers
  SENHA = "Teste@1234".freeze

  def criar_restaurante(nome: "RU Central", campus: "UnB Darcy Ribeiro")
    Restaurante.create!(nome: nome, campus: campus)
  end

  def criar_ponto(restaurante: criar_restaurante, identificador: "RU-1", **atributos)
    PontoAcesso.create!(
      { restaurante: restaurante, identificador: identificador, nome: "Entrada",
        campus: restaurante.campus, status: "Ativo" }.merge(atributos)
    )
  end

  def criar_estudante(matricula: "251000001", saldo: "10.00", grupo_pagamento: "2")
    User.create!(nome: "Estudante #{matricula}", role: "estudante", matricula: matricula,
      saldo: saldo, grupo_pagamento: grupo_pagamento,
      password: SENHA, password_confirmation: SENHA)
  end

  def criar_operador(role: "funcionario", siape: "123456-7")
    User.create!(nome: "Operador #{role}", role: role, siape: siape, password: SENHA)
  end

  def entrar_como(usuario)
    post login_funcionario_path, params: { identificador: usuario.siape, senha: SENHA }
  end
end

RSpec.configure do |config|
  config.include CatracaHelpers, catraca: true
end
