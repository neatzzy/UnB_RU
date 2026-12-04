# Recebe as solicitações de recarga e apresenta o resultado ao estudante.
# As regras de pagamento e saldo ficam nos serviços.
class RecargasController < ApplicationController
  before_action :exigir_estudante
  before_action :exigir_estudante_pagante
  before_action :buscar_recarga, only: [ :show, :confirmar_pix ]

  # Abre o formulário de recarga.
  # Não recebe argumentos.
  # Resposta: a tela new.
  # No banco: cancela PIX pendentes que já venceram.
  def new
    CancelarPixExpirados.executar
  end

  # Envia os dados permitidos do formulário para SolicitarRecarga.
  # Recebe os campos pelos parâmetros da requisição.
  # Resposta: redirecionamento para a recarga ou formulário com erro 422.
  # O serviço pode criar a recarga e atualizar o saldo.
  def create
    recarga = solicitar_recarga
    redirect_to recarga_path(recarga), notice: mensagem_da_recarga(recarga)
  rescue SolicitarRecarga::Erro => erro
    flash.now[:alert] = erro.message
    render :new, status: :unprocessable_content
  end

  # Mostra uma recarga do estudante autenticado.
  # Recebe o ID pela URL; buscar_recarga carrega o registro.
  # Resposta: a tela show com a situação atual da recarga.
  # No banco: cancela PIX vencidos e recarrega o registro.
  def show
    CancelarPixExpirados.executar
    @recarga.reload
  end

  # Solicita a confirmação do PIX de demonstração.
  # Recebe o ID pela URL; buscar_recarga carrega o registro.
  # Resposta: redirecionamento para a recarga com mensagem de sucesso ou erro.
  # O serviço pode confirmar ou cancelar o PIX e atualizar o saldo.
  def confirmar_pix
    ConfirmarRecargaPix.executar(recarga: @recarga)

    redirect_to recarga_path(@recarga),
      notice: "Créditos adicionados com sucesso!"
  rescue ConfirmarRecargaPix::Erro => erro
    redirect_to recarga_path(@recarga), alert: erro.message
  end

  private

  # Chama SolicitarRecarga com os dados do formulário.
  # Não recebe argumentos; lê os parâmetros da requisição.
  # Retorna a recarga criada; lança SolicitarRecarga::Erro se for recusada.
  # O serviço pode criar a recarga e atualizar o saldo.
  def solicitar_recarga
    dados = parametros_recarga
    SolicitarRecarga.executar(
      usuario: usuario_atual,
      valor: dados[:valor],
      forma_pagamento: dados[:forma_pagamento],
      dados_cartao: parametros_cartao
    )
  end

  # Seleciona os campos aceitos para solicitar a recarga.
  # Não recebe argumentos; lê params[:recarga].
  # Retorna: parâmetros permitidos de valor e forma de pagamento.
  # Não altera o banco.
  def parametros_recarga
    params
      .fetch(:recarga, ActionController::Parameters.new)
      .permit(:valor, :forma_pagamento)
  end

  # Seleciona os campos do cartão que serão validados pelo serviço.
  # Não recebe argumentos; lê params[:cartao].
  # Retorna: um Hash com número, CPF, nome, validade e CVV.
  # Não salva esses dados no banco.
  def parametros_cartao
    params
      .fetch(:cartao, ActionController::Parameters.new)
      .permit(:numero, :cpf, :nome, :validade, :cvv)
      .to_h
  end

  # Escolhe a mensagem mostrada depois da solicitação.
  # Recebe: a recarga criada.
  # Retorna: uma String com a mensagem.
  # Não altera o banco.
  def mensagem_da_recarga(recarga)
    if recarga.confirmada?
      "Créditos adicionados com sucesso!"
    else
      "Código PIX de demonstração gerado."
    end
  end

  # Verifica se há um estudante autenticado.
  # Não recebe argumentos; utiliza usuario_atual.
  # Resultado: permite continuar ou redireciona para o login.
  # Não altera o banco.
  def exigir_estudante
    unless usuario_atual&.estudante?
      redirect_to login_estudante_path,
        alert: "Você precisa se autenticar como estudante para continuar."
    end
  end

  # Impede recargas de estudantes isentos.
  # Não recebe argumentos; roda depois de exigir_estudante.
  # Resultado: permite continuar ou redireciona para o início.
  # Não altera o banco.
  def exigir_estudante_pagante
    if usuario_atual.isento?
      redirect_to root_path,
        alert: "Estudantes do grupo 1 são isentos e não podem realizar recargas."
    end
  end

  # Busca a recarga somente entre os registros do estudante autenticado.
  # Recebe o ID por params[:id].
  # Guarda a recarga em @recarga; gera erro 404 se não a encontrar.
  # Consulta o banco sem alterar registros.
  def buscar_recarga
    @recarga = usuario_atual.recargas.find(params[:id])
  end
end
