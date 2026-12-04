require "rails_helper"

RSpec.describe MenuCatalog do
  let(:catalog) { MenuCatalog.new }

  describe "#current_meal_at" do
    it "devolve o almoço durante o horário do almoço" do
      time = Time.zone.local(2026, 11, 25, 12, 0)
      expect(catalog.current_meal_at(time)).to eq("almoco")
    end

    it "devolve nil fora do horário das refeições" do
      time = Time.zone.local(2026, 11, 25, 10, 0)
      expect(catalog.current_meal_at(time)).to be_nil
    end
  end

  describe "#menus_for" do
    let(:catalog_sem_jantar) { MenuCatalog.new(path: file_fixture("cardapio_sem_jantar.json")) }
    it "devolve o cardápio do almoço" do
      weekday_index = 1 # segunda-feira
      expect(catalog.menus_for(weekday_index)[1][:key]).to eq("almoco")
    end

    it "devolve o cardápio do jantar" do
      weekday_index = 1 # segunda-feira
      expect(catalog.menus_for(weekday_index)[2][:key]).to eq("jantar")
    end

    it "devolve o cardápio do café da manhã" do
      weekday_index = 1 # segunda-feira
      expect(catalog.menus_for(weekday_index)[0][:key]).to eq("cafe_da_manha")
    end
    it "dia não existente, devolve erro" do
      weekday_index = 7
      expect { catalog.menus_for(weekday_index) }.to raise_error(IndexError)
    end
    it "dia existente, mas sem jantar, devolve só café da manhã e almoço" do
      weekday_index = 1 # segunda-feira
      menus = catalog_sem_jantar.menus_for(weekday_index)
      expect(menus.map { |m| m[:key] }).to eq(%w[cafe_da_manha almoco])
    end
  end

  describe "#widget_menu_at" do
    it "durante uma refeição, devolve o cardápio da refeição atual" do
      time = Time.zone.local(2026, 11, 25, 12, 0)
      expect(catalog.widget_menu_at(time)[:key]).to eq("almoco")
    end
    it "antes do almoço, devolve o cardápio do almoço" do
      time = Time.zone.local(2026, 11, 25, 10, 0)
      expect(catalog.widget_menu_at(time)[:key]).to eq("almoco")
    end
    it "entre o almoço e o jantar, devolve o cardápio do jantar" do
      time = Time.zone.local(2026, 11, 25, 15, 0)
      expect(catalog.widget_menu_at(time)[:key]).to eq("jantar")
    end
    it "depois do jantar, devolve o cardápio do café da manhã do dia seguinte" do
      time = Time.zone.local(2026, 11, 25, 20, 0)   # quarta, 20h
      menu = catalog.widget_menu_at(time)
      expect(menu[:key]).to eq("cafe_da_manha")     # 1) é o café
      expect(menu[:weekday_index]).to eq(4)         # 2) do dia seguinte
    end
  end

  describe "#weekdays" do
    it "devolve os dias da semana" do
      expect(catalog.weekdays).to eq(%w[Domingo Segunda-feira Terça-feira Quarta-feira Quinta-feira Sexta-feira Sábado])
    end
  end

  describe "#initialize" do
    it "deve levantar erro se o JSON for inválido" do
      expect { MenuCatalog.new(path: file_fixture("cardapio_invalido.json")) }.to raise_error(JSON::ParserError)
    end
    it "arquivo inexistente, deve levantar erro" do
      expect { MenuCatalog.new(path: "cardapio_inexistente.json") }.to raise_error(Errno::ENOENT)
    end
  end
end
