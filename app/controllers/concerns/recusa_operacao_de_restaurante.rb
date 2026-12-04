# Respostas comuns da gestão de restaurantes e catracas: um
# +GerenciarRestauranteCatraca::ErroValidacao+ leva de volta à listagem de
# restaurantes com a mensagem do erro, e a remoção é recusada quando o
# registro ainda tem dependentes.
module RecusaOperacaoDeRestaurante
  extend ActiveSupport::Concern

  included do
    rescue_from GerenciarRestauranteCatraca::ErroValidacao, with: :recusar_operacao
  end

  private

  # Volta à listagem de restaurantes mostrando a regra de negócio violada.
  #
  # Argumentos: +erro+, um +GerenciarRestauranteCatraca::ErroValidacao+.
  # Retorno: redireciona a +restaurantes_path+ com +alert+.
  # Efeitos: nenhum no banco.
  def recusar_operacao(erro)
    redirect_to restaurantes_path, alert: erro.message
  end

  # Remove o registro somente se ele não tiver dependentes.
  #
  # Argumentos: +registro+ a remover; +dependentes+, relação que impede a
  # remoção quando não está vazia; +sucesso+ e +recusa+, mensagens exibidas.
  # Retorno: redireciona a +restaurantes_path+ com +notice+ ou +alert+.
  # Efeitos: apaga o registro se não houver dependentes.
  def remover_sem_dependentes(registro, dependentes, sucesso:, recusa:)
    if dependentes.exists?
      redirect_to restaurantes_path, alert: recusa
    else
      registro.destroy
      redirect_to restaurantes_path, notice: sucesso
    end
  end
end
