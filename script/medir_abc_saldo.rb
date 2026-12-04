# Mede o ABC dos métodos da parte de saldo do estudante.
# Uso: bundle exec ruby script/medir_abc_saldo.rb
require "rubocop"
require "json"
require "fileutils"

arquivos = %w[
  app/controllers/area_estudante_controller.rb
  app/controllers/recargas_controller.rb
  app/controllers/extratos_controller.rb
  app/models/dados_do_cartao.rb
  app/models/recarga.rb
  app/models/consumo.rb
  app/services/solicitar_recarga.rb
  app/services/confirmar_recarga_pix.rb
  app/services/registrar_consumo.rb
  app/services/cancelar_pix_expirados.rb
  app/services/valor_da_recarga.rb
  app/services/extrato_do_estudante.rb
  app/services/gerar_pdf_do_extrato.rb
  app/jobs/cancelar_pix_expirados_job.rb
]

resultados = []

arquivos.each do |arquivo|
  fonte = RuboCop::ProcessedSource.new(File.read(arquivo), 3.4, arquivo)

  unless fonte.valid_syntax?
    abort "Não foi possível analisar a sintaxe de #{arquivo}."
  end

  metodos = fonte.ast ? fonte.ast.each_node(:def, :defs).to_a : []

  metodos.each do |metodo|
    abc, vetor = if metodo.body
      RuboCop::Cop::Metrics::Utils::AbcSizeCalculator.calculate(metodo.body)
    else
      [ 0.0, "<0, 0, 0>" ]
    end

    resultados << {
      arquivo: arquivo,
      metodo: metodo.method_name.to_s,
      linha: metodo.first_line,
      abc: abc,
      vetor: vetor
    }
  end

  maior = resultados
    .select { |item| item[:arquivo] == arquivo }
    .map { |item| item[:abc] }
    .max || 0.0

  puts format("%6.2f  %s", maior, arquivo)
end

FileUtils.mkdir_p("tmp")
File.write("tmp/abc-saldo.json", JSON.pretty_generate(resultados))

reprovados = resultados.select { |item| item[:abc] >= 20 }

if reprovados.any?
  puts "\nMétodos que precisam de ajuste:"

  reprovados.each do |item|
    puts "#{item[:arquivo]}:#{item[:linha]} — #{item[:metodo]}: #{item[:abc]}"
  end

  exit 1
end

puts "\nTodos os métodos medidos têm ABC abaixo de 20."
puts "Detalhes salvos em tmp/abc-saldo.json."
