# Adaptadores da catraca física (#6). Não há catraca de verdade: desenvolvimento e teste usam a
# Simulada, e produção usa a Indisponivel, que nunca libera sozinha. A real entra por
# <tt>Rails.configuration.x.dispositivo_catraca</tt>.
module Catracas
  # Catraca de desenvolvimento e teste: aceita todo comando e só registra no log.
  class Simulada
    # Diz se a catraca responde.
    #
    # Argumentos:: nenhum.
    # Retorno:: +true+.
    # Efeitos colaterais:: nenhum.
    def disponivel? = true

    # Manda o comando à catraca.
    #
    # Argumentos:: +catraca+; +comando+ (+:liberar+ ou +:bloquear+); +evento_id+, a chave da leitura.
    # Retorno:: +true+, comando aceito.
    # Efeitos colaterais:: registra o comando no log.
    def enviar(catraca:, comando:, evento_id:)
      Rails.logger.info("Simulador de catraca #{catraca.id}: #{comando}, evento #{evento_id}")
      true
    end
  end

  # Catraca de produção enquanto não houver uma de verdade: nunca responde.
  class Indisponivel
    # Diz se a catraca responde.
    #
    # Argumentos:: nenhum.
    # Retorno:: +false+.
    # Efeitos colaterais:: nenhum.
    def disponivel? = false

    # Recusa o comando.
    #
    # Argumentos:: +catraca+, +comando+ e +evento_id+, como em Simulada#enviar.
    # Retorno:: +false+, comando não entregue.
    # Efeitos colaterais:: nenhum.
    def enviar(catraca:, comando:, evento_id:) = false
  end

  # Adaptador de catraca em uso: o configurado ou, sem configuração, o simulado em
  # desenvolvimento e teste e o indisponível em produção.
  #
  # Argumentos:: nenhum.
  # Retorno:: Simulada, Indisponivel ou o adaptador configurado.
  # Efeitos colaterais:: nenhum.
  def self.dispositivo
    Rails.configuration.x.dispositivo_catraca || (Rails.env.local? ? Simulada.new : Indisponivel.new)
  end
end
