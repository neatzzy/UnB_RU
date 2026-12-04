# Exibe a área institucional após verificar o perfil de operador.
class FuncionariosController < ApplicationController
  before_action :exigir_funcionario

  # Mostra a área do funcionário autenticado.
  # Argumentos: nenhum. Retorno: página da área institucional.
  # Efeitos: o filtro de acesso redireciona visitantes ao login.
  def index; end
end
