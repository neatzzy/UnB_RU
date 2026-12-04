require "rails_helper"

RSpec.describe "Configuração de turnos do administrador", type: :request do
  let!(:admin) do
    Account.create!(user: "1000000", password: "senha123", name: "Admin", role: "admin")
  end

  def entrar_como_admin
    post admin_session_path, params: { admin: { user: admin.user, password: "senha123" } }
  end

  def atualizar_turnos(lunch_start:, lunch_end:)
    patch admin_shifts_path, params: {
      shifts: {
        lunch: { starts_at: lunch_start, ends_at: lunch_end }
      }
    }
  end

  describe "GET /admin/shifts" do
    it "redireciona para o login quando não há administrador autenticado" do
      get admin_shifts_path

      expect(response).to redirect_to(new_admin_session_path)
    end

    it "mostra os horários das refeições para um administrador autenticado" do
      entrar_como_admin
      get admin_shifts_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Turnos e Time-frames")
      expect(response.body).to include("Café da manhã", "Almoço", "Janta")
      expect(response.body).to include('id="shift-breakfast-start"')
      expect(response.body).to include('id="shift-lunch-end"')
    end
  end

  describe "PATCH /admin/shifts" do
    let!(:breakfast) do
      Shift.create!(meal_type: "breakfast", starts_at: "07:00", ends_at: "09:00")
    end
    let!(:lunch) do
      Shift.create!(meal_type: "lunch", starts_at: "11:15", ends_at: "14:15")
    end

    context "sem administrador autenticado" do
      it "redireciona para o login e não altera os horários" do
        atualizar_turnos(lunch_start: "11:00", lunch_end: "14:30")

        expect(response).to redirect_to(new_admin_session_path)
        expect(lunch.reload.starts_at.strftime("%H:%M")).to eq("11:15")
        expect(lunch.ends_at.strftime("%H:%M")).to eq("14:15")
      end
    end

    context "com administrador autenticado" do
      before { entrar_como_admin }

      it "salva horários válidos" do
        atualizar_turnos(lunch_start: "11:00", lunch_end: "14:30")

        expect(response).to redirect_to(admin_shifts_path)
        expect(flash[:notice]).to eq("Configuração salva com sucesso.")
        expect(lunch.reload.starts_at.strftime("%H:%M")).to eq("11:00")
        expect(lunch.ends_at.strftime("%H:%M")).to eq("14:30")
      end

      it "rejeita um horário cujo fim antecede o início" do
        atualizar_turnos(lunch_start: "14:15", lunch_end: "11:15")

        expect(response).to have_http_status(422)
        expect(response.body).to include("Horário inválido")
        expect(lunch.reload.starts_at.strftime("%H:%M")).to eq("11:15")
        expect(lunch.ends_at.strftime("%H:%M")).to eq("14:15")
      end

      it "rejeita horários que se sobrepõem ao café da manhã" do
        atualizar_turnos(lunch_start: "08:30", lunch_end: "14:15")

        expect(response).to have_http_status(422)
        expect(response.body).to include("Horário inválido")
        expect(lunch.reload.starts_at.strftime("%H:%M")).to eq("11:15")
        expect(lunch.ends_at.strftime("%H:%M")).to eq("14:15")
      end

      it "rejeita um horário inexistente" do
        atualizar_turnos(lunch_start: "25:00", lunch_end: "14:15")

        expect(response).to have_http_status(422)
        expect(response.body).to include("Horário inválido")
        expect(lunch.reload.starts_at.strftime("%H:%M")).to eq("11:15")
        expect(lunch.ends_at.strftime("%H:%M")).to eq("14:15")
      end
    end
  end
end
