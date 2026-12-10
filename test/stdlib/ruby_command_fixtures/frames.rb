def depth
  raise "x"
rescue => e
  e.backtrace.size
end
print [caller(0).size, depth, $0, __FILE__].inspect
