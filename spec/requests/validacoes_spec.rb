require "rails_helper"

RSpec.describe "Terminal de validação", type: :request do
  let(:funcionario) do
    User.create!(nome: "Operador", role: "funcionario", siape: "123456-7",
      password: "Teste@1234")
  end

  before do
    post login_funcionario_path, params: {
      identificador: funcionario.siape, senha: "Teste@1234"
    }
  end

  it "orienta o funcionário a selecionar um ponto antes de abrir o terminal" do
    get terminal_validacao_path

    expect(response).to redirect_to(area_funcionario_path)
    expect(flash[:alert]).to eq("Selecione um ponto de acesso antes de iniciar a validação.")
  end

  it "exibe as últimas validações do ponto selecionado" do
    restaurante = Restaurante.create!(nome: "RU Central", campus: "UnB Darcy Ribeiro")
    ponto = PontoAcesso.create!(restaurante: restaurante, identificador: "RU-1",
      nome: "Entrada principal", campus: restaurante.campus, status: "Ativo", modalidade: "Comum")
    ponto.acessos.create!(matricula: "241020803", ocorrido_em: Time.current,
      refeicao: "Almoço", resultado: "Liberado", valor_debitado: 2.50)
    post iniciar_operacao_path(ponto)

    get terminal_validacao_path

    expect(response).to have_http_status(:ok)
    expect(response.body).to include("RU-1", "Últimas validações registradas", "241020803")
  end
end
