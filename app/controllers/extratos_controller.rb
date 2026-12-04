# Mostra o extrato do estudante e permite baixar os mesmos dados em PDF.
# Usa a verificação de acesso herdada de AreaEstudanteController.
class ExtratosController < AreaEstudanteController
  # Consulta o extrato do estudante autenticado.
  # Recebe pela requisição o formato e, opcionalmente, a matrícula.
  # Resposta: página HTML, download PDF ou recusa de acesso.
  # Consulta o banco, sem alterar saldo ou registros.
  def show
    return recusar_outra_matricula if outra_matricula?

    @extrato = ExtratoDoEstudante.new(usuario_atual)

    respond_to do |formato|
      formato.html
      formato.pdf { enviar_pdf }
    end
  rescue GerarPdfDoExtrato::SemRegistros => erro
    redirect_to extrato_path, alert: erro.message
  end

  private

  # Confere se foi solicitada uma matrícula diferente da conta atual.
  # Não recebe argumentos; lê params e usuario_atual.
  # Retorna: true ou false.
  # Não altera o banco.
  def outra_matricula?
    params[:matricula].present? &&
      params[:matricula] != usuario_atual.matricula
  end

  # Recusa a tentativa de acessar dados de outro estudante.
  # Não recebe argumentos.
  # Resposta: mensagem de recusa com status 403.
  # Não consulta nem altera o extrato.
  def recusar_outra_matricula
    render plain: "Você não pode exportar dados de outro estudante.",
      status: :forbidden
  end

  # Gera e envia o PDF usando o extrato já consultado.
  # Não recebe argumentos; utiliza @extrato.
  # Resposta: arquivo PDF para download.
  # Não altera o banco. O serviço lança SemRegistros se o extrato estiver vazio.
  def enviar_pdf
    arquivo = GerarPdfDoExtrato.executar(extrato: @extrato)

    send_data arquivo,
      filename: "extrato-#{usuario_atual.matricula}.pdf",
      type: "application/pdf",
      disposition: "attachment"
  end
end
