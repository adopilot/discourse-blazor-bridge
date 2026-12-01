# frozen_string_literal: true

# name: discourse-blazor-bridge
# about: Blazor aplikacija (blazor.robot.ba) može otvoriti temu u VEĆ OTVORENOM tabu foruma bez ponovnog učitavanja foruma (MessageBus + Presence)
# version: 0.1.0
# authors: adopilot
# url: https://github.com/adopilot/discourse-blazor-bridge

enabled_site_setting :blazor_bridge_enabled

module ::BlazorBridge
  PLUGIN_NAME = "discourse-blazor-bridge"
  CHANNEL_OPEN = "/blazor-bridge/open"

  # Samo relativne putanje foruma: /t/.., /p/.., /c/.., /u/.., /tag/..
  PATH_REGEX = %r{\A/(?:t|p|c|u|tag)/[A-Za-z0-9\-_.%/]{1,200}(?:\?[A-Za-z0-9=&\-_.%]{0,100})?\z}

  def self.valid_path?(path)
    path.is_a?(String) && path.match?(PATH_REGEX) && !path.include?("//") && !path.include?("..")
  end

  def self.presence_channel(user_id)
    "/blazor-bridge/user/#{user_id}"
  end
end

after_initialize do
  require_relative "lib/blazor_bridge/bridge_controller"

  # Svaki korisnik ima svoj presence kanal koji samo on može vidjeti i u koji samo on može ući.
  register_presence_channel_prefix("blazor-bridge") do |channel_name|
    user_id = channel_name[%r{\A/blazor-bridge/user/(\d+)\z}, 1]
    next if user_id.blank?
    PresenceChannel::Config.new.tap { |config| config.allowed_user_ids = [user_id.to_i] }
  end

  # Scoped API ključ: smije samo POST /blazor-bridge/open
  add_api_key_scope(:blazor_bridge, { open: { actions: %w[blazor_bridge/bridge#open] } })

  Discourse::Application.routes.append do
    post "/blazor-bridge/open" => "blazor_bridge/bridge#open"
  end
end
