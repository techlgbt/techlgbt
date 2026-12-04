# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Admin::SignUpAppHelper do
  describe '#sign_up_app_age' do
    let(:app) { instance_double(Doorkeeper::Application, created_at: 1.hour.ago) }

    it 'returns nil without a user' do
      expect(helper.sign_up_app_age(nil)).to be_nil
    end

    it 'returns nil for a web sign-up' do
      user = instance_double(User, created_by_application: nil, created_at: Time.now.utc)

      expect(helper.sign_up_app_age(user)).to be_nil
    end

    it 'returns the seconds between app registration and sign-up' do
      user = instance_double(User, created_by_application: app, created_at: app.created_at + 12.seconds)

      expect(helper.sign_up_app_age(user)).to be_within(0.001).of(12)
    end

    it 'returns nil when the app is 30 days or older' do
      user = instance_double(User, created_by_application: app, created_at: app.created_at + 30.days)

      expect(helper.sign_up_app_age(user)).to be_nil
    end

    it 'never returns a negative age' do
      user = instance_double(User, created_by_application: app, created_at: app.created_at - 5.seconds)

      expect(helper.sign_up_app_age(user)).to eq 0
    end
  end

  describe '#sign_up_app_age_short' do
    it 'uses the largest whole unit' do
      expect(helper.sign_up_app_age_short(12)).to eq '12s'
      expect(helper.sign_up_app_age_short(4.minutes + 59)).to eq '4m'
      expect(helper.sign_up_app_age_short(3.hours)).to eq '3h'
      expect(helper.sign_up_app_age_short(9.days + 1.hour)).to eq '9d'
    end
  end

  describe '#sign_up_app_fresh?' do
    it 'flags apps registered less than thirty seconds before the sign-up' do
      expect(helper.sign_up_app_fresh?(29)).to be true
      expect(helper.sign_up_app_fresh?(30)).to be false
      expect(helper.sign_up_app_fresh?(87)).to be false
    end
  end
end
