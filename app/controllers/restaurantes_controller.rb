# Gestão de restaurantes pela administração: listagem, cadastro com catraca
# inicial, associação de catracas e remoção. As regras ficam em
# +GerenciarRestauranteCatraca+; este controller só traduz o resultado em
# mensagens na tela.
class RestaurantesController < ApplicationController
  include RecusaOperacaoDeRestaurante

  before_action :exigir_administrador

  # GET /admin/restaurantes
  #
  # Lista restaurantes e catracas e exibe os formulários de cadastro.
  # Argumentos: nenhum.
  # Retorno: renderiza +index+.
  # Efeitos: nenhum no banco.
  def index
    @restaurantes = Restaurante.includes(:pontos_acesso).order(:id)
    @catracas = PontoAcesso.includes(:restaurante).order(:id)
  end

  # POST /admin/restaurantes
  #
  # Cadastra um restaurante com a sua catraca inicial.
  # Argumentos: +params[:codigo]+, +params[:nome]+, +params[:campus]+ e
  # +params[:catraca_codigo]+.
  # Retorno: redireciona à listagem com aviso de sucesso ou com a mensagem
  # da regra violada.
  # Efeitos: grava restaurante e catraca juntos; em caso de erro, nada é gravado.
  def create
    GerenciarRestauranteCatraca.cadastrar_com_catraca_inicial(**dados_do_restaurante)
    redirect_to restaurantes_path, notice: "Restaurante cadastrado com sucesso!"
  end

  # POST /admin/restaurantes/:id/associar_catraca
  #
  # Associa uma catraca existente ao restaurante.
  # Argumentos: +params[:id]+ do restaurante e +params[:catraca_codigo]+.
  # Retorno: redireciona à listagem com aviso de sucesso ou de erro; 404 se o
  # restaurante não existir.
  # Efeitos: altera o restaurante da catraca.
  def associar_catraca
    restaurante = Restaurante.find(params[:id])
    GerenciarRestauranteCatraca.associar_catraca!(
      catraca_id: params[:catraca_codigo],
      restaurante: restaurante
    )
    redirect_to restaurantes_path, notice: "Catraca associada com sucesso!"
  end

  # DELETE /admin/restaurantes/:id
  #
  # Remove um restaurante sem catracas.
  # Argumentos: +params[:id]+.
  # Retorno: redireciona à listagem com aviso de sucesso, ou com alerta se o
  # restaurante ainda tiver catracas; 404 se o restaurante não existir.
  # Efeitos: apaga o restaurante somente se ele não tiver catracas.
  def destroy
    restaurante = Restaurante.find(params[:id])
    remover_sem_dependentes(restaurante, restaurante.pontos_acesso,
      sucesso: "Restaurante removido.",
      recusa: "Não é possível remover um restaurante com catracas associadas.")
  end

  private

  # Campos do formulário de cadastro de restaurante.
  #
  # Argumentos: +params+ da requisição.
  # Retorno: Hash com +id+, +nome+, +campus+ e +catraca_codigo+.
  # Efeitos: nenhum.
  def dados_do_restaurante
    {
      id: params[:codigo],
      nome: params[:nome],
      campus: params[:campus],
      catraca_codigo: params[:catraca_codigo]
    }
  end
end
