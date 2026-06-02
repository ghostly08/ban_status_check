# frozen_string_literal: true

require 'rails_helper'

RSpec.describe IntegrityLogService do
  describe '.call' do
    subject(:call_service) do
      described_class.call(
        user,
        ip_address,
        country_code,
        vpn_response
      )
    end

    let(:user) do
      create(
        :user,
        idfa: '8264148c-be95-4b2b-b260-6ee98dd53bf6',
        ban_status: 'banned',
        rooted_device: true
      )
    end

    let(:ip_address) { '127.0.0.1' }
    let(:country_code) { 'US' }
    let(:vpn_response) { true }

    it 'creates an integrity log' do
      expect { call_service }
        .to change(IntegrityLog, :count)
        .by(1)
    end

    it 'persists the expected attributes' do
      call_service

      integrity_log = IntegrityLog.last

      expect(integrity_log.user_id).to eq(user.id)
      expect(integrity_log.idfa).to eq(user.idfa)
      expect(integrity_log.ban_status).to eq(user.ban_status)
      expect(integrity_log.ip).to eq(ip_address)
      expect(integrity_log.rooted_device).to eq(user.rooted_device)
      expect(integrity_log.country).to eq(country_code)
      expect(integrity_log.proxy).to eq(vpn_response)
      expect(integrity_log.vpn).to eq(vpn_response)
    end

    it 'returns the created integrity log' do
      result = call_service

      expect(result).to be_a(IntegrityLog)
      expect(result).to be_persisted
    end
  end

  describe '#perform' do
    subject(:perform) { service.perform }

    let(:user) do
      create(
        :user,
        idfa: '8264148c-be95-4b2b-b260-6ee98dd53bf6',
        ban_status: 'banned',
        rooted_device: false
      )
    end

    let(:ip_address) { '10.0.0.1' }
    let(:country_code) { 'US' }
    let(:vpn_response) { false }

    let(:service) do
      described_class.new(
        user,
        ip_address,
        country_code,
        vpn_response
      )
    end

    it 'creates an IntegrityLog record' do
      expect { perform }
        .to change(IntegrityLog, :count)
        .by(1)
    end

    it 'passes the correct attributes to IntegrityLog.create!' do
      expect(IntegrityLog)
        .to receive(:create!)
        .with(
          user_id: user.id,
          idfa: user.idfa,
          ban_status: user.ban_status,
          ip: ip_address,
          rooted_device: user.rooted_device,
          country: country_code,
          proxy: vpn_response,
          vpn: vpn_response
        )

      perform
    end
  end
end
