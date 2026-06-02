# frozen_string_literal: true

require 'rails_helper'

RSpec.describe User, type: :model do
  describe 'validations' do
    it { should validate_presence_of(:idfa) }
    it { should validate_presence_of(:ban_status) }

    describe 'idfa number validations' do
			it 'fails when idfa is not unique' do
				existing_user = create(:user)
				new_user = build(:user, idfa: existing_user.idfa)

				expect(new_user).not_to be_valid
				expect(new_user.errors[:idfa]).to include('has already been taken')
			end
			
			it 'fails with wrong idfa format' do
				new_user = build(:user, idfa: "1234")
	
				expect(new_user).not_to be_valid
				expect(new_user.errors[:idfa]).to include('is not a valid UUID format')
			end
		end
  end

	describe 'associations' do
		it { should have_many(:integrity_logs) }
	end

  describe 'enum ban_status' do
		let(:user) { build(:user) }

		it do
			should define_enum_for(:ban_status)
				.backed_by_column_of_type(:string)
				.with_values(not_banned: "not_banned", banned: "banned")
				.with_prefix(true)
		end

    it 'defaults to not_banned' do
      expect(user.ban_status).to eq("not_banned")
    end

    it 'allows setting banned status' do
      user = build(:user, ban_status: "banned")

      expect(user.ban_status).to eq("banned")
    end

		it 'can update ban_status' do
			user.ban_status = "banned"

			expect(user.ban_status).to eq("banned")
		end

		it 'fails with nil ban_status' do
			user = build(:user, ban_status: nil)

			expect(user).not_to be_valid
			expect(user.errors[:ban_status]).to include("can't be blank")
		end
  end

	describe 'ban_if_country_not_whitelisted!' do
		let(:user) { create(:user) }
		let(:country_code) { 'US' }

		it 'does not ban the user if the country is whitelisted' do
			user.ban_if_country_not_whitelisted!(country_code)

			expect(user.ban_status).to eq('not_banned')
		end

		it 'bans the user if the country is not whitelisted' do
			user.ban_if_country_not_whitelisted!('CN')

			expect(user.ban_status).to eq('banned')
		end
	end

	describe 'tor or vpn' do
		let(:user) { create(:user) }

		before do
			allow(user).to receive(:vpn_response).and_return(vpn_response)
		end
		
		context 'when vpn_response is true' do
			let(:vpn_response) { true }

			it 'bans the user when is tor or vpn' do
				user.send(:ban_if_tor_or_vpn!)
	
				expect(user.reload.ban_status).to eq('banned')
			end
		end

		context 'when vpn_response is false' do
			let(:vpn_response) { false }

			it 'does not ban the user' do
				user.send(:ban_if_tor_or_vpn!)

				expect(user.reload.ban_status).to eq('not_banned')
			end
		end

		context 'when the user is already banned' do
			let(:user) { create(:user, :banned) }
			let(:vpn_response) { false }

			it 'does not ban the user' do
				user.send(:ban_if_tor_or_vpn!)

				expect(user.reload.ban_status).to eq('banned')
			end
		end
	end
end
