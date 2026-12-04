require "rails_helper"

RSpec.describe Consumo, type: :model do
  let(:estudante) do
    User.create!(
      nome: "Joaquim Silva", matricula: "241020803", role: "estudante",
      saldo: "10.00", grupo_pagamento: "2",
      password: "12345Aa@", password_confirmation: "12345Aa@"
    )
  end

  let(:consumo) do
    estudante.consumos.create!(
      restaurante: "RU Darcy Ribeiro",
      valor_debitado: BigDecimal("2.50"),
      ocorrido_em: Time.zone.local(2026, 11, 15, 12),
      referencia: "acesso-1"
    )
  end

  describe "#corresponde_a?" do
    let(:dados) { { usuario: estudante, restaurante: "RU Darcy Ribeiro", valor: BigDecimal("2.5") } }

    it "é verdadeiro quando estudante, restaurante e valor coincidem" do
      expect(consumo.corresponde_a?(**dados)).to be(true)
    end

    it "é falso quando o restaurante é outro" do
      expect(consumo.corresponde_a?(**dados, restaurante: "RU Gama")).to be(false)
    end

    it "é falso quando o valor é outro" do
      expect(consumo.corresponde_a?(**dados, valor: BigDecimal("3.00"))).to be(false)
    end

    it "é falso quando o estudante é outro" do
      outro = User.new(id: estudante.id + 1)

      expect(consumo.corresponde_a?(**dados, usuario: outro)).to be(false)
    end
  end
end
