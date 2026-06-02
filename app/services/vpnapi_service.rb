# frozen_string_literal: true

class VpnapiService
  class Client
    VPNAPI_KEY = ENV['VPNAPI_KEY']
    VPNAPI_URL = 'https://vpnapi.io/api/'.freeze

    def self.call(ip_address)
      new(ip_address).perform
    end

    def initialize(ip_address)
      @ip_address = ip_address
      @cache_key = "vpnapi:#{ip_address}"
    end

    def perform
      return false if @ip_address.blank?

      cached_result = check_cache
      return cached_result unless cached_result.nil?

      response = call_vpnapi
      return false if response.nil?

      cache_response(response)
			response["security"]["vpn"] || response["security"]["tor"] || false
    end

    private

    def check_cache
      cached_result = $redis.get(@cache_key)
      return cached_result == "true" if cached_result.present?
      nil
    end

    def cache_response(response)
      is_tor_or_vpn = response["security"]["vpn"] || response["security"]["tor"] || false
      $redis.setex(@cache_key, 86_400, is_tor_or_vpn.to_s)
    end

    def call_vpnapi
			response = connector.get("#{@ip_address}?key=#{VPNAPI_KEY}")
			@response = response.body
    rescue Faraday::Error => e
      Rails.logger.error "VPNAPI Error: #{e.message}"
      nil
    end

    def connector
      Faraday.new(url: VPNAPI_URL) do |f|
        f.request :url_encoded
        f.response :json
        f.adapter Faraday.default_adapter
      end
    end
  end
end
