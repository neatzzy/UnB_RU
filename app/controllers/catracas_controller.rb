# Cadastro e remoção de catracas de um restaurante pela administração.
# As regras ficam em +GerenciarRestauranteCatraca+.
class CatracasController < ApplicationController
  include RecusaOperacaoDeRestaurante

  before_action :exigir_administrador

  # POST /admin/catracas
  #
  # Cadastra uma nova catraca em um restaurante existente.
  # Argumentos: +params[:restaurante_id]+, +params[:codigo]+ (1 a 6) e
  # +params[:nome]+ opcional.
  # Retorno: redireciona à listagem de restaurantes com aviso de sucesso ou
  # com a mensagem da regra violada; 404 se o restaurante não existir.
  # Efeitos: grava a catraca.
  def create
    restaurante = Restaurante.find(params[:restaurante_id])
    GerenciarRestauranteCatraca.cadastrar_catraca(
      id: params[:codigo],
      nome: params[:nome],
      restaurante: restaurante
    )
    redirect_to restaurantes_path, notice: "Catraca cadastrada com sucesso!"
  end

  # DELETE /admin/catracas/:id
  #
  # Remove uma catraca sem acessos registrados.
  # Argumentos: +params[:id]+.
  # Retorno: redireciona à listagem de restaurantes com aviso de sucesso, ou
  # com alerta se a catraca já tiver acessos; 404 se não existir.
  # Efeitos: apaga a catraca somente se ela não tiver acessos, preservando o
  # histórico usado pelos relatórios.
  def destroy
    catraca = PontoAcesso.find(params[:id])
    remover_sem_dependentes(catraca, catraca.acessos,
      sucesso: "Catraca removida.",
      recusa: "Não é possível remover uma catraca com acessos registrados.")
  end
end
