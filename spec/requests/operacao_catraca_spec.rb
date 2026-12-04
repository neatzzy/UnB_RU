require "rails_helper"
require "support/catraca_helpers"

RSpec.describe "Operação da catraca", type: :request, catraca: true do
  let(:ponto) { criar_ponto }
  let(:funcionario) { criar_operador }

  def iniciar_operacao
    entrar_como(funcionario)
    post iniciar_operacao_path(ponto)
  end

  describe "POST /operacao/iniciar/:id" do
    it "inicia a operação em um ponto ativo (happy path)" do
      iniciar_operacao

      expect(response).to redirect_to(terminal_validacao_path)
      expect(flash[:notice]).to eq("Operação iniciada em RU-1.")
    end

    it "recusa ponto inativo (sad path)" do
      ponto.update!(status: "Inativo")

      iniciar_operacao

      expect(response).to redirect_to(area_funcionario_path)
      expect(flash[:alert]).to eq("O ponto de acesso está inativo.")
    end

    it "exige login de funcionário (sad path)" do
      post iniciar_operacao_path(ponto)

      expect(response).to redirect_to(login_funcionario_path)
    end
  end

  describe "terminal de validação" do
    it "mostra o terminal do ponto em operação (happy path)" do
      iniciar_operacao
      get terminal_validacao_path

      expect(response).to have_http_status(:ok)
    end

    it "libera estudante com saldo e responde 200 (happy path)" do
      estudante = criar_estudante
      iniciar_operacao

      post terminal_validacao_path, params: { matricula: estudante.matricula }

      expect(response).to have_http_status(:ok)
      expect(estudante.reload.saldo).to eq(BigDecimal("7.50"))
    end

    it "bloqueia matrícula inexistente e responde 422 (sad path)" do
      iniciar_operacao

      post terminal_validacao_path, params: { matricula: "000000000" }

      expect(response).to have_http_status(:unprocessable_content)
      expect(Acesso.last.motivo).to eq("Matrícula não encontrada")
    end

    it "redireciona quando nenhum ponto foi selecionado (sad path)" do
      entrar_como(funcionario)

      get terminal_validacao_path

      expect(response).to redirect_to(area_funcionario_path)
      expect(flash[:alert]).to eq("Selecione um ponto de acesso antes de iniciar a validação.")
    end
  end

  describe "GET /operacao/historico" do
    it "mostra o histórico da catraca em operação (happy path)" do
      estudante = criar_estudante
      iniciar_operacao
      post terminal_validacao_path, params: { matricula: estudante.matricula }

      get historico_local_path, params: { ponto_id: ponto.id }

      expect(response).to have_http_status(:ok)
      expect(response.body).to include(estudante.matricula)
    end

    it "proíbe o histórico de outra catraca (sad path)" do
      iniciar_operacao

      get historico_local_path, params: { ponto_id: ponto.id + 1 }

      expect(response).to have_http_status(:forbidden)
      expect(response.body).to eq("Você não pode acessar o histórico de outra catraca.")
    end

    it "redireciona quando nenhum ponto foi selecionado (sad path)" do
      entrar_como(funcionario)

      get historico_local_path

      expect(response).to redirect_to(area_funcionario_path)
      expect(flash[:alert]).to eq("Selecione um ponto de acesso antes de consultar o histórico.")
    end
  end
end
