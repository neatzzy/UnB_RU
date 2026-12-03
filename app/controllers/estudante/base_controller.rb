# Telas do Portal do Estudante.
module Estudante
  # Base dos controllers do Portal do Estudante: exigem login e usam o layout "estudante".
  class BaseController < ApplicationController
    layout "estudante"

    private

    # Filtro +before_action+ das telas do FastPass, que são só para alunos. O funcionário também
    # usa o portal (home e extrato).
    #
    # Argumentos:: nenhum.
    # Retorno:: nenhum.
    # Efeitos colaterais:: redireciona os outros perfis para +home_path+ com o alerta "O FastPass é
    #                      exclusivo para alunos".
    def exigir_aluno
      return if current_user.aluno?

      redirect_to home_path, alert: "O FastPass é exclusivo para alunos"
    end
  end
end
