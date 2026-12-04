require "rails_helper"

RSpec.describe NotificarResultadosFastpassJob do
  let(:turno) do
    TurnoFastpass.create!(data: Date.new(2026, 10, 20), tipo_refeicao: "Almoço", inicio: "11:00", fim: "14:00")
  end

  describe "happy path" do
    it "processa somente o turno informado" do
      allow(NotificarResultadosFastpass).to receive(:executar)

      described_class.perform_now(turno.id)

      expect(NotificarResultadosFastpass).to have_received(:executar).with(turno: turno)
    end

    it "processa todos os turnos quando nenhum é informado" do
      allow(NotificarResultadosFastpass).to receive(:executar)

      described_class.perform_now

      expect(NotificarResultadosFastpass).to have_received(:executar).with(no_args)
    end
  end

  describe "sad path" do
    it "ignora turno que não existe mais" do
      allow(NotificarResultadosFastpass).to receive(:executar)

      described_class.perform_now(999)

      expect(NotificarResultadosFastpass).not_to have_received(:executar)
    end
  end
end
