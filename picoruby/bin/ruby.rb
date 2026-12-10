includes = []
features = []
codes = []
args = ARGV.dup
until args.empty?
  arg = args.first
  break unless arg.start_with?("-") && arg != "-"
  args.shift
  break if arg == "--"
  if arg == "-w" || arg == "-W" || arg == "-W2"
    $VERBOSE = true
  elsif arg == "-W1"
    $VERBOSE = false
  elsif arg == "-W0"
    $VERBOSE = nil
  elsif arg.start_with?("-I")
    includes.concat((arg.size > 2 ? arg[2..] : args.shift).split(":"))
  elsif arg.start_with?("-r")
    features << (arg.size > 2 ? arg[2..] : args.shift)
  elsif arg.start_with?("-e")
    codes << (arg.size > 2 ? arg[2..] : args.shift)
  else
    warn "ruby: invalid option #{arg}  (-h will show valid options) (RuntimeError)"
    exit 1
  end
end

$LOAD_PATH.unshift(*includes.map { |dir| File.expand_path(dir) })
features.each { |feature| require feature }

if codes.empty?
  script = args.shift
  if script.nil? || !File.file?(script)
    warn "ruby: No such file or directory -- #{script} (LoadError)"
    exit 1
  end
  $0 = File.expand_path(script)
  ARGV.replace(args)
  load $0
else
  $0 = "-e"
  ARGV.replace(args)
  eval(codes.join("\n"))
end
