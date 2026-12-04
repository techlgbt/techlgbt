# frozen_string_literal: true

# techlgbt: how long an account's sign-up app existed before the account was
# created. Bots that sign up through the API register a fresh app seconds
# before each account, so a very young app is a useful tell in the admin UI.
module Admin::SignUpAppHelper
  SIGN_UP_APP_AGE_LIMIT = 30.days
  SIGN_UP_APP_FRESH = 10.minutes

  # Seconds between the app's registration and the user's sign-up, or nil when
  # the user didn't sign up through an app, or the app was 30 days or older.
  def sign_up_app_age(user)
    app = user&.created_by_application
    return if app.nil? || app.created_at.nil? || user.created_at.nil?

    age = [user.created_at - app.created_at, 0].max
    age if age < SIGN_UP_APP_AGE_LIMIT
  end

  # Compact form for the account list, e.g. "12s", "4m", "3h", "9d".
  def sign_up_app_age_short(seconds)
    if seconds < 1.minute
      t('admin.accounts.sign_up_app_age.seconds', count: seconds.to_i)
    elsif seconds < 1.hour
      t('admin.accounts.sign_up_app_age.minutes', count: (seconds / 1.minute).to_i)
    elsif seconds < 1.day
      t('admin.accounts.sign_up_app_age.hours', count: (seconds / 1.hour).to_i)
    else
      t('admin.accounts.sign_up_app_age.days', count: (seconds / 1.day).to_i)
    end
  end

  # Long form for tooltips and the account page, e.g. "less than 20 seconds".
  def sign_up_app_age_long(seconds)
    distance_of_time_in_words(seconds, 0, include_seconds: true)
  end

  def sign_up_app_fresh?(seconds)
    seconds < SIGN_UP_APP_FRESH
  end
end
