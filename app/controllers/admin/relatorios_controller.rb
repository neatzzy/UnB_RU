module Admin
  # Relatório global de acessos (#9) e a exportação dele em PDF (#12).
  class RelatoriosController < BaseController
    # Mostra o relatório com os filtros da URL.
    #
    # Argumentos:: nenhum; lê +restaurante_id+, +catraca_id+, +data_inicial+, +data_final+ e
    #              +pagina+ de +params+, todos opcionais.
    # Retorno:: nenhum.
    # Efeitos colaterais:: renderiza a tela. Com período invertido, mostra o erro no alerta.
    def show
      @relatorio = RelatorioGlobal.new(filtros)
      flash.now[:alert] = @relatorio.errors.full_messages.to_sentence if @relatorio.invalid?
    end

    # Gera o PDF do relatório com os mesmos filtros da tela.
    #
    # Argumentos:: nenhum; lê os filtros de #show.
    # Retorno:: nenhum.
    # Efeitos colaterais:: envia <tt>relatorio-global.pdf</tt> para download. Com período
    #                      invertido ou sem acessos, redireciona para a tela com o motivo no alerta.
    def exportar
      relatorio = RelatorioGlobal.new(filtros)
      alerta = motivo_para_nao_exportar(relatorio)
      return redirect_to(admin_relatorio_path(relatorio.parametros), alert: alerta) if alerta

      enviar_pdf(relatorio)
    end

    private

    # Diz por que o PDF não pode ser gerado: filtro inválido ou nenhum acesso.
    #
    # Argumentos:: +relatorio+, o RelatorioGlobal com os filtros.
    # Retorno:: a mensagem do alerta, ou +nil+ quando o PDF pode ser gerado.
    # Efeitos colaterais:: nenhum.
    def motivo_para_nao_exportar(relatorio)
      return relatorio.errors.full_messages.to_sentence if relatorio.invalid?

      "Não há acessos para exportar no período selecionado" if relatorio.acessos.none?
    end

    # Envia o PDF do relatório para download.
    #
    # Argumentos:: +relatorio+, o RelatorioGlobal com os filtros.
    # Retorno:: nenhum.
    # Efeitos colaterais:: responde com <tt>relatorio-global.pdf</tt> como anexo.
    def enviar_pdf(relatorio)
      send_data RelatorioGlobalPdf.new(relatorio).render, filename: "relatorio-global.pdf",
                type: "application/pdf", disposition: "attachment"
    end

    # Filtros aceitos na URL, sem os vazios.
    #
    # Argumentos:: nenhum; lê +params+.
    # Retorno:: Hash com os filtros preenchidos.
    # Efeitos colaterais:: nenhum.
    def filtros
      params.permit(:restaurante_id, :catraca_id, :data_inicial, :data_final, :pagina).to_h.compact_blank
    end
  end
end
