require "rails_helper"

RSpec.describe "GET /users/search", type: :request do
  context "when a user with that name exists" do
    it "returns only that user" do
      alice = User.create!(name: "alice", email: "alice@example.com")
      User.create!(name: "bob", email: "bob@example.com")

      get "/users/search", params: { name: "alice" }

      expect(response).to have_http_status(:ok)
      expect(response.parsed_body).to eq([{ "id" => alice.id, "name" => "alice" }])
    end
  end

  context "when no user has that name" do
    it "returns an empty list" do
      User.create!(name: "bob", email: "bob@example.com")

      get "/users/search", params: { name: "carol" }

      expect(response.parsed_body).to eq([])
    end
  end
end
