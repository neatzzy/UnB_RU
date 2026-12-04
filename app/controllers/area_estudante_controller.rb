# Exibe a área pessoal apenas para estudantes autenticados.
class AreaEstudanteController < ApplicationController
  before_action :exigir_estudante

  # Mostra saldo e atalhos da conta estudantil corrente.
  # Argumentos: nenhum. Retorno: página da área do estudante.
  # Efeitos: nenhum após o filtro de acesso.
  def index
  end

  private

  # Impede o acesso de visitantes e de outros perfis à área estudantil.
  # Argumentos: nenhum. Retorno: redirecionamento ou continuidade da ação.
  # Efeitos: mostra alerta e envia ao login quando o perfil não é estudante.
  def exigir_estudante
    unless usuario_atual&.estudante?
      redirect_to login_estudante_path,
        alert: "Você precisa se autenticar como estudante para continuar."
    end
  end
end
