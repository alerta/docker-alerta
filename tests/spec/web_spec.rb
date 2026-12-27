require 'nokogiri'

describe "web" do
  WEB_BASE_URL = "http://sut:8080"
  context "/alerts" do
    context "get" do
      result = Client.get "#{WEB_BASE_URL}/alerts"
      it "return 200" do
        expect(result.code).to eq(200)
      end
      it "return HTML" do
        expect(Nokogiri::HTML.parse(result.body).title).to eq("Alerta")
      end
      it "forbids framing" do
        expect(result.headers[:x_frame_options]).to eq("DENY")
      end
      it "forbids MIME sniffing" do
        expect(result.headers[:x_content_type_options]).to eq("nosniff")
      end
      it "sets a referrer policy" do
        expect(result.headers[:referrer_policy]).to eq("strict-origin-when-cross-origin")
      end
    end
  end
end
