module Estudante
  # Tela inicial do estudante, com o cardápio da refeição em andamento (#10).
  class HomeController < BaseController
    # Mostra o cardápio do turno atual no restaurante escolhido.
    #
    # Argumentos:: nenhum; lê <tt>params[:restaurante_id]</tt>, opcional.
    # Retorno:: nenhum.
    # Efeitos colaterais:: renderiza a tela. Fora dos turnos, ela avisa que não há cardápio.
    def index
      @restaurantes = Restaurante.order(:nome)
      @restaurante = restaurante_selecionado
      @agora = Time.current
      @turno_atual = TipoRefeicao.vigente_em(@agora)
      @refeicao_atual = refeicao_atual
    end

    private

    # Restaurante escolhido no seletor ou, sem escolha válida, o primeiro da lista.
    #
    # Argumentos:: nenhum; lê <tt>params[:restaurante_id]</tt>.
    # Retorno:: Restaurante, ou +nil+ sem restaurantes cadastrados.
    # Efeitos colaterais:: nenhum.
    def restaurante_selecionado
      (params[:restaurante_id].present? && @restaurantes.find_by(id: params[:restaurante_id])) || @restaurantes.first
    end

    # Cardápio do turno em andamento no restaurante selecionado.
    #
    # Argumentos:: nenhum.
    # Retorno:: Refeicao, ou +nil+ fora dos turnos ou sem cardápio cadastrado.
    # Efeitos colaterais:: nenhum.
    def refeicao_atual
      return unless @restaurante && @turno_atual

      @restaurante.refeicoes.find_by(data: @agora.to_date, tipo_refeicao: @turno_atual)
    end
  end
end
