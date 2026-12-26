require "rails_helper"

RSpec.describe "SQL injection protection on GET /users/search", type: :request do
  context "when an attacker submits a SQL injection payload as the name parameter" do
    it "does not return data belonging to other users (attacker cannot exfiltrate records via OR injection)" do
      # Victim user the attacker should NOT be able to retrieve
      victim = User.create!(name: "victim_#{SecureRandom.hex(4)}", email: "victim_#{SecureRandom.hex(4)}@example.com")

      # Craft a SQL injection payload designed to return ALL rows, including the victim.
      # A safe parameterised query would treat the entire string as a literal name and
      # return nothing (no user has that exact name).  The injected query becomes:
      #   WHERE (name = '' OR '1'='1')
      # which returns every row in the table.
      injection_payload = "' OR '1'='1"

      get "/users/search", params: { name: injection_payload }

      expect(response).to have_http_status(:ok)

      returned_ids = response.parsed_body.map { |u| u["id"] }

      # The secure behaviour: the payload is treated as a literal name and no user
      # named that string exists, so the victim's record must NOT be returned.
      expect(returned_ids).not_to include(victim.id),
        "SQL injection allowed the attacker to retrieve the victim's record " \
        "(id=#{victim.id}) by injecting '#{injection_payload}' into the name parameter"
    end

    it "does not allow targeted injection to retrieve a specific victim by id" do
      victim = User.create!(name: "targeted_victim_#{SecureRandom.hex(4)}", email: "tv_#{SecureRandom.hex(4)}@example.com")

      # Payload crafted to return exactly the victim row:
      #   WHERE (name = '' OR id = <victim_id> AND '1'='1')
      injection_payload = "' OR id = #{victim.id} AND '1'='1"

      get "/users/search", params: { name: injection_payload }

      expect(response).to have_http_status(:ok)

      returned_ids = response.parsed_body.map { |u| u["id"] }

      expect(returned_ids).not_to include(victim.id),
        "SQL injection allowed the attacker to retrieve the victim's record " \
        "(id=#{victim.id}) by injecting a targeted payload into the name parameter"
    end
  end
end
