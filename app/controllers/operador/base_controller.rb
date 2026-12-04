# Telas do Terminal Operacional, usadas pelo funcionário na catraca.
module Operador
  # Base dos controllers do Terminal Operacional: exigem perfil de funcionário e usam o layout "operador".
  class BaseController < ApplicationController
    layout "operador"
    before_action :exigir_funcionario
    helper_method :catraca_em_operacao

    private

    # Filtro +before_action+ que barra quem não é funcionário.
    #
    # Argumentos:: nenhum.
    # Retorno:: nenhum.
    # Efeitos colaterais:: redireciona os outros perfis para +home_path+ com o alerta "Acesso restrito
    #                      a funcionários".
    def exigir_funcionario
      redirect_to home_path, alert: "Acesso restrito a funcionários" unless current_user.funcionario?
    end

    # Catraca que o funcionário escolheu operar. Ela fica na sessão, que o login e o logout apagam;
    # +funcionario_id+ na catraca é só o responsável cadastral.
    #
    # Argumentos:: nenhum.
    # Retorno:: Catraca, ou +nil+ se nenhuma foi escolhida ou se ela ficou offline.
    # Efeitos colaterais:: nenhum.
    def catraca_em_operacao
      @catraca_em_operacao ||= Catraca.includes(:restaurante).find_by(id: session[:catraca_em_operacao_id], online: true)
    end

    # Filtro +before_action+ das telas que precisam de uma catraca em operação.
    #
    # Argumentos:: nenhum.
    # Retorno:: nenhum.
    # Efeitos colaterais:: sem catraca online escolhida, tira a catraca da sessão e redireciona para
    #                      a configuração de ponto com o alerta.
    def exigir_ponto
      return if catraca_em_operacao

      session.delete(:catraca_em_operacao_id)
      redirect_to configuracao_de_ponto_path, alert: "Selecione uma catraca online para iniciar a operação"
    end
  end
end
