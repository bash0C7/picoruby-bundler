require "net/http"

port = Integer(ARGV.fetch(0))
http = Net::HTTP.new("127.0.0.1", port)
cookie = nil

requests = [
  [:get, "/"],
  [:get, "/hello/picoruby"],
  [:post, "/echo", "message=posted"],
  [:get, "/redirect"],
  [:get, "/halt"],
  [:get, "/erb/world"],
  [:get, "/json"],
  [:get, "/count"],
  [:get, "/count"],
  [:get, "/count"],
  [:get, "/static.txt"],
  [:get, "/nosuch"]
]

requests.each do |method, path, body|
  request = method == :post ? Net::HTTP::Post.new(path) : Net::HTTP::Get.new(path)
  if body
    request.body = body
    request.content_type = "application/x-www-form-urlencoded"
  end
  request["Cookie"] = cookie if cookie
  response = http.request(request)
  set_cookie = response["Set-Cookie"]
  cookie = set_cookie.split(";").first if set_cookie
  puts "#{method.upcase} #{path} -> #{response.code} type=#{response["Content-Type"].inspect} location=#{response["Location"].inspect} set-cookie=#{!set_cookie.nil?}"
  puts "  #{response.body.to_s[0, 300].inspect}"
end
