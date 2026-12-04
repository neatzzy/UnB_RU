require "rails_helper"
require "support/catraca_helpers"
require "pdf/reader"
require "stringio"

RSpec.describe "Relatório de operação", type: :request, catraca: true do
  include ActiveSupport::Testing::TimeHelpers

  let(:administrador) { criar_operador(role: "administrador", siape: "765432-1") }
  let(:ponto) { criar_ponto(restaurante: criar_restaurante(campus: "Campus Darcy Ribeiro")) }
  let(:filtros) { { data: "2026-11-15", turno: "Almoço", campus: "Campus Darcy Ribeiro" } }

  before do
    estudante = criar_estudante
    ValidarEntrada.executar(matricula: estudante.matricula, ponto_acesso: ponto,
      ocorrido_em: Time.zone.local(2026, 11, 15, 12))
    ValidarEntrada.executar(matricula: "000000000", ponto_acesso: ponto,
      ocorrido_em: Time.zone.local(2026, 11, 15, 12, 5))
    entrar_como(administrador)
  end

  describe "happy path" do
    it "exibe o relatório filtrado em HTML" do
      get relatorio_operacao_path, params: filtros

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("RU Central")
    end

    it "exporta o PDF com resumo e registros" do
      get relatorio_operacao_path(format: :pdf), params: filtros

      expect(response.headers["Content-Disposition"]).to include("relatorio-operacao-2026-11-15.pdf")
      texto = PDF::Reader.new(StringIO.new(response.body)).pages.map(&:text).join("\n")
      expect(texto).to include("Liberados: 1", "Bloqueados: 1", "Arrecadação: R$ 2,50", "RU-1")
    end
  end

  describe "sad path" do
    it "volta ao relatório com alerta ao exportar período sem operação" do
      get relatorio_operacao_path(format: :pdf), params: filtros.merge(data: "2026-11-16")

      expect(response).to redirect_to(relatorio_operacao_path(filtros.merge(data: Date.new(2026, 11, 16))))
      expect(flash[:alert]).to eq("Não há operação no período informado.")
    end

    it "usa a data de hoje e filtros padrão quando a data é inválida" do
      travel_to Time.zone.local(2026, 11, 15, 20) do
        get relatorio_operacao_path, params: { data: "15/11/2026" }

        expect(response).to have_http_status(:ok)
        expect(response.body).to include("RU Central")
      end
    end

    it "recusa funcionário comum" do
      delete logout_funcionario_path
      entrar_como(criar_operador)

      get relatorio_operacao_path

      expect(response).to redirect_to(login_funcionario_path)
    end
  end
end
