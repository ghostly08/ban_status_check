# == Schema Information
#
# Table name: users
#
#  id         :bigint           not null, primary key
#  idfa       :uuid             not null
#  ban_status :string           default("not_banned")
#  created_at :datetime         not null
#  updated_at :datetime         not null
#
class User < ApplicationRecord
	has_many :integrity_logs

	validates :idfa, presence: true, uniqueness: true
	validates :ban_status, presence: true

	before_validation :validate_uuid_format
	before_save :ban_if_rooted_device!
	before_save :ban_if_tor_or_vpn!

	# after_create :create_integrity_log

	attr_accessor :rooted_device, :vpn_response

	enum :ban_status, {
		not_banned: "not_banned",
		banned: "banned"
	}, prefix: true

	def ban_if_country_not_whitelisted!(country_code)
		return if whithelisted_countries?(country_code) || ban_status_banned?
	
		update!(ban_status: 'banned')
		Rails.logger.info("User #{idfa} banned due to non-whitelisted country: #{country_code}")
	end

	private

	def whithelisted_countries?(country_code)
		$redis.sismember('whitelisted_countries', country_code)
	end

	def validate_uuid_format
		unless idfa =~ /\A[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}\z/i
			errors.add(:idfa, "is not a valid UUID format")
		end
	end

	def ban_if_rooted_device!
		return if ban_status_banned? || !rooted_device

		update!(ban_status: "banned")
		Rails.logger.info("User #{idfa} banned as rooted device user")
	end

	def ban_if_tor_or_vpn!
		return if ban_status_banned?

		is_tor_or_vpn = vpn_response

		if is_tor_or_vpn
      update!(ban_status: "banned")
      Rails.logger.info("User #{idfa} banned as Tor/VPN user")
    end
	end
end
