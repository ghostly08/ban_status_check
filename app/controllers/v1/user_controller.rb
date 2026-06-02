class V1::UserController < ApplicationController
  before_action :set_user, :fetch_country_code_from_headers, :get_vpn_api_response

  rescue_from ArgumentError, with: :handle_bad_request

  attr_reader :user, :country_code, :ip_address, :vpn_response

  def check_status
    Rails.logger.info("Checking status for user #{user.idfa}")

    user.ban_if_country_not_whitelisted!(country_code)

    user.rooted_device = params[:rooted_device]
    user.update!(user_params)

    create_integrity_log
    
    render json: { ban_status: user.ban_status }
  rescue ActiveRecord::RecordInvalid => e
    render json: { error: e.message }, status: :unprocessable_entity
  end
  
  private
  
  def set_user
    raise ArgumentError, "idfa is required" if params[:idfa].blank?
    @user = User.find_or_create_by(idfa: params[:idfa])
  end

  def fetch_country_code_from_headers
    @country_code = request.headers['CF-IPCountry']
    raise ArgumentError, "CF-IPCountry header is required" if country_code.blank?
  end

  def get_vpn_api_response
    @ip_address = request.remote_ip

    user.vpn_response = VpnapiService::Client.call(ip_address)
    @vpn_response = user.vpn_response
  end
  
  def create_integrity_log
		IntegrityLogService.call(user, ip_address, country_code, vpn_response)
	end

  def handle_bad_request(exception)
    render json: { error: exception.message }, status: :bad_request
  end

  def user_params
    params.permit(:idfa)
  end
end
