MRuby::Gem::Specification.new('picoruby-prism-native') do |spec|
  spec.license = 'MIT'
  spec.author  = 'bash0C7'
  spec.summary = 'PrismNative, the serialization functions of the Prism built into mruby-compiler'

  spec.add_dependency 'mruby-compiler'

  compiler = build.gems['mruby-compiler']
  cc.include_paths << "#{compiler.dir}/lib/prism/include"
  cc.include_paths << "#{build.build_root}/prism/include"
end
