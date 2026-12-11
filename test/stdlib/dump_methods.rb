require "rbconfig"

dir = File.expand_path(ARGV[0] || __dir__)

def lines_for(mod, *bases)
  names = mod.instance_methods(false) + bases.flat_map { |base| base.instance_methods(false) }
  names.map { |n| "#{mod.name}##{n}" } + mod.singleton_methods(false).map { |n| "#{mod.name}.#{n}" }
end

specification = lines_for(Gem::Specification, Gem::BasicSpecification) + Gem::Specification.constants(false).map { |n| "Gem::Specification::#{n}" }

lists = {
  "rubygems" => lines_for(Gem) + ["Kernel#gem"],
  "specification" => specification,
  "rubygems_constants" => Gem.constants(false).map { |n| "Gem::#{n}" },
  "rbconfig" => lines_for(RbConfig)
}

lists.each do |name, lines|
  File.write(File.join(dir, "#{name}_methods.txt"), lines.uniq.sort.join("\n") + "\n")
  puts "#{name}: #{lines.uniq.size}"
end
