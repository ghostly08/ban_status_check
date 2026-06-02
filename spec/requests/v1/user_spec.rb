# frozen_string_literal: true

require 'rails_helper'

RSpec.describe "V1::UserController", type: :request do
  describe "POST /v1/user/check_status" do
    let(:valid_idfa) { SecureRandom.uuid }
    let(:headers) { { "CONTENT_TYPE" => "application/json", "CF-IPCountry" => "US" } }

    subject(:check_status) { post "/v1/user/check_status", params: params, headers: headers }

    before do
      allow(VpnapiService::Client).to receive(:call).and_return(false)
    end  

    context "with valid params" do
      let(:params) do
        {
          idfa: valid_idfa,
          rooted_device: false
        }.to_json
      end

      it "returns the user's ban_status" do
        check_status

        expect(response).to have_http_status(:ok)
        expect(json_response["ban_status"]).to eq("not_banned")
      end

      it "creates a new user if it doesn't exist" do
        expect { check_status }.to change { User.count }.by(1)
        expect(response).to have_http_status(:ok)
      end
    end

    context "with missing idfa" do
      let(:params) do
        {
          rooted_device: false
        }.to_json
      end

      it "returns a 400 Bad Request" do
        check_status

        expect(response).to have_http_status(:bad_request)
        expect(json_response["error"]).to eq("idfa is required")
      end
    end

    context "with invalid uuid format" do
      let(:params) do
        {
          idfa: "1234",
          rooted_device: false
        }.to_json
      end

      it "returns a 422 Unprocessable Entity" do
        check_status

        expect(response).to have_http_status(:unprocessable_entity)
        expect(json_response["error"]).to include("is not a valid UUID format")
      end
    end

    context "when the user has a rooted device" do
      let(:params) do
        {
          idfa: valid_idfa,
          rooted_device: true
        }.to_json
      end

      it "returns the user with ban_status banned" do
        check_status

        expect(response).to have_http_status(:ok)
        expect(json_response["ban_status"]).to eq("banned")
      end
    end

    describe "whitelisted countries" do
      let(:params) { { idfa: valid_idfa, rooted_device: false }.to_json }

      context "with a whitelisted country" do
        let(:headers) { { "CONTENT_TYPE" => "application/json", "CF-IPCountry" => "US" } }
  
        it "does not ban the user" do
          check_status
  
          expect(response).to have_http_status(:ok)
          expect(json_response["ban_status"]).to eq("not_banned")
        end
      end
  
      context "with a non-whitelisted country" do
        let(:headers) { { "CONTENT_TYPE" => "application/json", "CF-IPCountry" => "CN" } }

        it "bans the user" do
          check_status
  
          expect(response).to have_http_status(:ok)
          expect(json_response["ban_status"]).to eq("banned")
        end
      end

      context "when a empty whitelisted country" do
        let(:headers) { { "CONTENT_TYPE" => "application/json", "CF-IPCountry" => "" } }

        it "raise an error" do
          check_status
  
          expect(response).to have_http_status(:bad_request)
          expect(json_response["error"]).to eq("CF-IPCountry header is required")
        end
      end
    end
  end

  def json_response
    JSON.parse(response.body)
  end
end
