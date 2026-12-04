module Admin
  # Associação, edição, remoção e disponibilidade (online ou offline) das catracas (#8).
  class CatracasController < BaseController
    # Abre o formulário de nova catraca, com "Catraca online" marcado.
    #
    # Argumentos:: nenhum; lê <tt>params[:restaurante_id]</tt>, opcional.
    # Retorno:: nenhum.
    # Efeitos colaterais:: renderiza o formulário.
    def new
      @catraca = Catraca.new(restaurante_id: params[:restaurante_id], online: true)
    end

    # Associa uma catraca a uma unidade.
    #
    # Argumentos:: nenhum; lê <tt>params[:catraca]</tt>.
    # Retorno:: nenhum.
    # Efeitos colaterais:: grava a catraca e redireciona para a gestão com aviso de sucesso. Com
    #                      número repetido no restaurante ou piso inválido, renderiza o formulário
    #                      com os erros e status 422.
    def create
      @catraca = Catraca.new(catraca_params)

      if salvar_sem_duplicar(@catraca, :numero_em_uso) { @catraca.save }
        redirect_to admin_restaurantes_path, notice: "Catraca associada com sucesso"
      else
        render :new, status: :unprocessable_entity
      end
    end

    # Abre o formulário de edição da catraca.
    #
    # Argumentos:: nenhum; lê <tt>params[:id]</tt>.
    # Retorno:: nenhum.
    # Efeitos colaterais:: renderiza o formulário.
    def edit
      @catraca = Catraca.find(params[:id])
    end

    # Muda o número e o piso da catraca. O restaurante é fixo e a disponibilidade tem ação própria.
    #
    # Argumentos:: nenhum; lê <tt>params[:id]</tt> e <tt>params[:catraca]</tt>.
    # Retorno:: nenhum.
    # Efeitos colaterais:: grava as mudanças e redireciona para a gestão com aviso de sucesso.
    #                      Se for inválido, renderiza o formulário com os erros e status 422.
    def update
      @catraca = Catraca.find(params[:id])

      if salvar_sem_duplicar(@catraca, :numero_em_uso) { @catraca.update(params.expect(catraca: [ :numero, :piso ])) }
        redirect_to admin_restaurantes_path, notice: "Catraca atualizada com sucesso"
      else
        render :edit, status: :unprocessable_entity
      end
    end

    # Remove a catraca. Catraca que já registrou acessos não é removida.
    #
    # Argumentos:: nenhum; lê <tt>params[:id]</tt>.
    # Retorno:: nenhum.
    # Efeitos colaterais:: apaga a catraca, desvincula as transações dela e redireciona para a
    #                      gestão com aviso de sucesso, ou com o erro quando ela tem acessos.
    def destroy
      catraca = Catraca.find(params[:id])

      if catraca.destroy
        redirect_to admin_restaurantes_path, notice: "Catraca removida com sucesso"
      else
        redirect_to admin_restaurantes_path, alert: catraca.errors.full_messages.to_sentence
      end
    end

    # Coloca a catraca online ou offline. Catraca offline não pode ser escolhida no Configurar
    # Ponto e bloqueia as leituras no terminal. Recebe o estado desejado, e não um "inverter":
    # clique duplo ou reenvio não desfazem a ação.
    #
    # Argumentos:: nenhum; lê <tt>params[:id]</tt> e <tt>params[:online]</tt>.
    # Retorno:: nenhum.
    # Efeitos colaterais:: grava +online+ na catraca e redireciona para a gestão com o novo estado.
    def disponibilidade
      catraca = Catraca.find(params[:id])
      catraca.update!(online: online_desejado)
      redirect_to admin_restaurantes_path, notice: aviso_de_disponibilidade(catraca)
    end

    private

    # Lê <tt>params[:online]</tt> como booleano.
    #
    # Argumentos:: nenhum.
    # Retorno:: +true+ ou +false+.
    # Efeitos colaterais:: nenhum.
    def online_desejado = ActiveModel::Type::Boolean.new.cast(params.require(:online))

    # Aviso mostrado depois de mudar a disponibilidade.
    #
    # Argumentos:: +catraca+, já atualizada.
    # Retorno:: String como "Catraca 01 do RU Gama está offline".
    # Efeitos colaterais:: nenhum.
    def aviso_de_disponibilidade(catraca)
      "#{catraca.identificacao} do #{catraca.restaurante.nome} está #{catraca.online? ? 'online' : 'offline'}"
    end

    # Campos aceitos do formulário de nova catraca.
    #
    # Argumentos:: nenhum; lê <tt>params[:catraca]</tt>.
    # Retorno:: os parâmetros +restaurante_id+, +numero+, +piso+ e +online+.
    # Efeitos colaterais:: nenhum.
    def catraca_params
      params.expect(catraca: [ :restaurante_id, :numero, :piso, :online ])
    end
  end
end
