module Estudante
  # Recarga de saldo do aluno (#2): escolha do pacote, criação da recarga e confirmação do pagamento.
  class RecargasController < BaseController
    before_action :exigir_aluno
    before_action :carregar_tarifas, only: %i[new create]

    # Abre o formulário de recarga com uma chave assinada nova. A chave evita criar duas recargas
    # quando o formulário é reenviado.
    #
    # Argumentos:: nenhum.
    # Retorno:: nenhum.
    # Efeitos colaterais:: renderiza o formulário.
    def new
      @recarga = Recarga.new(quantidade: 5, metodo: "PIX")
      @chave = verificador.generate([ current_user.id, SecureRandom.uuid ], purpose: :recarga)
    end

    # Cria a recarga pendente do formulário. Reenviar o mesmo formulário devolve a recarga já criada.
    #
    # Argumentos:: nenhum; lê <tt>params[:chave]</tt>, <tt>params[:quantidade]</tt> (ou
    #              <tt>params[:outra_quantidade]</tt>) e <tt>params[:metodo]</tt>.
    # Retorno:: nenhum.
    # Efeitos colaterais:: grava a recarga e redireciona para ela (303). Chave inválida responde 422
    #                      sem página; dados inválidos renderizam o formulário com os erros e status 422.
    def create
      @chave = params[:chave]
      chave = chave_verificada
      return head :unprocessable_entity unless chave

      @recarga = recarga_da_chave(chave)
      return render :new, status: :unprocessable_entity unless @recarga.persisted?

      redirect_to recarga_path(@recarga), status: :see_other
    end

    # Mostra uma recarga do aluno logado. A de outro aluno dá 404.
    #
    # Argumentos:: nenhum; lê <tt>params[:id]</tt>.
    # Retorno:: nenhum.
    # Efeitos colaterais:: renderiza a recarga.
    def show
      @recarga = current_user.recargas.find(params[:id])
    end

    # Pede ao provedor de pagamento a confirmação da recarga.
    #
    # Argumentos:: nenhum; lê <tt>params[:id]</tt>.
    # Retorno:: nenhum.
    # Efeitos colaterais:: aprovada, credita o saldo e cria a transação (Recarga#confirmar!).
    #                      Redireciona para a recarga (303) com o resultado: sucesso, pagamento
    #                      recusado ou ainda pendente.
    def confirmar
      @recarga = current_user.recargas.find(params[:id])
      @recarga.confirmar!
      mensagem = if @recarga.aprovada?
        { notice: "Recarga realizada com sucesso" }
      elsif @recarga.recusada?
        { alert: "Não foi possível concluir o pagamento" }
      else
        { alert: "Pagamento pendente. Aguarde a confirmação do provedor." }
      end
      redirect_to recarga_path(@recarga), status: :see_other, **mensagem
    end

    private

    # Verificador que assina e confere as chaves de recarga.
    #
    # Argumentos:: nenhum.
    # Retorno:: ActiveSupport::MessageVerifier.
    # Efeitos colaterais:: nenhum.
    def verificador = Rails.application.message_verifier(:recarga)

    # Confere a chave assinada em #new. Ela só vale para o aluno que abriu o formulário.
    #
    # Argumentos:: nenhum; lê +@chave+.
    # Retorno:: a chave, ou +nil+ se for inválida ou de outro aluno.
    # Efeitos colaterais:: nenhum.
    def chave_verificada
      usuario_id, chave = verificador.verified(@chave, purpose: :recarga)
      chave if usuario_id == current_user.id && chave.present?
    end

    # Recarga da chave. Reenviar o mesmo formulário devolve a recarga já criada, sem abrir outra.
    #
    # Argumentos:: +chave+, já verificada.
    # Retorno:: Recarga, gravada ou com os erros de validação.
    # Efeitos colaterais:: cria a recarga se ela ainda não existir.
    def recarga_da_chave(chave)
      current_user.recargas.find_by(chave: chave) || nova_recarga(chave)
    end

    # Cria a recarga com a quantidade e o método do formulário. Num envio duplo simultâneo, devolve
    # a que a outra requisição gravou primeiro.
    #
    # Argumentos:: +chave+, já verificada.
    # Retorno:: Recarga.
    # Efeitos colaterais:: grava a recarga quando ela é válida.
    def nova_recarga(chave)
      current_user.recargas.create(chave: chave, quantidade: quantidade_informada, metodo: params[:metodo])
    rescue ActiveRecord::RecordNotUnique
      # Envio duplo simultâneo: a outra requisição gravou a mesma chave primeiro.
      current_user.recargas.find_by!(chave: chave)
    end

    # Quantidade escolhida: a digitada em "outra quantidade" ou a do pacote.
    #
    # Argumentos:: nenhum; lê +params+.
    # Retorno:: String.
    # Efeitos colaterais:: nenhum.
    def quantidade_informada = params[:outra_quantidade].presence || params[:quantidade]

    # Carrega os turnos e a tarifa de referência do formulário. O pacote é cobrado pela tarifa de
    # referência; a lista de turnos mostra que cada refeição tem seu próprio preço na catraca.
    #
    # Argumentos:: nenhum.
    # Retorno:: nenhum.
    # Efeitos colaterais:: define +@turnos+ e +@tarifa_referencia+.
    def carregar_tarifas
      @turnos = TipoRefeicao.em_ordem
      @tarifa_referencia = TarifaRefeicao.referencia
    end

    # Filtro +before_action+: só aluno faz recarga.
    #
    # Argumentos:: nenhum.
    # Retorno:: nenhum.
    # Efeitos colaterais:: para os outros perfis, responde 403.
    def exigir_aluno
      head :forbidden unless current_user.aluno?
    end
  end
end
