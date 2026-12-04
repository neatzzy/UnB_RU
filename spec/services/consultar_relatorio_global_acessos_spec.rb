require "rails_helper"
require "support/catraca_helpers"

RSpec.describe ConsultarRelatorioGlobalAcessos, catraca: true do
  let(:central) { criar_restaurante(nome: "RU Central") }
  let(:gama) { criar_restaurante(nome: "RU Gama", campus: "Gama") }
  let(:catraca1) { criar_ponto(restaurante: central, identificador: "C-1", nome: "Catraca 1") }
  let(:catraca2) { criar_ponto(restaurante: central, identificador: "C-2", nome: "Catraca 2") }
  let(:catraca3) { criar_ponto(restaurante: gama, identificador: "G-1", nome: "Catraca 3") }

  def acesso(ponto, horario)
    Acesso.create!(ponto_acesso: ponto, matricula: "241020803", refeicao: "Almoço",
      resultado: "Liberado", valor_debitado: 2.50, ocorrido_em: Time.zone.parse("2026-10-15 #{horario}"))
  end

  let!(:primeiro) { acesso(catraca1, "11:00") }
  let!(:segundo) { acesso(catraca2, "11:10") }
  let!(:terceiro) { acesso(catraca3, "11:20") }

  def consultar(**filtros)
    described_class.new(**filtros)
  end

  describe "happy path" do
    it "lista todos os acessos do mais recente para o mais antigo" do
      expect(consultar.registros.to_a).to eq([ terceiro, segundo, primeiro ])
    end

    it "ignora filtros vazios" do
      expect(consultar(restaurante: "", catraca: "", agrupar_por: "").registros.count).to eq(3)
    end

    it "filtra por restaurante e por catraca" do
      expect(consultar(restaurante: "RU Central").registros).to contain_exactly(primeiro, segundo)
      expect(consultar(restaurante: "RU Central", catraca: "Catraca 2").registros.to_a).to eq([ segundo ])
    end

    it "agrupa por restaurante" do
      grupos = consultar(agrupar_por: "restaurante").agrupado

      expect(grupos.keys).to contain_exactly("RU Central", "RU Gama")
      expect(grupos["RU Central"]).to eq([ segundo, primeiro ])
    end

    it "agrupa por catraca com o nome do restaurante" do
      grupos = consultar(agrupar_por: "catraca").agrupado

      expect(grupos.keys).to contain_exactly("RU Central - Catraca 1", "RU Central - Catraca 2", "RU Gama - Catraca 3")
    end

    it "reúne tudo em um único grupo quando não há agrupamento" do
      expect(consultar.agrupado).to eq("Todos" => [ terceiro, segundo, primeiro ])
    end
  end

  describe "sad path" do
    it "não devolve acessos para catraca sem registros" do
      criar_ponto(restaurante: central, identificador: "C-4", nome: "Catraca 4")

      expect(consultar(catraca: "Catraca 4").registros).to be_empty
    end

    it "não devolve acessos para restaurante desconhecido" do
      expect(consultar(restaurante: "RU Inexistente").agrupado).to eq("Todos" => [])
    end

    it "trata agrupamento desconhecido como sem agrupamento" do
      expect(consultar(agrupar_por: "campus").agrupado.keys).to eq([ "Todos" ])
    end
  end
end
