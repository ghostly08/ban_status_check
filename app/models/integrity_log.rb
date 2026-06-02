# == Schema Information
#
# Table name: integrity_logs
#
#  id            :bigint           not null, primary key
#  user_id       :integer          not null
#  idfa          :uuid
#  ban_status    :string
#  ip            :string
#  rooted_device :boolean
#  country       :string
#  proxy         :boolean
#  vpn           :boolean
#  created_at    :datetime         not null
#  updated_at    :datetime         not null
#
class IntegrityLog < ApplicationRecord
	belongs_to :user

	validates :user_id, presence: true
	validates :idfa, presence: true
	validates :ban_status, presence: true

	before_save :set_idfa
	before_save :set_ban_status

	def set_idfa
		self.idfa = user.idfa
	end

	def set_ban_status
		self.ban_status = user.ban_status
	end
end
