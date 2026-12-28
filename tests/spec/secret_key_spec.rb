require 'base64'
require 'json'
require 'openssl'
require 'securerandom'

def hs256_token(key, sub)
  b64 = ->(s) { Base64.urlsafe_encode64(s, padding: false) }
  header = b64.(JSON.generate({alg: 'HS256', typ: 'JWT'}))
  payload = b64.(JSON.generate({
    sub: sub,
    scope: 'admin read write',
    aud: 'http://sut:8080/api/',
    exp: Time.now.to_i + 600
  }))
  signature = b64.(OpenSSL::HMAC.digest('SHA256', key, "#{header}.#{payload}"))
  "#{header}.#{payload}.#{signature}"
end

describe "secret key" do
  USERS_URL = "http://sut:8080/api/users"
  user = {name: 'Secret Key Spec', email: 'secret-key-spec@alerta.io', password: SecureRandom.hex(16), roles: ['admin'], text: ''}
  created = Client.post "http://sut:8080/api/user", JSON.generate(user), {content_type: :json, 'x-api-key' => 'demo-key'}
  user_id = (JSON.parse(created.body)['id'] rescue nil)
  it "creates the token's user" do
    expect(created.code).to eq(201)
  end
  context "token signed with SECRET_KEY" do
    result = Client.get USERS_URL, {'Authorization' => "Bearer #{hs256_token('super-secret', user_id)}"}
    it "return 200" do
      expect(result.code).to eq(200)
    end
  end
  context "token signed with the built-in default key" do
    result = Client.get USERS_URL, {'Authorization' => "Bearer #{hs256_token('changeme', user_id)}"}
    it "return 401" do
      expect(result.code).to eq(401)
    end
  end
end
