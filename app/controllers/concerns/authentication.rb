# Autenticação por sessão, com a mesma API do gerador de autenticação do Rails 8. Toda rota
# exige login; os controllers públicos (cadastro e login) chamam +allow_unauthenticated_access+.
module Authentication
  extend ActiveSupport::Concern

  included do
    before_action :require_authentication
    helper_method :authenticated?, :current_user
  end

  class_methods do
    # Libera as actions do controller do login obrigatório.
    #
    # Argumentos:: +options+, repassadas ao +skip_before_action+ (por exemplo, +only:+).
    # Retorno:: nenhum.
    # Efeitos colaterais:: tira o filtro #require_authentication dessas actions.
    def allow_unauthenticated_access(**options)
      skip_before_action :require_authentication, **options
    end
  end

  private

  # Diz se há usuário logado.
  #
  # Argumentos:: nenhum.
  # Retorno:: +true+ ou +false+.
  # Efeitos colaterais:: nenhum.
  def authenticated?
    current_user.present?
  end

  # Usuário logado, pelo id guardado na sessão.
  #
  # Argumentos:: nenhum.
  # Retorno:: User, ou +nil+ sem login.
  # Efeitos colaterais:: guarda o usuário em +Current.user+.
  def current_user
    Current.user ||= User.find_by(id: session[:user_id])
  end

  # Filtro +before_action+ que exige login.
  #
  # Argumentos:: nenhum.
  # Retorno:: nenhum.
  # Efeitos colaterais:: sem login, guarda na sessão a página pedida (só em GET) e redireciona
  #                      para o login com o alerta "Faça login para continuar."
  def require_authentication
    return if authenticated?

    session[:return_to_after_authenticating] = request.url if request.get? || request.head?
    redirect_to login_path, alert: "Faça login para continuar."
  end

  # Inicia a sessão depois do login. A sessão é recriada para evitar fixação de sessão, e a
  # página pedida antes do login é mantida.
  #
  # Argumentos:: +user+, o User autenticado.
  # Retorno:: nenhum.
  # Efeitos colaterais:: troca a sessão, grava o id do usuário nela e define +Current.user+.
  def start_new_session_for(user)
    destino = session[:return_to_after_authenticating]
    reset_session # evita fixação de sessão
    session[:user_id] = user.id
    session[:return_to_after_authenticating] = destino if destino
    Current.user = user
  end

  # Encerra a sessão (logout).
  #
  # Argumentos:: nenhum.
  # Retorno:: nenhum.
  # Efeitos colaterais:: apaga a sessão e limpa +Current.user+.
  def terminate_session
    Current.user = nil
    reset_session
  end

  # Para onde ir depois do login: a página pedida antes dele ou a página inicial do perfil.
  #
  # Argumentos:: nenhum.
  # Retorno:: String com o caminho.
  # Efeitos colaterais:: tira a página pedida da sessão.
  def after_authentication_url
    session.delete(:return_to_after_authenticating) || pagina_inicial_de(current_user)
  end

  # Página inicial de cada perfil.
  #
  # Argumentos:: +usuario+, o User logado.
  # Retorno:: o caminho da configuração de ponto (funcionário), da gestão de restaurantes
  #           (administrador) ou de <tt>/home</tt> (aluno).
  # Efeitos colaterais:: nenhum.
  def pagina_inicial_de(usuario)
    case usuario.perfil
    when "funcionario" then configuracao_de_ponto_path
    when "administrador" then admin_restaurantes_path
    else home_path
    end
  end
end
