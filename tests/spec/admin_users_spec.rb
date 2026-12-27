require 'json'

describe "admin users without ADMIN_PASSWORD" do
  ADMIN_API_URL = "http://sut:8080/api"
  context "login as an admin with the former default password" do
    result = Client.post "#{ADMIN_API_URL}/auth/login",
      JSON.generate({username: 'admin@alerta.io', password: 'alerta'}),
      {content_type: :json}
    it "return 401" do
      expect(result.code).to eq(401)
    end
  end
  context "list users" do
    result = Client.get "#{ADMIN_API_URL}/users", {'x-api-key' => 'demo-key'}
    it "return 200" do
      expect(result.code).to eq(200)
    end
    it "no admin users were created" do
      expect(JSON.parse(result.body)['total']).to eq(0)
    end
  end
end
