require "rails_helper"
require "support/catraca_helpers"

RSpec.describe "Gestão de restaurantes e catracas", type: :request, catraca: true do
  let(:administrador) { criar_operador(role: "administrador", siape: "900000-1") }

  def cadastrar_restaurante(codigo:, catraca_codigo:, nome: "RU Central", campus: "UnB Darcy Ribeiro")
    post restaurantes_path, params: {
      codigo: codigo, nome: nome, campus: campus, catraca_codigo: catraca_codigo
    }
  end

  def restaurante_com_catraca(id:, catraca_id:)
    restaurante = GerenciarRestauranteCatraca.cadastrar_restaurante(id: id)
    GerenciarRestauranteCatraca.cadastrar_catraca(id: catraca_id, restaurante: restaurante)
    restaurante
  end

  context "com administrador autenticado" do
    before { entrar_como(administrador) }

    describe "happy path" do
      it "lista restaurantes e catracas" do
        restaurante_com_catraca(id: 1, catraca_id: 1)

        get restaurantes_path

        expect(response).to have_http_status(:ok)
        expect(response.body).to include("1 - RU 1", "1 - Catraca 1")
      end

      it "cadastra o restaurante já com uma catraca inicial nova" do
        cadastrar_restaurante(codigo: "1", catraca_codigo: "2")

        expect(response).to redirect_to(restaurantes_path)
        expect(flash[:notice]).to eq("Restaurante cadastrado com sucesso!")
        expect(Restaurante.find(1).pontos_acesso.pluck(:id)).to eq([ 2 ])
      end

      it "usa o campus padrão quando o campo vem vazio" do
        cadastrar_restaurante(codigo: "1", catraca_codigo: "1", campus: "")

        expect(Restaurante.find(1).campus).to eq("UnB Darcy Ribeiro")
      end

      it "cadastra uma nova catraca em restaurante existente" do
        restaurante = restaurante_com_catraca(id: 1, catraca_id: 1)

        post catracas_path, params: { restaurante_id: restaurante.id, codigo: "2", nome: "Catraca Norte" }

        expect(response).to redirect_to(restaurantes_path)
        expect(flash[:notice]).to eq("Catraca cadastrada com sucesso!")
        expect(PontoAcesso.find(2)).to have_attributes(nome: "Catraca Norte", restaurante_id: 1)
      end

      it "confirma a associação de uma catraca ao seu próprio restaurante" do
        restaurante = restaurante_com_catraca(id: 1, catraca_id: 1)

        post associar_catraca_restaurante_path(restaurante), params: { catraca_codigo: "1" }

        expect(flash[:notice]).to eq("Catraca associada com sucesso!")
      end

      it "remove uma catraca" do
        restaurante_com_catraca(id: 1, catraca_id: 1)
        GerenciarRestauranteCatraca.cadastrar_catraca(id: 2, restaurante: Restaurante.find(1))

        delete catraca_path(2)

        expect(flash[:notice]).to eq("Catraca removida.")
        expect(PontoAcesso.exists?(2)).to be(false)
      end

      it "remove um restaurante sem catracas" do
        restaurante = GerenciarRestauranteCatraca.cadastrar_restaurante(id: 3)

        delete restaurante_path(restaurante)

        expect(flash[:notice]).to eq("Restaurante removido.")
        expect(Restaurante.exists?(3)).to be(false)
      end
    end

    describe "sad path" do
      it "recusa ID de restaurante fora do intervalo sem gravar nada" do
        expect { cadastrar_restaurante(codigo: "7", catraca_codigo: "1") }
          .not_to change { [ Restaurante.count, PontoAcesso.count ] }

        expect(flash[:alert]).to eq("O ID é inválido")
      end

      it "recusa restaurante repetido" do
        restaurante_com_catraca(id: 1, catraca_id: 1)

        cadastrar_restaurante(codigo: "1", catraca_codigo: "2")

        expect(flash[:alert]).to eq("O restaurante já existe")
      end

      it "recusa restaurante sem catraca inicial e não o deixa gravado" do
        expect { cadastrar_restaurante(codigo: "1", catraca_codigo: "") }
          .not_to change(Restaurante, :count)

        expect(flash[:alert]).to eq("O restaurante precisa de uma catraca")
      end

      it "recusa catraca inicial que já pertence a outro restaurante e desfaz o cadastro" do
        restaurante_com_catraca(id: 1, catraca_id: 1)

        expect { cadastrar_restaurante(codigo: "2", nome: "RU Norte", catraca_codigo: "1") }
          .not_to change(Restaurante, :count)

        expect(flash[:alert]).to eq("A catraca já está sendo utilizada")
        expect(PontoAcesso.find(1).restaurante_id).to eq(1)
      end

      it "recusa associar catraca inexistente" do
        restaurante = restaurante_com_catraca(id: 1, catraca_id: 1)

        post associar_catraca_restaurante_path(restaurante), params: { catraca_codigo: "5" }

        expect(flash[:alert]).to eq("A catraca informada não existe")
      end

      it "recusa catraca com ID repetido" do
        restaurante = restaurante_com_catraca(id: 1, catraca_id: 1)

        post catracas_path, params: { restaurante_id: restaurante.id, codigo: "1" }

        expect(response).to redirect_to(restaurantes_path)
        expect(flash[:alert]).to eq("A catraca já existe")
      end

      it "recusa catraca com ID que não é número" do
        restaurante = restaurante_com_catraca(id: 1, catraca_id: 1)

        expect { post catracas_path, params: { restaurante_id: restaurante.id, codigo: "abc" } }
          .not_to change(PontoAcesso, :count)

        expect(flash[:alert]).to eq("O ID é inválido")
      end

      it "recusa remover restaurante com catracas e o mantém" do
        restaurante = restaurante_com_catraca(id: 1, catraca_id: 1)

        expect { delete restaurante_path(restaurante) }.not_to change(Restaurante, :count)

        expect(response).to redirect_to(restaurantes_path)
        expect(flash[:alert]).to eq("Não é possível remover um restaurante com catracas associadas.")
      end

      it "recusa remover catraca com acessos registrados e preserva o histórico" do
        restaurante_com_catraca(id: 1, catraca_id: 1)
        Acesso.create!(ponto_acesso_id: 1, matricula: "241020803", refeicao: "Almoço",
          resultado: "Liberado", valor_debitado: 2.50, ocorrido_em: Time.current)

        expect { delete catraca_path(1) }.not_to change { [ PontoAcesso.count, Acesso.count ] }

        expect(response).to redirect_to(restaurantes_path)
        expect(flash[:alert]).to eq("Não é possível remover uma catraca com acessos registrados.")
      end

      it "responde 404 para catraca em restaurante inexistente" do
        post catracas_path, params: { restaurante_id: 99, codigo: "1" }

        expect(response).to have_http_status(:not_found)
      end
    end
  end

  describe "sad path sem permissão de administrador" do
    it "redireciona visitante sem login para o login do funcionário" do
      get restaurantes_path

      expect(response).to redirect_to(login_funcionario_path)
    end

    it "impede funcionário comum de cadastrar restaurante ou catraca" do
      restaurante = restaurante_com_catraca(id: 1, catraca_id: 1)
      entrar_como(criar_operador(role: "funcionario", siape: "900000-2"))

      expect {
        cadastrar_restaurante(codigo: "2", catraca_codigo: "2")
        post catracas_path, params: { restaurante_id: restaurante.id, codigo: "3" }
        delete catraca_path(1)
      }.not_to change { [ Restaurante.count, PontoAcesso.count ] }

      expect(response).to redirect_to(login_funcionario_path)
    end
  end
end
