require "rails_helper"
require "support/catraca_helpers"

RSpec.describe ValidarEntrada, catraca: true do
  let(:ponto) { criar_ponto }
  let(:meio_dia) { Time.zone.local(2026, 11, 15, 12) }

  def validar(matricula, ponto_acesso: ponto, ocorrido_em: meio_dia)
    described_class.executar(matricula: matricula, ponto_acesso: ponto_acesso, ocorrido_em: ocorrido_em)
  end

  describe ".refeicao_atual" do
    it "deduz café, almoço e jantar pelo horário" do
      expect(described_class.refeicao_atual(Time.zone.local(2026, 1, 1, 7))).to eq("Café")
      expect(described_class.refeicao_atual(Time.zone.local(2026, 1, 1, 12))).to eq("Almoço")
      expect(described_class.refeicao_atual(Time.zone.local(2026, 1, 1, 18))).to eq("Jantar")
    end
  end

  describe "happy path" do
    it "libera estudante com matrícula digitada com espaços" do
      estudante = criar_estudante

      acesso = validar(" #{estudante.matricula} ")

      expect(acesso).to be_liberado
      expect(acesso.matricula).to eq(estudante.matricula)
    end

    it "libera o mesmo estudante em outra refeição do dia" do
      estudante = criar_estudante
      validar(estudante.matricula)

      expect(validar(estudante.matricula, ocorrido_em: meio_dia.change(hour: 18))).to be_liberado
    end
  end

  describe "sad path" do
    it "bloqueia quando o ponto de acesso está inativo" do
      ponto.update!(status: "Inativo")

      acesso = validar(criar_estudante.matricula)

      expect(acesso).to have_attributes(resultado: "Bloqueado", motivo: "Ponto de acesso inativo", user: nil)
    end

    it "bloqueia matrícula inexistente sem associar usuário" do
      acesso = validar("999999999")

      expect(acesso).to have_attributes(resultado: "Bloqueado", motivo: "Matrícula não encontrada", user: nil)
    end

    it "bloqueia segunda entrada na mesma refeição sem novo débito" do
      estudante = criar_estudante
      validar(estudante.matricula)

      acesso = validar(estudante.matricula, ocorrido_em: meio_dia + 5.minutes)

      expect(acesso.motivo).to eq("Entrada já registrada para este turno")
      expect(estudante.reload.saldo).to eq(BigDecimal("7.50"))
    end

    it "bloqueia na catraca FastPass quando o sorteio não foi concluído" do
      fastpass = criar_ponto(restaurante: ponto.restaurante, identificador: "FP-1", modalidade: "FastPass")

      acesso = validar(criar_estudante.matricula, ponto_acesso: fastpass)

      expect(acesso.motivo).to eq("Resultado do FastPass indisponível")
    end
  end
end
