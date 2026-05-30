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
	before_validation :validate_uuid_format

	validates :idfa, presence: true, uniqueness: true
	validates :ban_status, presence: true

	enum :ban_status, {
		not_banned: "not_banned",
		banned: "banned"
	}, prefix: true

	def validate_uuid_format
		unless idfa =~ /\A[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}\z/i
			errors.add(:idfa, "is not a valid UUID format")
		end
	end
end
