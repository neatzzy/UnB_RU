# Relatório global de acessos de todos os restaurantes, restrito à
# administração. A consulta fica em +ConsultarRelatorioGlobalAcessos+.
class RelatorioAcessosController < ApplicationController
  before_action :exigir_administrador

  # GET /admin/relatorio_acessos
  #
  # Mostra os acessos, do mais recente para o mais antigo, com filtros e
  # agrupamento opcionais.
  # Argumentos: +params[:restaurante]+ e +params[:catraca]+ (nomes, opcionais)
  # e +params[:agrupar_por]+ ("restaurante", "catraca" ou vazio).
  # Retorno: renderiza +show+ com +@registros+ e +@grupos+.
  # Efeitos: nenhum no banco.
  def show
    @consulta = ConsultarRelatorioGlobalAcessos.new(
      restaurante: params[:restaurante],
      catraca: params[:catraca],
      agrupar_por: params[:agrupar_por]
    )
    @registros = @consulta.registros
    @grupos = @consulta.agrupado
  end
end
