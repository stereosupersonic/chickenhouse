require "rails_helper"
require "kamal"

RSpec.describe "config/deploy.yml" do
  let(:config) { Kamal::Configuration.create_from(config_file: Rails.root.join("config/deploy.yml")) }

  it "routes the domain with and without www" do
    expect(config.proxy.hosts).to contain_exactly("www.henaheisl.de", "henaheisl.de")
  end
end
