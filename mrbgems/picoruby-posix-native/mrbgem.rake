MRuby::Gem::Specification.new('picoruby-posix-native') do |spec|
  spec.license = 'MIT'
  spec.author  = 'bash0C7'
  spec.summary = 'PosixNative, the POSIX functions that the built-in gems do not give to Ruby'

  spec.add_dependency 'mruby-io'
end
