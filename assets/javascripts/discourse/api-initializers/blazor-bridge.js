import { apiInitializer } from "discourse/lib/api";
import DiscourseURL from "discourse/lib/url";

const PATH_RE = /^\/(?:t|p|c|u|tag)\/[A-Za-z0-9\-_.%/]{1,200}(?:\?[A-Za-z0-9=&\-_.%]{0,100})?$/;

export default apiInitializer("1.0", (api) => {
  const user = api.getCurrentUser();
  const siteSettings = api.container.lookup("service:site-settings");
  if (!user || !siteSettings.blazor_bridge_enabled) {
    return;
  }

  // Javimo serveru da korisnik ima otvoren forum tab (Presence), da Blazor zna da li ima kome slati.
  api.container
    .lookup("service:presence")
    .getChannel(`/blazor-bridge/user/${user.id}`)
    .enter();

  let blinkTimer = null;
  const originalTitle = document.title;

  function stopBlink() {
    if (blinkTimer) {
      clearInterval(blinkTimer);
      blinkTimer = null;
      document.title = originalTitle;
    }
  }

  function notifyHidden() {
    if (!document.hidden) {
      return;
    }
    let on = false;
    stopBlink();
    blinkTimer = setInterval(() => {
      on = !on;
      document.title = on ? "● Otvoreno iz Blazora" : originalTitle;
    }, 1000);
    document.addEventListener("visibilitychange", stopBlink, { once: true });

    if (window.Notification?.permission === "granted") {
      const n = new Notification("Blazor", { body: "Tema je otvorena na forumu." });
      n.onclick = () => {
        window.focus();
        n.close();
      };
    }
  }

  api.container
    .lookup("service:message-bus")
    .subscribe("/blazor-bridge/open", (data) => {
      if (!data?.path || !PATH_RE.test(data.path)) {
        return;
      }
      DiscourseURL.routeTo(data.path);
      notifyHidden();
    });
});
