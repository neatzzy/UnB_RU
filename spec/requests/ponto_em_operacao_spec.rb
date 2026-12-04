require "rails_helper"

RSpec.describe "Telas que exigem ponto de acesso em operação", type: :request do
  let(:restaurante) do
    Restaurante.create!(nome: "RU Darcy Ribeiro", campus: "UnB Darcy Ribeiro")
  end

  let(:ponto) do
    PontoAcesso.create!(
      restaurante: restaurante,
      identificador: "RU05",
      nome: "Entrada principal",
      campus: "UnB Darcy Ribeiro",
      status: "Ativo"
    )
  end

  before do
    User.create!(nome: "Aline", role: "funcionario", siape: "123456-7", password: "Teste@1234")
    post login_funcionario_path, params: { identificador: "123456-7", senha: "Teste@1234" }
  end

  {
    "terminal de validação" => [ :terminal_validacao_path, "iniciar a validação" ],
    "histórico local" => [ :historico_local_path, "consultar o histórico" ]
  }.each do |tela, (rota, acao)|
    it "redireciona do #{tela} quando nenhum ponto foi selecionado" do
      get public_send(rota)

      expect(response).to redirect_to(area_funcionario_path)
      expect(flash[:alert]).to eq("Selecione um ponto de acesso antes de #{acao}.")
    end

    it "abre o #{tela} com o ponto selecionado" do
      post iniciar_operacao_path(ponto)

      get public_send(rota)

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("RU05").or include("Entrada principal")
    end
  end

  it "exige funcionário autenticado antes de procurar o ponto" do
    delete logout_funcionario_path

    get terminal_validacao_path

    expect(response).to redirect_to(login_funcionario_path)
    expect(flash[:alert]).to eq("Faça login como funcionário para continuar.")
  end
end
