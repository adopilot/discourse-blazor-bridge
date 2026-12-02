# discourse-blazor-bridge — namjera i memorija

**Namjera:** Blazor (blazor.robot.ba) → otvoren forum tab bez reloada. Forum je težak Ember SPA; novi tab za svaki link iz Blazora je skup.
Plugin je namjerno **poseban** (ne u `discourse-robot-mcp`, koji je samo za MCP alate IT tima). Vlasnik: Admir (adopilot).

**Pravila rada**
- Izmjene na živom forumu samo van radnog vremena, uz Admirov OK; rebuild = ~15 min prekida. Plugin je podrazumijevano isključen (`blazor_bridge_enabled`).
- Blazor kod je u privatnom repou `adopilot/blazor`; njegova Claude sesija: "Integracija Blazora sa forumom (linkovi naloga, SignalR)". Ugovor iz README-a se mijenja samo dogovorom s tom sesijom.
- Forum strana kontaktira sesiju preko `send_message`; ništa se ne deploya bez Admirovog OK-a.

**Odluke (2026-12-02)**
- Blazor server (ne browser) zove endpoint s scoped API ključem; `external_id` = DNN UserId iz JWT-a (isti kao SSO `external_id` na forumu). Bez CORS-a i cookieja.
- Presence kanal po korisniku (`allowed_user_ids = [id]`) da Blazor zna ima li forum tab; inače fallback na novi tab.
- Putanje: `/t /p /c /u /tag` (Blazor je tražio `/p/` za linkove na objave).
- Blazor predlaže konfiguraciju `Forum:MostPutanja`, `Forum:MostApiKey`, `Forum:MostTimeoutMs` (3000).

**Stanje (2026-12-02):** v0.1.0 ŽIV na forum.robot.ba, instaliran preko app.yml, `blazor_bridge_enabled` uključen. Testirano u pravom browseru: forum tab ode na temu bez reloada. Scoped API ključ (korisnik system, scope blazor_bridge:open) čuva se samo na forum serveru, ne u repou.
**Lekcija:** kontroler se mora učitati unutar `after_initialize` (ApplicationController ne postoji pri učitavanju plugin.rb), inače bootstrap pada u `db:migrate`. Scope API ključa se registruje tek dok je plugin uključen.
**Otvoreno:** Blazor strana (ForumLink komponenta, POST api/Forum/Otvori) još nije napravljena/deploy-ana; Blazor sesija treba ključ od Admira i formate grešaka (403/429/404 → fallback), vidi README.
