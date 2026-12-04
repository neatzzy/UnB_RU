module Operador
  # Configuração de ponto de acesso (#5): o funcionário escolhe o restaurante e a catraca que vai operar.
  class PontosDeAcessoController < BaseController
    # Mostra o formulário com os restaurantes e as catracas.
    #
    # Argumentos:: nenhum.
    # Retorno:: nenhum.
    # Efeitos colaterais:: renderiza o formulário.
    def edit
      @restaurantes = Restaurante.includes(:catracas).order(:nome)
    end

    # Inicia a operação na catraca escolhida.
    #
    # Argumentos:: nenhum; lê <tt>params[:restaurante_id]</tt> e <tt>params[:catraca_id]</tt>.
    # Retorno:: nenhum.
    # Efeitos colaterais:: guarda a catraca na sessão e redireciona para o terminal de validação
    #                      (303). Com catraca de outro restaurante ou offline, tira a catraca da
    #                      sessão e renderiza o formulário com o alerta e status 422.
    def update
      session.delete(:catraca_em_operacao_id)
      catraca = catraca_selecionada
      alerta = alerta_para(catraca)
      return iniciar_operacao(catraca) unless alerta

      flash.now[:alert] = alerta
      edit
      render :edit, status: :unprocessable_entity
    end

    private

    # Catraca escolhida, desde que pertença ao restaurante escolhido.
    #
    # Argumentos:: nenhum; lê <tt>params[:restaurante_id]</tt> e <tt>params[:catraca_id]</tt>.
    # Retorno:: Catraca, ou +nil+.
    # Efeitos colaterais:: nenhum.
    def catraca_selecionada
      Restaurante.find_by(id: params[:restaurante_id])&.catracas&.find_by(id: params[:catraca_id])
    end

    # Motivo para não operar a catraca escolhida.
    #
    # Argumentos:: +catraca+, ou +nil+ se a escolha for inválida.
    # Retorno:: a mensagem do alerta, ou +nil+ quando a catraca pode ser operada.
    # Efeitos colaterais:: nenhum.
    def alerta_para(catraca)
      return "Selecione um restaurante e uma catraca pertencente a ele" unless catraca

      "#{catraca.identificacao} está offline e não pode ser operada" unless catraca.online?
    end

    # Começa a operar a catraca.
    #
    # Argumentos:: +catraca+, online e do restaurante escolhido.
    # Retorno:: nenhum.
    # Efeitos colaterais:: guarda a catraca na sessão e redireciona para o terminal de validação (303).
    def iniciar_operacao(catraca)
      session[:catraca_em_operacao_id] = catraca.id
      redirect_to terminal_de_validacao_path, status: :see_other
    end
  end
end
