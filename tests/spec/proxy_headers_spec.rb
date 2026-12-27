require 'json'

describe "proxy headers" do
  PROXY_API_URL = "http://sut:8080/api"
  context "alert sent with forged X-Forwarded-For and X-Forwarded-Proto" do
    alert = {resource: 'proxy-headers-spec', event: 'forged-headers', environment: 'Production', service: ['Docker']}
    result = Client.post "#{PROXY_API_URL}/alert", JSON.generate(alert),
      {content_type: :json, 'x-api-key' => 'demo-key', 'X-Forwarded-For' => '203.0.113.7', 'X-Forwarded-Proto' => 'https'}
    body = (JSON.parse(result.body) rescue {})
    Client.delete "#{PROXY_API_URL}/alert/#{body['id']}", {'x-api-key' => 'demo-key'} if body['id']
    it "return 201" do
      expect(result.code).to eq(201)
    end
    it "client IP is not taken from the request" do
      expect(body.dig('alert', 'attributes', 'ip')).not_to be_nil
      expect(body.dig('alert', 'attributes', 'ip')).not_to eq('203.0.113.7')
    end
    it "scheme is not taken from the request" do
      expect(body.dig('alert', 'href')).to start_with('http://')
    end
  end
end
