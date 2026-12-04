# Restaurante Universitário cadastrado pela administração.
#
# Cada restaurante pertence a um campus da UnB e tem catracas (+PontoAcesso+).
# O nome é único dentro do campus. Um restaurante com catracas não pode ser
# apagado.
class Restaurante < ApplicationRecord
  # Campi aceitos no cadastro de restaurantes e pontos de acesso.
  CAMPI = [ "UnB Darcy Ribeiro", "Campus Darcy Ribeiro", "Planaltina", "Gama", "Ceilândia" ].freeze

  has_many :pontos_acesso,
    class_name: "PontoAcesso",
    dependent: :restrict_with_exception

  validates :nome, :campus, presence: true
  validates :nome, uniqueness: { scope: :campus }
  validates :campus, inclusion: { in: CAMPI }
end
