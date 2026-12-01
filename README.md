# discourse-blazor-bridge

Discourse plugin za forum.robot.ba. Blazor aplikacija (blazor.robot.ba) može otvoriti temu u **već otvorenom tabu foruma**
bez novog taba i bez ponovnog učitavanja teškog foruma (Ember `routeTo`). Ako korisnik nema otvoren forum, Blazor otvara link
u novom tabu kao ranije. Suprotan smjer (forum → Blazor) rješava theme komponenta
[discourse-theme-blazor-nalog-link](https://github.com/adopilot/discourse-theme-blazor-nalog-link).

## Tok
1. Forum tab (prijavljen korisnik) ulazi u Presence kanal `/blazor-bridge/user/<id>`; vidjeti ga i ući u njega može samo taj korisnik.
2. Blazor server zove `POST /blazor-bridge/open` s **scoped API ključem** (`blazor_bridge:open`), `Api-Key` i `Api-Username` u headerima.
   JSON tijelo: `{"external_id": "<DNN UserId>", "path": "/t/slug/123/4"}`. `external_id` se uzima iz JWT-a na Blazor serveru, nikad od klijenta.
3. Server nalazi korisnika preko `SingleSignOnRecord.external_id`, provjerava Presence, i preko MessageBusa šalje poruku samo njemu.
4. Forum tab radi `DiscourseURL.routeTo(path)`. Ako je tab u pozadini, naslov treperi i (ako je dozvoljeno) stiže desktop obavještenje.

## Ugovor
Odgovor je uvijek `200` JSON `{"status": ..., "konekcija": N}`; `status` je jedan od:

| status | značenje | Blazor radi |
|---|---|---|
| `poslano` | poruka poslana u `N` otvorenih tabova | toast "Poslano na forum" |
| `nije_otvoren` | korisnik nema otvoren forum | `window.open` u novom tabu |
| `nepoznat_korisnik` | `external_id` nema SSO zapis, ili je korisnik neaktivan/suspendiran | fallback |
| `nevazeca_putanja` | putanja nije dozvoljena | fallback |

Greške jezgre: `401/403` (nema ili je neispravan ključ, ili ključ nema scope), `429` (limit 600 zahtjeva u minuti), `404` (plugin isključen). Sve mapirati na fallback.

Dozvoljene putanje (relativne, bez hosta): `/t/…`, `/p/…`, `/c/…`, `/u/…`, `/tag/…`. Sve ostalo se odbija i na serveru i na klijentu.

## Instalacija i uključivanje
1. `app.yml` → `hooks.after_code` dodati `git clone https://github.com/adopilot/discourse-blazor-bridge.git`, pa `./launcher rebuild app` (~15 min prekida).
2. Admin → Settings → `blazor_bridge_enabled` = true (podrazumijevano je isključeno).
3. Admin → API → New API Key: opis "Blazor bridge", korisnik = jedan korisnik (Api-Username), scope **Blazor bridge → open**. Ključ ide samo u Blazor server konfiguraciju.

## Povratak
Isključiti `blazor_bridge_enabled`. Plugin tada ne radi ništa; Blazor dobija 404 i otvara link u novom tabu.

## Ograničenja
Browser ne dopušta da jedna stranica fokusira tab druge domene, pa forum tab može samo treptati naslovom ili poslati obavještenje.
