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
	validates :idfa, presence: true, uniqueness: true
	validates :ban_status, presence: true

	enum :ban_status, {
		not_banned: "not_banned",
		banned: "banned"
	}, prefix: true
end
