# Login e logout (#4). Os três perfis entram pela mesma tela.
class SessionsController < ApplicationController
  allow_unauthenticated_access
  layout "sessao"

  # Mostra a tela de login. Em desenvolvimento, mostra também um atalho para entrar com um
  # usuário de cada perfil.
  #
  # Argumentos:: nenhum.
  # Retorno:: nenhum.
  # Efeitos colaterais:: quem já está logado é redirecionado para a sua área; os outros veem o formulário.
  def new
    redirect_to after_authentication_url if authenticated?

    @usuarios_de_exemplo = usuarios_de_exemplo if Rails.env.development?
  end

  # Faz o login com matrícula e senha. A mensagem de erro não diz qual dos dois está errado.
  #
  # Argumentos:: nenhum; lê <tt>params[:matricula]</tt> e <tt>params[:senha]</tt>.
  # Retorno:: nenhum.
  # Efeitos colaterais:: com os dados certos, inicia a sessão e redireciona para a página pedida
  #                      ou para a área do perfil. Senão, renderiza o formulário com "Matrícula ou
  #                      senha inválidos." e status 422.
  def create
    usuario = usuario_autenticado

    if usuario
      start_new_session_for(usuario)
      redirect_to after_authentication_url
    else
      flash.now[:alert] = "Matrícula ou senha inválidos."
      render :new, status: :unprocessable_entity
    end
  end

  # Faz o logout.
  #
  # Argumentos:: nenhum.
  # Retorno:: nenhum.
  # Efeitos colaterais:: encerra a sessão e redireciona para o login com "Você saiu do sistema."
  def destroy
    terminate_session
    redirect_to login_path, notice: "Você saiu do sistema."
  end

  private

  # Usuário cuja matrícula e senha conferem.
  #
  # Argumentos:: nenhum; lê <tt>params[:matricula]</tt> e <tt>params[:senha]</tt>.
  # Retorno:: User, ou +nil+ se a matrícula não existir ou a senha não conferir.
  # Efeitos colaterais:: nenhum.
  def usuario_autenticado
    usuario = User.find_by(matricula: params[:matricula].to_s.strip)
    usuario if usuario&.authenticate(params[:senha].to_s)
  end

  # Primeiro usuário de cada perfil, para o atalho de desenvolvimento da tela de login.
  #
  # Argumentos:: nenhum.
  # Retorno:: Array de User.
  # Efeitos colaterais:: nenhum.
  def usuarios_de_exemplo
    User.perfis.keys.filter_map { |perfil| User.where(perfil: perfil).order(:id).first }
  end
end
