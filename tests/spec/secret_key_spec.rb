require 'base64'
require 'json'
require 'openssl'

def hs256_token(key)
  b64 = ->(s) { Base64.urlsafe_encode64(s, padding: false) }
  header = b64.(JSON.generate({alg: 'HS256', typ: 'JWT'}))
  payload = b64.(JSON.generate({
    sub: 'secret-key-spec',
    scope: 'admin read write',
    aud: 'http://sut:8080/api/',
    exp: Time.now.to_i + 600
  }))
  signature = b64.(OpenSSL::HMAC.digest('SHA256', key, "#{header}.#{payload}"))
  "#{header}.#{payload}.#{signature}"
end

describe "secret key" do
  USERS_URL = "http://sut:8080/api/users"
  context "token signed with SECRET_KEY" do
    result = Client.get USERS_URL, {'Authorization' => "Bearer #{hs256_token('super-secret')}"}
    it "return 200" do
      expect(result.code).to eq(200)
    end
  end
  context "token signed with the built-in default key" do
    result = Client.get USERS_URL, {'Authorization' => "Bearer #{hs256_token('changeme')}"}
    it "return 401" do
      expect(result.code).to eq(401)
    end
  end
end
