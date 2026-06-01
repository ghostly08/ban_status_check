# frozen_string_literal: true

require 'rails_helper'

RSpec.describe VpnapiService::Client do
  describe '.call' do
    let(:ip_address) { '127.0.0.1' }
    let(:api_key) { 'test_api_key' }
    let(:url) { "https://vpnapi.io/api/#{ip_address}?key=#{api_key}" }

    before do
      stub_const(
        'VpnapiService::Client::VPNAPI_KEY',
        api_key
      )

      allow($redis).to receive(:get).and_return(nil)
      allow($redis).to receive(:setex)
    end

    context 'when VPN is detected' do
      let(:response_body) do
        {
          'security' => {
            'vpn' => true,
            'tor' => false
          }
        }
      end

      before do
        stub_request(:get, url)
          .to_return(
            status: 200,
            body: response_body.to_json,
            headers: { 'Content-Type' => 'application/json' }
          )
      end

      it 'returns true' do
        expect(described_class.call(ip_address)).to be(true)
      end

      it 'calls the API' do
        described_class.call(ip_address)

        expect(a_request(:get, url)).to have_been_made.once
      end

      it 'caches the result' do
        described_class.call(ip_address)

        expect($redis).to have_received(:setex)
          .with("vpnapi:#{ip_address}", 86_400, 'true')
      end
    end

    context 'when TOR is detected' do
      let(:response_body) do
        {
          'security' => {
            'vpn' => false,
            'tor' => true
          }
        }
      end

      before do
        stub_request(:get, url)
          .to_return(
            status: 200,
            body: response_body.to_json,
            headers: { 'Content-Type' => 'application/json' }
          )
      end

      it 'returns true' do
        expect(described_class.call(ip_address)).to be(true)
      end
    end

    context 'when neither VPN nor TOR is detected' do
      let(:response_body) do
        {
          'security' => {
            'vpn' => false,
            'tor' => false
          }
        }
      end

      before do
        stub_request(:get, url)
          .to_return(
            status: 200,
            body: response_body.to_json,
            headers: { 'Content-Type' => 'application/json' }
          )
      end

      it 'returns false' do
        expect(described_class.call(ip_address)).to be(false)
      end

      it 'caches false' do
        described_class.call(ip_address)

        expect($redis).to have_received(:setex)
          .with("vpnapi:#{ip_address}", 86_400, 'false')
      end
    end

    context 'when result exists in cache' do
      before do
        allow($redis).to receive(:get).and_return('true')
      end

      it 'returns cached value' do
        expect(described_class.call(ip_address)).to be(true)
      end

      it 'does not call the API' do
        described_class.call(ip_address)

        expect(a_request(:get, url)).not_to have_been_made
      end
    end

    context 'when ip address is blank' do
      it 'returns false' do
        expect(described_class.call(nil)).to be(false)
      end
    end

    context 'when the API request fails' do
      before do
        stub_request(:get, url).to_raise(Faraday::ConnectionFailed.new('connection error'))
      end

      it 'returns false' do
        expect(described_class.call(ip_address)).to be(false)
      end
    end
  end
end
