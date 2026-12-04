require "rails_helper"

RSpec.describe "Fastpass", type: :request do
  before do
    Account.create!(user: "232012345", password: "senha123", name: "Estudante", role: "student")
  end

  def entrar
    post student_session_path, params: { student: { user: "232012345", password: "senha123" } }
  end

  def turno(refeicao, inicio, fim)
    shift = Shift.create!(meal_type: refeicao, starts_at: inicio, ends_at: fim)
    shift.timeframes.create!(starts_at: inicio, ends_at: Time.zone.parse(inicio) + 15.minutes)
  end

  describe "GET /student/fastpass" do
    it "mostra o ciclo do dia, com um sorteio aberto e a hora do resultado" do
      turno("breakfast", "07:00", "08:30")
      turno("lunch", "11:15", "14:15")
      turno("dinner", "17:30", "19:30")
      entrar

      get fastpass_path
      expect(response).to have_http_status(:success)
      expect(response.body).to include("Sorteio e Gestão do FastPass")
      expect(response.body).to include("Café da manhã", "Almoço", "Jantar")
      expect(response.body.scan("Inscrição aberta").size).to eq(1)
      expect(response.body).to include("Resultado do sorteio")
      expect(response.body).to include("href=\"#{fastpass_path}\"")
    end

    it "avisa quando os turnos ainda não foram cadastrados" do
      entrar
      get fastpass_path
      expect(response.body).to include("Os turnos ainda não foram cadastrados.")
    end

    it "manda para o login quem não entrou" do
      get fastpass_path
      expect(response).to redirect_to(new_student_session_path)
    end
  end
end
