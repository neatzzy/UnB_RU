# Combina o cardápio cadastrado para hoje com a programação semanal.
class CardapiosController < ApplicationController
  # Exibe as refeições do dia, priorizando registros persistidos por tipo.
  # Argumentos: nenhum; usa a data corrente.
  # Retorno: página com refeições ordenadas pelo horário de início.
  # Efeitos: apenas consulta dados; mostra aviso se o banco falhar.
  def show
    persistidas = refeicoes_persistidas
    semanais = CardapioSemanal.para(Date.current)
    @refeicoes = (semanais.map { |refeicao| persistidas.delete(refeicao.tipo) || refeicao } + persistidas.values).sort_by(&:inicio)
  end

  private

  # Busca as refeições do banco e as indexa pelo tipo.
  # Argumentos: nenhum; usa a data corrente.
  # Retorno: hash por tipo; retorna hash vazio se a consulta falhar.
  # Efeitos: registra aviso no log e marca a indisponibilidade para a página.
  def refeicoes_persistidas
    Refeicao.na_data(Date.current).index_by(&:tipo)
  rescue ActiveRecord::ConnectionNotEstablished, ActiveRecord::StatementInvalid => erro
    Rails.logger.warn("Consulta ao cardápio no banco indisponível: #{erro.class}")
    @cardapio_banco_indisponivel = true
    {}
  end
end
