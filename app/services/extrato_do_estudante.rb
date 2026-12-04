# Consulta as recargas confirmadas e as refeições de um estudante.
# Os mesmos dados são usados na página do extrato e no PDF.
class ExtratoDoEstudante
  # Estudante consultado e listas de registros encontrados.
  attr_reader :estudante, :recargas, :consumos

  # Carrega os registros do estudante, dos mais recentes aos mais antigos.
  # Recebe: o usuário estudante.
  # O objeto criado permite acessar estudante, recargas e consumos.
  # Consulta o banco e guarda as listas em memória, sem alterar registros.
  def initialize(estudante)
    @estudante = estudante

    @recargas = estudante.recargas
      .where(situacao: "confirmada")
      .order(confirmada_em: :desc, id: :desc)
      .to_a

    @consumos = estudante.consumos
      .mais_recentes
      .to_a
  end

  # Confere se não há recargas confirmadas nem refeições.
  # Não recebe argumentos.
  # Retorna: true quando as duas listas estão vazias; caso contrário, false.
  # Não altera o objeto nem o banco.
  def vazio?
    recargas.empty? && consumos.empty?
  end
end
