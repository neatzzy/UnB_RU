module Operador
  # Terminal de validação (#6 e #15): o funcionário lê o QR Code ou a matrícula do aluno na catraca
  # em operação.
  class ValidacoesController < BaseController
    before_action :exigir_ponto

    # Mostra o terminal com as 10 últimas leituras e uma chave nova para a próxima leitura.
    #
    # Argumentos:: nenhum.
    # Retorno:: nenhum.
    # Efeitos colaterais:: renderiza o terminal.
    def new
      @historicos = ultimos_historicos
      @chave = nova_chave
    end

    # Processa uma leitura no modo comum ou FastPass (ValidacaoDeAcesso.processar!).
    #
    # Argumentos:: nenhum; lê <tt>params[:matricula]</tt>, <tt>params[:chave]</tt> e <tt>params[:modo]</tt>.
    # Retorno:: nenhum.
    # Efeitos colaterais:: grava a decisão e o histórico da leitura e manda o comando (liberar ou
    #                      bloquear) à catraca; liberada, também debita o saldo e cria a transação.
    #                      Renderiza o terminal com o resultado. Sem matrícula, com chave inválida ou
    #                      modo inválido responde 422; chave já usada em outra leitura responde 409.
    def create
      chave = chave_da_leitura
      return head :unprocessable_entity unless chave

      @resultado = processar_leitura(chave)
      # Guardado antes de `new`, que emite a chave da próxima leitura: o reenvio
      # de uma entrega pendente tem que repetir esta chave, e não abrir outra.
      @chave_em_entrega = params[:chave]
      new
      render :new
    rescue ValidacaoDeAcesso::EventoIncompativel
      head :conflict
    rescue ArgumentError
      head :unprocessable_entity
    end

    private

    # Verificador que assina e confere as chaves de leitura.
    #
    # Argumentos:: nenhum.
    # Retorno:: ActiveSupport::MessageVerifier.
    # Efeitos colaterais:: nenhum.
    def verificador
      Rails.application.message_verifier(:acesso)
    end

    # As 10 leituras mais recentes da catraca em operação.
    #
    # Argumentos:: nenhum.
    # Retorno:: relação de HistoricoCatraca.
    # Efeitos colaterais:: nenhum.
    def ultimos_historicos
      catraca_em_operacao.historicos_catraca.includes(:aluno, :processamento_acesso).order(data_hora: :desc).limit(10)
    end

    # Chave assinada que identifica uma única leitura: operador, catraca e um UUID. Repetir a chave
    # repete o resultado sem novo débito.
    #
    # Argumentos:: nenhum.
    # Retorno:: String com a chave assinada.
    # Efeitos colaterais:: nenhum.
    def nova_chave
      verificador.generate([ current_user.id, catraca_em_operacao.id, SecureRandom.uuid ], purpose: :acesso)
    end

    # Chave enviada com a leitura, se ela foi emitida para este operador nesta catraca.
    #
    # Argumentos:: nenhum; lê <tt>params[:matricula]</tt> e <tt>params[:chave]</tt>.
    # Retorno:: a chave, ou +nil+ sem matrícula ou com chave inválida.
    # Efeitos colaterais:: nenhum.
    def chave_da_leitura
      return if params[:matricula].blank?

      usuario_id, catraca_id, chave = verificador.verified(params[:chave], purpose: :acesso)
      chave if emitida_aqui?(usuario_id, catraca_id) && chave.present?
    end

    # Diz se a chave foi emitida para o operador logado e a catraca em operação.
    #
    # Argumentos:: +usuario_id+ e +catraca_id+, lidos da chave.
    # Retorno:: +true+ ou +false+.
    # Efeitos colaterais:: nenhum.
    def emitida_aqui?(usuario_id, catraca_id) = [ usuario_id, catraca_id ] == [ current_user.id, catraca_em_operacao.id ]

    # Passa a leitura para ValidacaoDeAcesso.processar!.
    #
    # Argumentos:: +chave+, já verificada; lê <tt>params[:matricula]</tt> e <tt>params[:modo]</tt>.
    # Retorno:: o ProcessamentoAcesso da leitura.
    # Efeitos colaterais:: os de ValidacaoDeAcesso.processar!: grava a decisão e o histórico, manda
    #                      o comando à catraca e, se liberada, debita o saldo e cria a transação.
    def processar_leitura(chave)
      ValidacaoDeAcesso.processar!(catraca: catraca_em_operacao, matricula: params[:matricula].to_s.strip,
                                   chave: chave, modo: params[:modo].to_s)
    end
  end
end
