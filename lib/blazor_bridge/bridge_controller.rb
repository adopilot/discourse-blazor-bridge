# frozen_string_literal: true

module ::BlazorBridge
  class BridgeController < ::ApplicationController
    requires_plugin PLUGIN_NAME

    skip_before_action :check_xhr, :preload_json, :redirect_to_login_if_required

    # POST /blazor-bridge/open  {external_id, path}
    # Samo API ključ (scope blazor_bridge:open). Odgovor je uvijek 200 JSON sa statusom:
    #   poslano | nije_otvoren | nepoznat_korisnik | nevazeca_putanja
    def open
      raise Discourse::InvalidAccess if !is_api?

      RateLimiter.new(nil, "blazor-bridge-open", 600, 1.minute).performed!

      path = params[:path].to_s
      return render_status("nevazeca_putanja") if !BlazorBridge.valid_path?(path)

      user = SingleSignOnRecord.find_by(external_id: params[:external_id].to_s)&.user
      return render_status("nepoznat_korisnik") if user.blank? || !user.active? || user.suspended?

      connections = PresenceChannel.new(BlazorBridge.presence_channel(user.id)).count
      return render_status("nije_otvoren") if connections <= 0

      MessageBus.publish(CHANNEL_OPEN, { path: path }, user_ids: [user.id])
      render_status("poslano", connections)
    end

    private

    def render_status(status, connections = 0)
      render json: { status: status, konekcija: connections }
    end
  end
end
