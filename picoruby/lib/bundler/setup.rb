module Bundler
  def self.require(*groups)
    wanted = groups.empty? ? ["default"] : groups.map(&:to_s)
    PicorubyBundler::REQUIRES.each do |_name, entry_groups, file, retry_with_slash, native|
      next if (entry_groups & wanted).empty?
      next if native && !__picoruby_replaced?(file)
      required = file
      begin
        ::Kernel.require required
      rescue LoadError => e
        raise unless retry_with_slash && e.path == required && required.include?("-")
        required = required.tr("-", "/")
        retry
      end
    end
  end

  def self.__picoruby_replaced?(file)
    $LOADED_FEATURES.include?(file) || !extern(file).nil? || File.file?(File.join(PicorubyBundler::LIB, "#{file}.rb"))
  end
end
