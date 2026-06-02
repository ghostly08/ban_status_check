# frozen_string_literal: true

class IntegrityLogService
  attr_reader :user_id, :idfa, :ban_status, :ip, :rooted_device, :country, :proxy, :vpn

  def self.call(*args)
    new(*args).perform
  end
  
  def initialize(user, ip_address, country_code, vpn_response)
    @user_id = user.id
    @idfa = user.idfa
    @ban_status = user.ban_status
    @ip = ip_address
    @rooted_device = user.rooted_device
    @country = country_code
    @proxy = vpn_response
    @vpn = vpn_response
  end

  def perform
    IntegrityLog.create!(
      user_id: user_id,
      idfa: idfa,
      ban_status: ban_status,
      ip: ip,
      rooted_device: rooted_device,
      country: country,
      proxy: proxy,
      vpn: vpn
    )
  end
end
