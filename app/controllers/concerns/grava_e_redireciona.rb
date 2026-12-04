# Resposta padrão dos formulários da administração que gravam um registro e
# voltam para a mesma listagem, mostrando sucesso ou os erros de validação.
module GravaERedireciona
  extend ActiveSupport::Concern

  private

  # Tenta gravar o registro e redireciona com o resultado.
  #
  # Argumentos: +registro+ (model ainda não salvo), +destino+ (caminho da
  # listagem) e +sucesso+ (mensagem exibida se gravar).
  # Retorno: redireciona ao +destino+ com +notice+ de sucesso ou com +alert+
  # contendo as mensagens de erro separadas por vírgula.
  # Efeitos: grava o registro se for válido.
  def gravar_e_redirecionar(registro, destino, sucesso)
    if registro.save
      redirect_to destino, notice: sucesso
    else
      redirect_to destino, alert: registro.errors.full_messages.join(", ")
    end
  end
end
