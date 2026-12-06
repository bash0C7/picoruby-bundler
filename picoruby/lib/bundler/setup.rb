module Bundler
  def self.require(*groups)
    wanted = groups.empty? ? ["default"] : groups.map(&:to_s)
    PicorubyBundler::REQUIRES.each do |_name, entry_groups, file, retry_with_slash|
      next if (entry_groups & wanted).empty?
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
end
