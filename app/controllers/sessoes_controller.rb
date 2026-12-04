# Controla o login e a saída de funcionários e administradores.
class SessoesController < ApplicationController
  include GerenciaSessao

  # Exibe o formulário de login institucional.
  # Argumentos: nenhum. Retorno: página do formulário. Efeitos: nenhum.
  def new; end

  # Autentica pelo SIAPE ou SIGAA e pela senha da mesma conta.
  # Argumentos: lê +identificador+ e +senha+ dos parâmetros HTTP.
  # Retorno: redireciona à área do funcionário ou responde 422 com o formulário.
  # Efeitos: no sucesso, substitui a sessão; no erro, exibe um alerta.
  def create
    identificador = params[:identificador].to_s.strip
    senha = params[:senha].to_s
    return recusar_login("Matrícula SIAPE/SIGAA e senha são obrigatórias.") if identificador.blank? || senha.blank?

    usuario = User.autenticar_funcionario(identificador, senha)
    unless usuario
      return recusar_login("Não foi possível entrar. Confira sua matrícula SIAPE ou usuário SIGAA e sua senha.")
    end

    iniciar_sessao(usuario, destino: area_funcionario_path, mensagem: "Login realizado com sucesso.")
  end

  # Encerra a sessão de funcionário ou administrador.
  # Argumentos: nenhum. Retorno: redireciona ao login institucional.
  # Efeitos: apaga a sessão corrente.
  def destroy
    encerrar_sessao(destino: login_funcionario_path)
  end
end
