require "rails_helper"

RSpec.describe MenusHelper, type: :helper do
  let(:menu) do
    Menu.new(standard_dish: "Frango", ovolacto_dish: "Omelete", vegan_dish: "Grão-de-bico",
             salads: "Alface", garnish: "Purê", side_dishes: "Arroz e feijão", dessert: "Fruta",
             beverage: "Suco", soup: "Sopa de legumes", has_toast: true)
  end

  describe "#pratos_do_cardapio" do
    it "rotula os pratos do almoço como opções" do
      expect(helper.pratos_do_cardapio("almoco", menu).first).to eq([ "Padrão", "Opção padrão: Frango" ])
    end

    it "rotula os pratos do café da manhã como complementos" do
      expect(helper.pratos_do_cardapio("cafe_da_manha", menu).first).to eq([ "Padrão", "Complemento padrão: Frango" ])
    end

    it "recusa uma refeição desconhecida" do
      expect { helper.pratos_do_cardapio("ceia", menu) }.to raise_error(KeyError)
    end
  end

  describe "#complementos_do_cardapio" do
    it "lista guarnição e acompanhamentos no almoço" do
      titulo, linhas = helper.complementos_do_cardapio("almoco", menu)

      expect(titulo).to eq("Guarnição e Acompanhamentos")
      expect(linhas).to include("Guarnição: Purê", "Bebida: Suco")
    end

    it "lista a sopa e a torrada no jantar" do
      expect(helper.complementos_do_cardapio("jantar", menu))
        .to eq([ "Sopa e Acompanhamentos", [ "Sopa: Sopa de legumes", "Acompanha: Torrada" ] ])
    end

    it "omite a torrada no jantar sem torrada" do
      menu.has_toast = false

      expect(helper.complementos_do_cardapio("jantar", menu).last).to eq([ "Sopa: Sopa de legumes" ])
    end

    it "não tem segundo bloco no café da manhã" do
      expect(helper.complementos_do_cardapio("cafe_da_manha", menu)).to be_nil
    end
  end
end
