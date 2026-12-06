# frozen_string_literal: true

# Namespace das funcionalidades da aplicacao de controle do operador.
module Operador
  # Controla a autenticacao e o encerramento de sessao dos operadores do RU.
  class SessoesController < ApplicationController
    layout 'operador'

    # Exibe a tela de autenticacao do operador.
    # args: nenhum.
    # retorna: renderiza a view operador/sessoes/new.
    # efeito: nenhum.
    def new; end

    # Autentica as credenciais do operador e inicia a sessao.
    # args: nenhum, matricula e senha vem de params.
    # retorna: redireciona para admin_restaurantes_path ou renderiza :new com status 422.
    # efeito: grava session[:user_id] no sucesso ou define flash.now[:alert] no erro.
    def create
      return render_erro('Preencha todos os campos obrigatórios') if credenciais_em_branco?

      user = autenticar_operador
      return render_erro('Credenciais inválidas') unless user

      session[:user_id] = user.id
      redirect_to admin_restaurantes_path, notice: 'Sessão autenticada com sucesso'
    end

    # Encerra a sessao atual do operador.
    # args: nenhum.
    # retorna: redireciona para operador_entrar_path.
    # efeito: remove :user_id da sessao.
    def destroy
      session.delete(:user_id)
      redirect_to operador_entrar_path
    end

    private

    # Verifica se matricula ou senha foram enviadas em branco.
    # args: nenhum, le de params.
    # retorna: Boolean (true se algum campo estiver vazio).
    # efeito: nenhum.
    def credenciais_em_branco?
      params[:matricula].to_s.strip.blank? || params[:senha].to_s.blank?
    end

    # Busca o usuario pela matricula e valida perfil de operador e senha.
    # args: nenhum, le de params.
    # retorna: User autenticado ou nil.
    # efeito: consulta a tabela users no banco de dados.
    def autenticar_operador
      user = User.find_by(matricula: params[:matricula].to_s.strip)
      user if user&.operador_autorizado? && user.authenticate(params[:senha].to_s)
    end

    # Renderiza novamente a tela de login com mensagem de erro e status 422.
    # args: mensagem (String) exibida no alerta.
    # retorna: renderiza :new com status :unprocessable_content.
    # efeito: define flash.now[:alert].
    def render_erro(mensagem)
      flash.now[:alert] = mensagem
      render :new, status: :unprocessable_content
    end
  end
end