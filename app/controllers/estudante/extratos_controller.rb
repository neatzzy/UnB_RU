module Estudante
  # Extrato do aluno (#3), comprovante de cada lançamento e exportação em PDF (#11).
  class ExtratosController < BaseController
    # Mostra o extrato do mês ou do período filtrado, com os indicadores e os lançamentos paginados.
    #
    # Argumentos:: nenhum; lê +data_inicial+, +data_final+, +tipo+, +restaurante_id+, +metodo+ e
    #              +pagina+ de +params+, todos opcionais.
    # Retorno:: nenhum.
    # Efeitos colaterais:: renderiza o extrato.
    def show
      @extrato = Extrato.new(current_user, filtros)
    end

    # Mostra o comprovante de um lançamento do usuário logado. O de outro usuário dá 404.
    #
    # Argumentos:: nenhum; lê <tt>params[:id]</tt>.
    # Retorno:: nenhum.
    # Efeitos colaterais:: renderiza o comprovante.
    def comprovante
      @transacao = current_user.transacoes.find(params[:id])
    end

    # Gera o PDF do extrato com os filtros da tela.
    #
    # Argumentos:: nenhum; lê os filtros de #show.
    # Retorno:: nenhum.
    # Efeitos colaterais:: envia <tt>extrato-refeicoes.pdf</tt> para download. Sem lançamentos no
    #                      período, redireciona para o extrato com o alerta.
    def exportar
      extrato = Extrato.new(current_user, filtros)
      if extrato.filtradas.none?
        redirect_to extrato_path(extrato.parametros), alert: "Não há lançamentos no período selecionado"
      else
        send_data ExtratoPdf.new(extrato).render, filename: "extrato-refeicoes.pdf",
                  type: "application/pdf", disposition: "attachment"
      end
    end

    private

    # Filtros aceitos na URL.
    #
    # Argumentos:: nenhum; lê +params+.
    # Retorno:: os parâmetros permitidos.
    # Efeitos colaterais:: nenhum.
    def filtros
      params.permit(:data_inicial, :data_final, :tipo, :restaurante_id, :metodo, :pagina)
    end
  end
end
