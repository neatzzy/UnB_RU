# Confirma um PIX de demonstração e adiciona os créditos uma única vez.
class ConfirmarRecargaPix
  # Erro apresentado quando o PIX não pode ser confirmado.
  class Erro < StandardError; end

  # Inicia a confirmação do PIX.
  # Recebe: a recarga que será confirmada.
  # Retorna: a recarga. Lança Erro se a confirmação não for permitida.
  # No banco: pode confirmar ou cancelar a recarga e atualizar o saldo.
  def self.executar(recarga:)
    new(recarga: recarga).executar
  end

  # Guarda a recarga e seu usuário para usar na confirmação.
  # Recebe: a recarga.
  # O objeto criado será usado por .executar.
  # Consulta o usuário associado, sem alterar o banco.
  def initialize(recarga:)
    @recarga = recarga
    @usuario = recarga.user
  end

  # Executa a confirmação com o usuário bloqueado.
  # Não recebe argumentos.
  # Retorna: a recarga ou lança Erro.
  # No banco: faz as alterações na mesma transação.
  # O erro de vencimento é lançado depois de salvar o cancelamento.
  def executar
    validar_ambiente!

    resultado = @usuario.with_lock do
      processar_recarga
    end

    if resultado == :cancelada
      raise Erro, "Recarga PIX cancelada: prazo de dez minutos encerrado."
    end

    @recarga
  end

  private

  # Permite a confirmação fictícia apenas em desenvolvimento e teste.
  # Não recebe argumentos.
  # Retorna nil quando permitido ou lança Erro.
  # Não altera o banco.
  def validar_ambiente!
    return if Rails.env.development? || Rails.env.test?

    raise Erro, "A confirmação de demonstração não está disponível neste ambiente."
  end

  # Decide se deve confirmar, cancelar ou manter uma confirmação anterior.
  # Não recebe argumentos.
  # Retorna: :ja_confirmada, :cancelada ou :confirmada.
  # Recarrega os dados do banco e pode alterar recarga e saldo.
  # É chamado dentro do bloqueio do usuário.
  def processar_recarga
    @recarga.reload
    validar_pix!

    return :ja_confirmada if @recarga.confirmada?
    return cancelar_recarga! if cancelada_ou_expirada?

    validar_usuario!
    validar_limite!
    confirmar_recarga!
  end

  # Confere se a recarga é por PIX.
  # Não recebe argumentos.
  # Retorna nil quando é PIX ou lança Erro.
  # Não altera o banco.
  def validar_pix!
    return if @recarga.pix?

    raise Erro, "Esta recarga não é PIX."
  end

  # Confere se houve cancelamento ou se o prazo acabou.
  # Não recebe argumentos.
  # Retorna: true ou false.
  # Não altera o banco.
  def cancelada_ou_expirada?
    @recarga.situacao == "cancelada" || @recarga.expirada?
  end

  # Salva o cancelamento sem lançar erro dentro da transação.
  # Não recebe argumentos.
  # Retorna: :cancelada.
  # No banco: muda a situação da recarga para cancelada.
  def cancelar_recarga!
    @recarga.update!(situacao: "cancelada")
    :cancelada
  end

  # Confere se o usuário ainda é estudante não isento.
  # Não recebe argumentos.
  # Retorna nil quando permitido ou lança Erro.
  # Não altera o banco.
  def validar_usuario!
    return if @usuario.estudante? && !@usuario.isento?

    raise Erro, "Este usuário não pode receber recargas."
  end

  # Confere se o saldo ficará dentro do limite de R$500.
  # Não recebe argumentos.
  # Retorna nil quando permitido ou lança Erro.
  # Não altera o banco.
  def validar_limite!
    return if @usuario.saldo + @recarga.valor <= 500

    raise Erro, "O valor final do seu saldo não pode exceder R$500,00"
  end

  # Adiciona os créditos e marca o PIX como confirmado.
  # Não recebe argumentos.
  # Retorna: :confirmada.
  # No banco: atualiza saldo e recarga dentro da mesma transação.
  def confirmar_recarga!
    @usuario.update!(
      saldo: @usuario.saldo + @recarga.valor
    )

    @recarga.update!(
      situacao: "confirmada",
      confirmada_em: Time.current
    )

    :confirmada
  end
end
