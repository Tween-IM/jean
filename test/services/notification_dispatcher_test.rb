require "test_helper"
require "minitest/mock"

class NotificationDispatcherTest < ActiveSupport::TestCase
  test "security is a supported notification type" do
    assert_includes Notification.notification_types.values, "security"
  end

  test "card OTP push carries metadata needed to reopen the code" do
    pushes = []

    NotificationPreference.stub(:enabled?, true) do
      Notification.stub(:create!, ->(*) { raise ActiveRecord::RecordInvalid.new(Notification.new) }) do
        PushNotificationService.stub(:send_push, ->(**kwargs) { pushes << kwargs; true }) do
          NotificationDispatcher.notify(
            user_id: "@mona:tween.im",
            source: :tweenpay,
            notification_type: "security",
            title: "Card verification code",
            body: "Your verification code is ready. Open Tween to see it.",
            metadata: { kind: "card_3ds_otp", card_id: 1, last_four: "1109" }
          )
        end
      end
    end

    data = pushes.fetch(0).fetch(:data)
    assert_equal "card_3ds_otp", data["kind"]
    assert_equal "1", data["card_id"]
    assert_equal "1109", data["last_four"]
    assert_equal "tweenpay", data["source"]
    assert_equal "security", data["notification_type"]
  end

  test "security notifications do not send email" do
    pushes = []
    email_attempts = 0

    NotificationPreference.stub(:enabled?, true) do
      Notification.stub(:create!, ->(*) { Notification.new }) do
        PushNotificationService.stub(:send_push, ->(**kwargs) { pushes << kwargs; true }) do
          UserMailer.stub(:notification, ->(*) { email_attempts += 1; raise "email must not be sent" }) do
            NotificationDispatcher.notify(
              user_id: "@mona:tween.im",
              source: :tweenpay,
              notification_type: "security",
              title: "Card verification code",
              body: "Open Tween to see it.",
              metadata: { kind: "card_3ds_otp", card_id: 1, last_four: "1109" }
            )
          end
        end
      end
    end

    assert_equal 0, email_attempts
    assert_equal 1, pushes.length
  end
end
