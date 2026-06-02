# frozen_string_literal: true

require 'rails_helper'

RSpec.describe IntegrityLog, type: :model do
  describe 'validations' do
    it { should validate_presence_of(:user_id) }
    it { should validate_presence_of(:idfa) }
    it { should validate_presence_of(:ban_status) }
  end

  describe 'associations' do
    it { should belong_to(:user) }
  end
end
