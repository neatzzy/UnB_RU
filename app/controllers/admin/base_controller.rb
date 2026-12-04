# Telas da Administração Geral, restritas ao perfil de administrador.
module Admin
  # Base dos controllers da Administração Geral: exige perfil de administrador e usa o layout "admin".
  class BaseController < ApplicationController
    layout "admin"

    before_action :exigir_administrador

    private

    # Roda o bloco que grava o registro e trata a duplicata barrada pelo índice único do banco.
    # A validação de unicidade não impede duas requisições simultâneas; o índice impede, e o
    # erro do banco vira a mesma mensagem da validação.
    #
    # Argumentos:: +registro+, o model sendo gravado; +erro+, a chave de i18n da mensagem; e um
    #              bloco com o +save+ ou o +update+.
    # Retorno:: o valor do bloco, ou +false+ quando o banco recusa a duplicata.
    # Efeitos colaterais:: grava o registro pelo bloco. Com duplicata, adiciona +erro+ em
    #                      <tt>registro.errors[:base]</tt>.
    def salvar_sem_duplicar(registro, erro)
      yield
    rescue ActiveRecord::RecordNotUnique
      registro.errors.add(:base, erro)
      false
    end

    # Filtro +before_action+ que barra quem não é administrador.
    #
    # Argumentos:: nenhum.
    # Retorno:: nenhum.
    # Efeitos colaterais:: redireciona aluno e funcionário para +home_path+ com o alerta
    #                      "Acesso restrito a administradores".
    def exigir_administrador
      return if current_user.administrador?

      redirect_to home_path, alert: "Acesso restrito a administradores"
    end
  end
end
