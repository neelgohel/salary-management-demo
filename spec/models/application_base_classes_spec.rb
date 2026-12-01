require "rails_helper"

RSpec.describe "Application base classes" do
  it "uses ActiveJob as the application job base" do
    expect(ApplicationJob).to be < ActiveJob::Base
  end

  it "configures the application mailer defaults" do
    expect(ApplicationMailer).to be < ActionMailer::Base
    expect(ApplicationMailer.default[:from]).to eq("from@example.com")
    expect(ApplicationMailer._layout).to eq("mailer")
  end
end
