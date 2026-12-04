require "rails_helper"
require "support/catraca_helpers"

RSpec.describe RegistrarConsumo, catraca: true do
  let(:estudante) { criar_estudante(saldo: "10.00") }

  def registrar(usuario: estudante, valor: "2.50", referencia: "acesso-1", restaurante: "RU Central")
    described_class.executar(usuario: usuario, restaurante: restaurante, valor: valor,
      referencia: referencia, ocorrido_em: Time.zone.local(2026, 11, 15, 12))
  end

  describe "happy path" do
    it "cria o consumo e debita o saldo" do
      consumo = registrar

      expect(consumo).to have_attributes(restaurante: "RU Central", valor_debitado: BigDecimal("2.50"))
      expect(estudante.reload.saldo).to eq(BigDecimal("7.50"))
    end

    it "devolve o mesmo consumo sem debitar de novo quando a referência se repete" do
      primeiro = registrar

      expect(registrar).to eq(primeiro)
      expect(estudante.reload.saldo).to eq(BigDecimal("7.50"))
      expect(Consumo.count).to eq(1)
    end

    it "aceita consumo zero de estudante isento" do
      isento = criar_estudante(matricula: "251000002", saldo: "0", grupo_pagamento: "1")

      expect(registrar(usuario: isento, valor: "0").valor_debitado).to be_zero
    end
  end

  describe "sad path" do
    it "recusa valor em formato inválido" do
      expect { registrar(valor: "2,50") }.to raise_error(described_class::Erro, "Informe um valor de consumo válido.")
    end

    it "recusa referência vazia" do
      expect { registrar(referencia: "  ") }.to raise_error(described_class::Erro, "Informe a referência da passagem.")
    end

    it "recusa consumo de quem não é estudante" do
      funcionario = criar_operador

      expect { registrar(usuario: funcionario) }
        .to raise_error(described_class::Erro, "O consumo deve pertencer a um estudante.")
    end

    it "recusa cobrança de estudante isento" do
      isento = criar_estudante(matricula: "251000003", grupo_pagamento: "1")

      expect { registrar(usuario: isento) }
        .to raise_error(described_class::Erro, "Estudantes do grupo 1 devem ter consumo sem cobrança.")
    end

    it "recusa referência já usada com outros dados" do
      registrar

      expect { registrar(restaurante: "RU Gama") }
        .to raise_error(described_class::Erro, "Referência de passagem já utilizada.")
      expect(estudante.reload.saldo).to eq(BigDecimal("7.50"))
    end

    it "recusa saldo insuficiente sem criar consumo" do
      estudante.update!(saldo: "1.00")

      expect { registrar }.to raise_error(described_class::Erro, "Saldo insuficiente")
      expect(Consumo.count).to eq(0)
    end
  end
end
