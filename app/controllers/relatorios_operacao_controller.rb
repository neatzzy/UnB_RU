# Relatório global da operação das catracas, restrito a administradores.
class RelatoriosOperacaoController < ApplicationController
  # Campus usado quando o filtro não é informado.
  CAMPUS_PADRAO = "Campus Darcy Ribeiro"

  before_action :exigir_administrador

  # GET /relatorio-operacao(.pdf)
  #
  # Exibe ou exporta o relatório de acessos filtrado.
  # Argumentos: +params[:data]+ (AAAA-MM-DD; padrão: hoje), +params[:turno]+
  # (padrão: "Todos") e +params[:campus]+ (padrão: CAMPUS_PADRAO).
  # Retorno: HTML do relatório ou download do PDF; se não houver operação no
  # período, redireciona ao relatório HTML com alerta.
  # Efeitos: nenhum no banco.
  def show
    carregar_relatorio
    respond_to do |formato|
      formato.html
      formato.pdf { enviar_pdf }
    end
  rescue GerarPdfRelatorioOperacao::SemOperacao => erro
    redirect_to relatorio_operacao_path(filtros), alert: erro.message
  end

  private

  # Lê os filtros e monta o relatório.
  #
  # Argumentos: +params+ da requisição.
  # Retorno: define +@data+, +@turno+, +@campus+ e +@relatorio+.
  # Efeitos: nenhum.
  def carregar_relatorio
    @data = data_param
    @turno = params[:turno].presence || "Todos"
    @campus = params[:campus].presence || CAMPUS_PADRAO
    @relatorio = RelatorioOperacao.new(**filtros)
  end

  # Agrupa os filtros atuais.
  #
  # Argumentos: nenhum.
  # Retorno: Hash com +data+, +turno+ e +campus+.
  # Efeitos: nenhum.
  def filtros
    { data: @data, turno: @turno, campus: @campus }
  end

  # Gera e envia o PDF do relatório.
  #
  # Argumentos: nenhum.
  # Retorno: resposta de download (+attachment+).
  # Efeitos: lança +GerarPdfRelatorioOperacao::SemOperacao+ se não houver acessos.
  def enviar_pdf
    send_data GerarPdfRelatorioOperacao.executar(relatorio: @relatorio),
      filename: "relatorio-operacao-#{@data.iso8601}.pdf",
      type: "application/pdf",
      disposition: "attachment"
  end

  # Interpreta a data do filtro.
  #
  # Argumentos: +params[:data]+.
  # Retorno: a data informada ou +Date.current+ se ausente ou inválida.
  # Efeitos: nenhum.
  def data_param
    Date.strptime(params[:data], "%Y-%m-%d")
  rescue Date::Error, TypeError
    Date.current
  end
end
