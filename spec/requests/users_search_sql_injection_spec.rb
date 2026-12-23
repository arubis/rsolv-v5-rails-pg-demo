require "rails_helper"

RSpec.describe "GET /users/search - SQL injection protection", type: :request do
  context "when an attacker submits a SQL injection payload as the name parameter" do
    it "does not return users whose name does not match the literal search term" do
      # Set up a victim user the attacker should NOT be able to retrieve
      victim = User.create!(name: "secret_user_#{SecureRandom.hex(4)}", email: "victim_#{SecureRandom.hex(4)}@example.com")
      # The attacker searches with a payload that expands to TRUE for all rows
      injection_payload = "' OR '1'='1"

      get "/users/search", params: { name: injection_payload }

      expect(response).to have_http_status(:ok)
      returned_ids = response.parsed_body.map { |u| u["id"] }

      # Secure behavior: only users whose name literally equals the payload should appear.
      # The victim's name does NOT equal the injection string, so it must NOT be returned.
      expect(returned_ids).not_to include(victim.id),
        "SQL injection allowed retrieval of a user (id=#{victim.id}) whose name did not match the search term"
    end

    it "does not allow OR-based injection to bypass name filtering and expose a targeted user" do
      # Create the victim user with a known id we can target
      victim = User.create!(name: "targeted_#{SecureRandom.hex(4)}", email: "target_#{SecureRandom.hex(4)}@example.com")
      # Craft injection that explicitly targets the victim by id — proves arbitrary data extraction
      injection_payload = "' OR id = #{victim.id} AND '1'='1"

      get "/users/search", params: { name: injection_payload }

      expect(response).to have_http_status(:ok)
      returned_ids = response.parsed_body.map { |u| u["id"] }

      # Secure behavior: a name search must never return a user based on their id.
      # The victim's name does not match the injection string literally, so they must NOT appear.
      expect(returned_ids).not_to include(victim.id),
        "SQL injection allowed targeted extraction of user id=#{victim.id} via name parameter"
    end
  end
end
