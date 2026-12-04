# Compara o ABC anterior e atual sem modificar os arquivos da aplicação.
# Uso: bundle exec ruby script/comparar_abc_saldo.rb
require "rubocop"
require "json"

# Mede cada método presente no código recebido.
# Recebe: código Ruby e nome do arquivo.
# Retorna: lista com nome, linha e ABC dos métodos.
# Não altera arquivos nem o banco.
def medir_metodos(codigo, arquivo)
  fonte = RuboCop::ProcessedSource.new(codigo, 3.4, arquivo)
  abort "Erro de sintaxe ao analisar #{arquivo}" unless fonte.valid_syntax?
  return [] unless fonte.ast

  fonte.ast.each_node(:def, :defs).map do |metodo|
    abc = if metodo.body
      RuboCop::Cop::Metrics::Utils::AbcSizeCalculator
        .calculate(metodo.body).first
    else
      0.0
    end

    {
      metodo: metodo.method_name.to_s,
      linha: metodo.first_line,
      abc: abc
    }
  end
end

revisao = "a0e68fa"

# Usa os mesmos arquivos da medição que já fizemos.
arquivos = JSON.parse(File.read("tmp/abc-saldo.json"))
  .map { |item| item.fetch("arquivo") }
  .uniq

resultados = arquivos.map do |arquivo|
  codigo_anterior = IO.popen(
    [ "git", "show", "#{revisao}:#{arquivo}" ],
    &:read
  )

  abort "Não foi possível ler a versão anterior de #{arquivo}" unless $?.success?

  {
    arquivo: arquivo,
    antes: medir_metodos(codigo_anterior, arquivo),
    depois: medir_metodos(File.read(arquivo), arquivo)
  }
end

puts "| Arquivo | Maior ABC antes | Maior ABC depois |"
puts "|---|---:|---:|"

resultados.each do |item|
  antes = item[:antes].map { |metodo| metodo[:abc] }.max || 0.0
  depois = item[:depois].map { |metodo| metodo[:abc] }.max || 0.0

  puts format("| `%s` | %.2f | %.2f |", item[:arquivo], antes, depois)
end

File.write(
  "tmp/comparacao-abc-saldo.json",
  JSON.pretty_generate(
    revisao_anterior: revisao,
    arquivos: resultados
  )
)

puts "\nDetalhes salvos em tmp/comparacao-abc-saldo.json."
