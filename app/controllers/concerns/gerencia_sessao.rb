# Reúne as respostas de autenticação usadas pelo cadastro e pelos dois logins.
module GerenciaSessao
  private

  # Autentica a conta e redireciona após um cadastro ou login bem-sucedido.
  # Argumentos: +usuario+ é a conta; +destino+ é a rota; +mensagem+ é o aviso.
  # Retorno: resposta de redirecionamento.
  # Efeitos: descarta a sessão anterior e grava o ID do usuário na nova sessão.
  def iniciar_sessao(usuario, destino:, mensagem:)
    reset_session
    session[:user_id] = usuario.id
    redirect_to destino, notice: mensagem
  end

  # Encerra o acesso da conta corrente.
  # Argumento: +destino+ é a rota de login após a saída.
  # Retorno: resposta de redirecionamento.
  # Efeitos: apaga a sessão e mostra a confirmação de saída.
  def encerrar_sessao(destino:)
    reset_session
    redirect_to destino, notice: "Sessão encerrada."
  end

  # Reexibe o formulário após credenciais ausentes ou inválidas.
  # Argumento: +mensagem+ explica a recusa ao usuário.
  # Retorno: resposta HTTP 422 com o formulário de login.
  # Efeitos: define um alerta apenas para a resposta atual; não cria sessão.
  def recusar_login(mensagem)
    flash.now[:alert] = mensagem
    render :new, status: :unprocessable_entity
  end
end
