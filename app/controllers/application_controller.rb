# Compartilha a sessão e as regras de acesso entre as páginas do RU.
class ApplicationController < ActionController::Base
  allow_browser versions: :modern

  stale_when_importmap_changes

  helper_method :usuario_atual

  private

  # Recupera a conta pelo ID guardado na sessão HTTP.
  # Argumentos: nenhum. Retorno: +User+ ou +nil+ se a sessão não existir.
  # Efeitos: consulta o banco e memoriza a conta durante a requisição.
  def usuario_atual
    @usuario_atual ||= User.find_by(id: session[:user_id]) if session[:user_id]
  end

  # Autoriza funcionários e administradores na área institucional.
  # Retorno: continuação da ação ou redirecionamento ao login institucional.
  # Efeitos: exibe um alerta quando o perfil não é operador.
  def exigir_funcionario
    redirect_to login_funcionario_path, alert: "Faça login como funcionário para continuar." unless usuario_atual&.operador?
  end

  # Restringe a operação aos administradores autenticados.
  # Retorno: continuação da ação ou redirecionamento ao login institucional.
  # Efeitos: exibe um alerta quando a conta não é administradora.
  def exigir_administrador
    unless usuario_atual&.administrador?
      redirect_to login_funcionario_path,
        alert: "Faça login como administrador para continuar."
    end
  end
end
