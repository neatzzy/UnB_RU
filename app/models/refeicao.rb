# Armazena o cardápio de cada refeição e dia, com seus horários e opções.
class Refeicao < ApplicationRecord
  self.table_name = "refeicoes"
  validates :data, :tipo, :inicio, :fim, :opcao_padrao,
            :opcao_ovolactovegetariana, :opcao_vegetariana_estrita, presence: true
  validates :tipo, uniqueness: { scope: :data }
  validate :fim_depois_do_inicio

  scope :na_data, ->(data) { where(data: data) }

  # Procura a refeição cujo horário inclui o instante informado.
  # Argumento: +agora+ é o instante consultado; o padrão é o horário corrente.
  # Retorno: refeição em andamento ou +nil+. Efeitos: consulta o banco.
  def self.atual(agora = Time.current)
    na_data(agora.to_date).find { |refeicao| refeicao.em_andamento?(agora) }
  end

  # Compara o horário consultado com início inclusivo e fim exclusivo.
  # Argumento: +agora+ é o instante consultado. Retorno: booleano.
  # Efeitos: nenhum; apenas lê os horários da refeição.
  def em_andamento?(agora)
    hora = agora.strftime("%H:%M:%S")
    hora >= inicio.strftime("%H:%M:%S") && hora < fim.strftime("%H:%M:%S")
  end

  private

  # Impede que o horário final seja anterior ou igual ao inicial.
  # Retorno: resultado da validação; adiciona erro se o intervalo for inválido.
  def fim_depois_do_inicio
    return if inicio.blank? || fim.blank?

    errors.add(:fim, "deve ser posterior ao início") if fim <= inicio
  end
end
