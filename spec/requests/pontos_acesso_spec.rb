require "rails_helper"
require "support/catraca_helpers"

RSpec.describe "Pontos de acesso", type: :request, catraca: true do
  let(:restaurante) { criar_restaurante }
  let(:administrador) { criar_operador(role: "administrador", siape: "765432-1") }
  let(:dados_validos) do
    { identificador: "RU-NOVO", nome: "Entrada lateral", campus: restaurante.campus,
      status: "Ativo", modalidade: "Comum", restaurante_id: restaurante.id }
  end

  before { entrar_como(administrador) }

  describe "happy path" do
    it "lista os pontos de acesso" do
      criar_ponto(restaurante: restaurante)

      get pontos_acesso_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("RU-1")
    end

    it "cadastra um ponto de acesso" do
      expect { post pontos_acesso_path, params: { ponto_acesso: dados_validos } }
        .to change(PontoAcesso, :count).by(1)
      expect(response).to redirect_to(pontos_acesso_path)
      expect(flash[:notice]).to eq("Ponto de acesso cadastrado com sucesso.")
    end

    it "abre a edição e atualiza o ponto" do
      ponto = criar_ponto(restaurante: restaurante)

      get editar_ponto_acesso_path(ponto)
      expect(response).to have_http_status(:ok)

      patch ponto_acesso_path(ponto), params: { ponto_acesso: { status: "Inativo" } }
      expect(response).to redirect_to(pontos_acesso_path)
      expect(ponto.reload).not_to be_ativo
    end
  end

  describe "sad path" do
    it "não cadastra ponto sem identificador" do
      expect { post pontos_acesso_path, params: { ponto_acesso: dados_validos.merge(identificador: "") } }
        .not_to change(PontoAcesso, :count)
      expect(response).to have_http_status(:unprocessable_content)
    end

    it "não atualiza com status inválido" do
      ponto = criar_ponto(restaurante: restaurante)

      patch ponto_acesso_path(ponto), params: { ponto_acesso: { status: "Quebrado" } }

      expect(response).to have_http_status(:unprocessable_content)
      expect(ponto.reload).to be_ativo
    end

    it "recusa funcionário comum" do
      delete logout_funcionario_path
      entrar_como(criar_operador)

      get pontos_acesso_path

      expect(response).to redirect_to(login_funcionario_path)
    end
  end
end
