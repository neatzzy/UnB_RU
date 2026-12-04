require "rails_helper"

RSpec.describe "Turnos e Faixas FastPass", type: :model do
  let(:turno) { TurnoFastpass.create!(data: Date.new(2026, 10, 20), tipo_refeicao: "Almoço", inicio: "11:00", fim: "14:00") }

  describe TurnoFastpass do
    describe "happy path" do
      it "converte os horários em minutos e informa o início no fuso da aplicação" do
        expect([ turno.inicio_minutos, turno.fim_minutos ]).to eq([ 660, 840 ])
        expect(turno.inicio_em).to eq(Time.zone.local(2026, 10, 20, 11, 0))
      end
    end

    describe "sad path" do
      it "recusa turno com duração zero ou negativa" do
        invalido = TurnoFastpass.new(data: Date.new(2026, 10, 20), tipo_refeicao: "Jantar", inicio: "14:00", fim: "11:00")

        expect(invalido).not_to be_valid
        expect(invalido.errors[:base]).to eq([ "Turno com horário inválido" ])
      end

      it "aponta só a falta de horário, sem erro de duração" do
        invalido = TurnoFastpass.new(data: Date.new(2026, 10, 20), tipo_refeicao: "Jantar", inicio: "", fim: "")

        expect(invalido).not_to be_valid
        expect(invalido.errors[:base]).to be_empty
        expect(invalido.errors[:inicio]).to be_present
      end
    end
  end

  describe FaixaFastpass do
    describe "happy path" do
      it "aceita faixas válidas com intervalos livres entre elas" do
        f1 = turno.faixas_fastpass.create(inicio: "11:00", fim: "11:30")
        f2 = turno.faixas_fastpass.create(inicio: "12:00", fim: "12:30")

        expect(f1).to be_persisted
        expect(f2).to be_persisted
      end

      it "aceita faixas que apenas se encostam e faixas nos limites do turno" do
        primeira = turno.faixas_fastpass.create(inicio: "11:00", fim: "11:30")
        seguinte = turno.faixas_fastpass.create(inicio: "11:30", fim: "12:00")
        ultima = turno.faixas_fastpass.create(inicio: "13:30", fim: "14:00")

        expect([ primeira, seguinte, ultima ]).to all(be_persisted)
      end

      it "não acusa sobreposição consigo mesma ao ser atualizada" do
        faixa = turno.faixas_fastpass.create!(inicio: "11:00", fim: "11:30")

        expect(faixa.update(fim: "11:45")).to be(true)
      end
    end

    describe "sad path" do
      it "recusa faixas sobrepostas ou fora do horário do turno" do
        turno.faixas_fastpass.create!(inicio: "11:00", fim: "11:30")

        sobreposta = turno.faixas_fastpass.new(inicio: "11:15", fim: "11:45")
        expect(sobreposta).not_to be_valid
        expect(sobreposta.errors[:base]).to eq([ "Faixa recusada por sobreposição" ])

        fora_horario = turno.faixas_fastpass.new(inicio: "13:45", fim: "14:15")
        expect(fora_horario).not_to be_valid
        expect(fora_horario.errors[:base]).to eq([ "Faixa fora do horário do turno" ])
      end

      it "recusa faixa que contém outra inteira" do
        turno.faixas_fastpass.create!(inicio: "11:30", fim: "12:00")

        expect(turno.faixas_fastpass.new(inicio: "11:00", fim: "12:30")).not_to be_valid
      end

      it "aponta só o horário inválido, sem comparar com o turno" do
        invertida = turno.faixas_fastpass.new(inicio: "15:00", fim: "10:00")

        expect(invertida).not_to be_valid
        expect(invertida.errors[:base]).to eq([ "Faixa com horário inválido" ])
      end

      it "exige turno e horários preenchidos" do
        sem_dados = FaixaFastpass.new

        expect(sem_dados).not_to be_valid
        expect(sem_dados.errors[:base]).to be_empty
        expect(sem_dados.errors.attribute_names).to include(:turno_fastpass, :inicio, :fim)
      end
    end
  end
end
