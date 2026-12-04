# Controla o login e a saída de contas com perfil de estudante.
class SessoesEstudantesController < ApplicationController
  include GerenciaSessao

  # Exibe o formulário de login do estudante.
  # Argumentos: nenhum. Retorno: página do formulário. Efeitos: nenhum.
  def new; end

  # Valida matrícula e senha e abre a sessão da conta estudantil encontrada.
  # Argumentos: lê +matricula+ e +senha+ dos parâmetros HTTP.
  # Retorno: redireciona ao início no sucesso ou responde 422 no erro.
  # Efeitos: no sucesso, substitui a sessão; no erro, exibe um alerta genérico.
  def create
    matricula = params[:matricula].to_s.strip
    senha = params[:senha].to_s

    return recusar_login("Matrícula e senha são obrigatórias.") if matricula.blank? || senha.blank?

    estudante = estudante_autenticado(matricula, senha)
    return recusar_login("Matrícula ou senha incorreta.") unless estudante

    iniciar_sessao(estudante, destino: root_path, mensagem: "Login realizado com sucesso.")
  end

  # Encerra a sessão do estudante.
  # Argumentos: nenhum. Retorno: redireciona ao login do estudante.
  # Efeitos: apaga a sessão corrente.
  def destroy
    encerrar_sessao(destino: login_estudante_path)
  end

  private

  # Busca o estudante pela matrícula e confere a senha.
  # Argumentos: +matricula+ e +senha+ informadas no formulário.
  # Retorno: o +User+ estudante quando a senha confere; senão +nil+ ou +false+.
  # Efeitos: consulta o banco; não abre sessão.
  def estudante_autenticado(matricula, senha)
    estudante = User.find_by(role: "estudante", matricula: matricula)
    estudante&.authenticate(senha)
  end
end
