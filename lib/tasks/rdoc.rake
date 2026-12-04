require "rdoc/task"

# --all inclui os métodos privados, que a Sprint 3 também pede documentados.
RDoc::Task.new(:rdoc) do |rdoc|
  rdoc.rdoc_dir = "doc/app"
  rdoc.title = "UnB RU"
  rdoc.main = "README.md"
  rdoc.rdoc_files.include("README.md", "app/**/*.rb")
  rdoc.options << "--all"
end
