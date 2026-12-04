# Adaptadores do provedor de pagamento da recarga (#2). Não há gateway de verdade: desenvolvimento
# e teste usam o Simulado, e produção usa o Indisponivel, que nunca aprova. O real entra por
# <tt>Rails.configuration.x.provedor_pagamento</tt>.
module Pagamentos
  # Demonstração local, sem dados bancários: aprova toda cobrança. Nunca aprova créditos em produção.
  class Simulado
    # Cobra a recarga.
    #
    # Argumentos:: +chave+, a da recarga; +valor+; +metodo+ ("PIX" ou "Cartão").
    # Retorno:: +:aprovado+.
    # Efeitos colaterais:: nenhum.
    def cobrar(chave:, valor:, metodo:) = :aprovado
  end

  # Provedor de produção enquanto não houver um de verdade: a cobrança fica pendente.
  class Indisponivel
    # Deixa a cobrança pendente.
    #
    # Argumentos:: +chave+, +valor+ e +metodo+, como em Simulado#cobrar.
    # Retorno:: +:pendente+.
    # Efeitos colaterais:: nenhum.
    def cobrar(chave:, valor:, metodo:) = :pendente
  end

  # Provedor em uso: o configurado ou, sem configuração, o simulado em desenvolvimento e teste
  # e o indisponível em produção.
  #
  # Argumentos:: nenhum.
  # Retorno:: Simulado, Indisponivel ou o provedor configurado.
  # Efeitos colaterais:: nenhum.
  def self.provedor
    Rails.configuration.x.provedor_pagamento || (Rails.env.local? ? Simulado.new : Indisponivel.new)
  end
end
