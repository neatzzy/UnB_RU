module Admin
  # Cadastro, edição e remoção das unidades do RU (#8).
  class RestaurantesController < BaseController
    before_action :carregar_restaurante, only: %i[edit update destroy]

    # Lista as unidades em ordem alfabética, com as catracas.
    #
    # Argumentos:: nenhum.
    # Retorno:: nenhum.
    # Efeitos colaterais:: renderiza a lista.
    def index
      @restaurantes = Restaurante.includes(:catracas).order(:nome)
    end

    # Abre o formulário de cadastro de unidade.
    #
    # Argumentos:: nenhum.
    # Retorno:: nenhum.
    # Efeitos colaterais:: renderiza o formulário.
    def new
      @restaurante = Restaurante.new
    end

    # Cadastra uma unidade com o nome e o número de pisos do formulário.
    #
    # Argumentos:: nenhum; lê <tt>params[:restaurante]</tt>.
    # Retorno:: nenhum.
    # Efeitos colaterais:: grava o restaurante e redireciona para a lista com aviso de sucesso.
    #                      Se for inválido ou o nome já existir, renderiza o formulário com os
    #                      erros e status 422.
    def create
      @restaurante = Restaurante.new(restaurante_params)

      if salvar_sem_duplicar(@restaurante, :nome_em_uso) { @restaurante.save }
        redirect_to admin_restaurantes_path, notice: "Restaurante cadastrado com sucesso"
      else
        render :new, status: :unprocessable_entity
      end
    end

    # Abre o formulário de edição da unidade.
    #
    # Argumentos:: nenhum.
    # Retorno:: nenhum.
    # Efeitos colaterais:: renderiza o formulário.
    def edit
    end

    # Atualiza o nome e o número de pisos da unidade.
    #
    # Argumentos:: nenhum; lê <tt>params[:id]</tt> e <tt>params[:restaurante]</tt>.
    # Retorno:: nenhum.
    # Efeitos colaterais:: grava as mudanças e redireciona para a lista com aviso de sucesso.
    #                      Se for inválido, renderiza o formulário com os erros e status 422.
    def update
      if salvar_sem_duplicar(@restaurante, :nome_em_uso) { @restaurante.update(restaurante_params) }
        redirect_to admin_restaurantes_path, notice: "Restaurante atualizado com sucesso"
      else
        render :edit, status: :unprocessable_entity
      end
    end

    # Remove a unidade. Unidade com catracas não é removida.
    #
    # Argumentos:: nenhum; lê <tt>params[:id]</tt>.
    # Retorno:: nenhum.
    # Efeitos colaterais:: apaga o restaurante, as refeições e as inscrições no FastPass dele, e
    #                      desvincula as transações. Redireciona para a lista com aviso de sucesso,
    #                      ou com o erro quando ainda há catracas.
    def destroy
      if @restaurante.destroy
        redirect_to admin_restaurantes_path, notice: "Restaurante removido com sucesso"
      else
        redirect_to admin_restaurantes_path, alert: @restaurante.errors.full_messages.to_sentence
      end
    end

    private

    # Carrega a unidade da URL para edit, update e destroy.
    #
    # Argumentos:: nenhum; lê <tt>params[:id]</tt>.
    # Retorno:: o Restaurante.
    # Efeitos colaterais:: define +@restaurante+. Id inexistente responde 404.
    def carregar_restaurante
      @restaurante = Restaurante.find(params[:id])
    end

    # Campos aceitos do formulário de unidade.
    #
    # Argumentos:: nenhum; lê <tt>params[:restaurante]</tt>.
    # Retorno:: os parâmetros +nome+ e +numero_de_pisos+.
    # Efeitos colaterais:: nenhum.
    def restaurante_params
      params.expect(restaurante: [ :nome, :numero_de_pisos ])
    end
  end
end
