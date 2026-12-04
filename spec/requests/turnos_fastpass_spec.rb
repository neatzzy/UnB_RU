require "rails_helper"
require "support/catraca_helpers"

RSpec.describe "Gestão de turnos FastPass", type: :request, catraca: true do
  let(:administrador) { criar_operador(role: "administrador", siape: "123456-7") }
  let(:turno) do
    TurnoFastpass.create!(data: Date.new(2026, 10, 20),
      tipo_refeicao: "Almoço", inicio: "11:00", fim: "14:00")
  end

  def definir_turno(inicio: "11:00", fim: "14:00", tipo: "Almoço")
    post turnos_fastpass_index_path, params: {
      data: "2026-10-20", tipo_refeicao: tipo, inicio: inicio, fim: fim
    }
  end

  def adicionar_faixa(inicio, fim)
    post turnos_fastpass_faixas_fastpass_index_path(turno), params: { inicio: inicio, fim: fim }
  end

  context "com administrador autenticado" do
    before { entrar_como(administrador) }

    describe "happy path" do
      it "exibe os turnos e permite cadastrar uma faixa pela rota da tela" do
        turno

        get turnos_fastpass_index_path
        expect(response).to have_http_status(:ok)
        expect(response.body).to include("20/10/2026")

        adicionar_faixa("11:00", "11:30")

        expect(response).to redirect_to(turnos_fastpass_index_path)
        expect(flash[:notice]).to eq("Faixa adicionada com sucesso!")
        expect(turno.faixas_fastpass.count).to eq(1)
      end

      it "define um turno" do
        expect { definir_turno }.to change(TurnoFastpass, :count).by(1)

        expect(response).to redirect_to(turnos_fastpass_index_path)
        expect(flash[:notice]).to eq("Turno configurado com sucesso!")
      end
    end

    describe "sad path" do
      it "recusa turno com horário inválido" do
        expect { definir_turno(inicio: "14:00", fim: "11:00") }.not_to change(TurnoFastpass, :count)

        expect(flash[:alert]).to include("Turno com horário inválido")
      end

      it "recusa o mesmo tipo de refeição duas vezes na mesma data" do
        turno

        expect { definir_turno(inicio: "12:00", fim: "13:00") }.not_to change(TurnoFastpass, :count)

        expect(flash[:alert]).to include("já configurado para esta data")
      end

      it "recusa faixa sobreposta e informa o motivo" do
        turno.faixas_fastpass.create!(inicio: "11:00", fim: "11:30")

        expect { adicionar_faixa("11:15", "11:45") }.not_to change(FaixaFastpass, :count)

        expect(response).to redirect_to(turnos_fastpass_index_path)
        expect(flash[:alert]).to eq("Faixa recusada por sobreposição")
      end

      it "responde 404 para faixa de turno inexistente" do
        post turnos_fastpass_faixas_fastpass_index_path(turnos_fastpass_id: 999), params: { inicio: "11:00", fim: "11:30" }

        expect(response).to have_http_status(:not_found)
      end
    end
  end

  describe "sad path sem permissão de administrador" do
    it "impede estudante de definir turno ou faixa" do
      turno
      estudante = criar_estudante
      post login_estudante_path, params: { matricula: estudante.matricula, senha: CatracaHelpers::SENHA }

      expect {
        definir_turno(tipo: "Jantar", inicio: "18:00", fim: "20:00")
        adicionar_faixa("11:00", "11:30")
      }.not_to change { [ TurnoFastpass.count, FaixaFastpass.count ] }

      expect(response).to redirect_to(login_funcionario_path)
    end
  end
end
