require "rails_helper"
require "support/catraca_helpers"

RSpec.describe "Acesso e PontoAcesso", catraca: true do
  let(:restaurante) { criar_restaurante }
  let(:ponto) { criar_ponto(restaurante: restaurante) }

  def acesso(**atributos)
    ponto.acessos.create!({ matricula: "251000001", refeicao: "Almoço", resultado: "Liberado",
      valor_debitado: 2.5, ocorrido_em: Time.zone.local(2026, 11, 15, 12) }.merge(atributos))
  end

  describe PontoAcesso do
    it "autoriza entrada quando ponto e restaurante estão ativos (happy path)" do
      expect(ponto.autoriza_entrada?).to be(true)
      expect(ponto).not_to be_fastpass
    end

    it "não autoriza restaurante inativo, outro restaurante ou ponto inativo (sad path)" do
      outro = criar_restaurante(nome: "RU Gama", campus: "Gama")
      expect(ponto.autoriza_entrada?(outro)).to be(false)

      restaurante.update!(ativo: false)
      expect(ponto.reload.autoriza_entrada?).to be(false)

      ponto.update!(status: "Inativo")
      expect(described_class.ativos).to be_empty
    end

    it "recusa restaurante com campus desconhecido (sad path)" do
      novo = described_class.new(restaurante: Restaurante.new(nome: "X", campus: "Marte"),
        identificador: "RU-X", nome: "X", campus: "Gama", status: "Ativo")

      expect(novo).not_to be_valid
      expect(novo.errors[:campus]).to include("deve corresponder ao restaurante selecionado")
    end
  end

  describe Acesso do
    it "filtra por data, turno e campus em ordem decrescente (happy path)" do
      antigo = acesso
      recente = acesso(ocorrido_em: Time.zone.local(2026, 11, 15, 13))
      acesso(refeicao: "Jantar", ocorrido_em: Time.zone.local(2026, 11, 15, 18))

      resultado = Acesso.na_data(Date.new(2026, 11, 15)).do_turno("Almoço")
        .do_campus(restaurante.campus).mais_recentes

      expect(resultado).to eq([ recente, antigo ])
      expect(Acesso.do_turno("Todos").count).to eq(3)
    end

    it "recusa resultado, refeição e valor inválidos (sad path)" do
      invalido = ponto.acessos.new(matricula: "1", refeicao: "Lanche", resultado: "Talvez",
        valor_debitado: -1, ocorrido_em: Time.current)

      expect(invalido).not_to be_valid
      expect(invalido.errors.attribute_names).to include(:refeicao, :resultado, :valor_debitado)
      expect(acesso(resultado: "Bloqueado")).not_to be_liberado
    end
  end

  describe RelatorioOperacao do
    it "resume e agrupa os acessos por restaurante (happy path)" do
      acesso
      acesso(resultado: "Bloqueado", valor_debitado: 0)

      relatorio = described_class.new(data: Date.new(2026, 11, 15), turno: "Almoço", campus: restaurante.campus)

      expect(relatorio.liberados.size).to eq(1)
      expect(relatorio.bloqueados.size).to eq(1)
      expect(relatorio.total_arrecadado).to eq(BigDecimal("2.5"))
      expect(relatorio.restaurantes.keys).to eq([ "RU Central" ])
    end

    it "trata turno desconhecido como Todos e informa período vazio (sad path)" do
      relatorio = described_class.new(data: Date.new(2026, 1, 1), turno: "Ceia", campus: restaurante.campus)

      expect(relatorio.turno).to eq("Todos")
      expect(relatorio).to be_vazio
    end
  end
end
