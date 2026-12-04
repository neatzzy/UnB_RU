require "rails_helper"

RSpec.describe GerenciarRestauranteCatraca do
  let(:erro) { GerenciarRestauranteCatraca::ErroValidacao }

  describe ".cadastrar_com_catraca_inicial" do
    describe "happy path" do
      it "cria restaurante e catraca nova juntos" do
        restaurante = described_class.cadastrar_com_catraca_inicial(id: "1", catraca_codigo: "3", nome: "RU Central")

        expect(restaurante).to have_attributes(id: 1, nome: "RU Central", campus: "UnB Darcy Ribeiro")
        expect(restaurante.pontos_acesso.sole).to have_attributes(id: 3, identificador: "CAT-3", status: "Ativo")
      end

      it "aceita o código da catraca com espaços nas pontas" do
        restaurante = described_class.cadastrar_com_catraca_inicial(id: 1, catraca_codigo: " 2 ")

        expect(restaurante.pontos_acesso.pluck(:id)).to eq([ 2 ])
      end
    end

    describe "sad path" do
      it "não deixa restaurante gravado quando falta a catraca" do
        expect {
          described_class.cadastrar_com_catraca_inicial(id: 1, catraca_codigo: nil)
        }.to raise_error(erro, "O restaurante precisa de uma catraca")

        expect(Restaurante.exists?(1)).to be(false)
      end

      it "desfaz o restaurante quando a catraca inicial é inválida" do
        expect {
          described_class.cadastrar_com_catraca_inicial(id: 1, catraca_codigo: "9")
        }.to raise_error(erro, "O ID é inválido")

        expect(Restaurante.exists?(1)).to be(false)
      end
    end
  end

  describe ".associar_catraca!" do
    let(:restaurante) { described_class.cadastrar_restaurante(id: 1) }

    it "happy path: mantém a catraca no próprio restaurante" do
      catraca = described_class.cadastrar_catraca(id: 1, restaurante: restaurante)

      expect(described_class.associar_catraca!(catraca_id: "1", restaurante: restaurante)).to eq(catraca)
    end

    it "sad path: recusa catraca inexistente" do
      expect {
        described_class.associar_catraca!(catraca_id: 4, restaurante: restaurante)
      }.to raise_error(erro, "A catraca informada não existe")
    end
  end

  describe ".validar_id!" do
    it "happy path: converte texto numérico com espaços" do
      expect(described_class.validar_id!(" 6 ")).to eq(6)
    end

    it "sad path: recusa texto, vazio e número fora de 1 a 6" do
      [ "abc", "", "1.5", 0, 7 ].each do |id|
        expect { described_class.validar_id!(id) }.to raise_error(erro, "O ID é inválido")
      end
    end
  end
end
