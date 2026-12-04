require "rails_helper"

RSpec.describe "FastpassQuotas", type: :request do
  let(:almoco) { Shift.create!(meal_type: "lunch", starts_at: "11:15", ends_at: "14:15") }
  let!(:janela) { almoco.timeframes.create!(starts_at: "12:00", ends_at: "12:15") }

  before do
    restaurante = Restaurant.create!(name: "RU Central", campus: "Darcy Ribeiro")
    Turnstile.create!(name: "Catraca 04", operation: "Ativa", restaurant: restaurante,
                      fastpass_corridor: true, capacity: 40)
    Account.create!(user: "1000000", password: "senha123", name: "Admin", role: "admin")
  end

  def entrar
    post admin_session_path, params: { admin: { user: "1000000", password: "senha123" } }
  end

  describe "GET /admin/fastpass_quotas" do
    it "mostra as janelas com a cota, a cota padrão e a capacidade da catraca FastPass" do
      entrar
      get fastpass_quotas_path
      expect(response).to have_http_status(:success)
      expect(response.body).to include("Vagas e Cotas FastPass")
      expect(response.body).to include("12:00 - 12:15")
      expect(response.body).to include("30 passes")
      expect(response.body).to include("40 estudantes / 15 min")
      expect(response.body).to include("href=\"#{fastpass_quotas_path}\"")
    end

    it "manda para o login quem não é admin" do
      get fastpass_quotas_path
      expect(response).to redirect_to(new_admin_session_path)
    end
  end

  describe "PATCH /admin/fastpass_quotas" do
    it "aplica a cota ao próximo sorteio" do
      entrar
      patch fastpass_quotas_path, params: { quotas: { janela.id => "40" } }
      expect(response).to redirect_to(fastpass_quotas_path)
      expect(janela.reload.quota).to eq(40)
    end

    it "com cota inválida, avisa e não salva" do
      entrar
      patch fastpass_quotas_path, params: { quotas: { janela.id => "41" } }
      expect(response).to have_http_status(:unprocessable_entity)
      expect(response.body).to include("Cota inválida.")
      expect(response.body).not_to include("41 passes")
      expect(janela.reload.quota).to be_nil
    end
  end

  describe "POST /admin/fastpass_quotas/restore" do
    it "volta as janelas para a cota padrão" do
      janela.update!(quota: 10)
      entrar
      post restore_fastpass_quotas_path
      expect(response).to redirect_to(fastpass_quotas_path)
      expect(janela.reload.quota).to be_nil
    end
  end
end
