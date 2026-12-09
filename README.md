# SHUEB.DEV — setup (Banglish)

Files:
- `index.html` — pura website
- `config.js` — Supabase keys + social links ekhane boshabi
- `supabase-setup.sql` — database + photo/audio storage ek click e banay

## 1. Supabase banao (free, ~5 min)
1. https://supabase.com → Sign up → **New project** (region: London / West EU).
2. Left menu → **SQL Editor** → New query → `supabase-setup.sql` er sob paste → **Run**.
3. **Authentication → Users → Add user → Create new user**
   - Email: `hussainmuhammadshueb8@gmail.com`
   - Password: nijer strong password
   - "Auto Confirm User" tick dibi.
4. **Authentication → Sign In / Providers** → "Allow new users to sign up" **OFF** kore de (jate onno keu account banate na pare).
5. **Project Settings → API** theke `Project URL` ar `anon public` key copy kore `config.js` e boshao.

## 2. Netlify te deploy
- Netlify → tor site (shuebuzz) → **Deploys** → folder ta (ei 4 ta file soho) drag & drop.
- Ba GitHub repo te push korle auto deploy.

## 3. Use kora
- Site er footer e **Owner login** (ba keyboard e `/` chepe terminal e `admin` likh).
- Login er por niche ekta dock ashbe: **+ Photos**, **+ Project**, **+ Song**.
- Prottek card e ✎ (edit) ar 🗑 (delete — duibar click) ashbe.
- Photo upload korle auto resize hoy (max 2000px, WebP) — storage bachay.
- Social: **+ Social** e Facebook/Instagram/LinkedIn/GitHub/YouTube/TikTok/Discord/WhatsApp link dao — icon nije theke bujhe nibe. Hero ar Contact duijaygay dekhabe.
- Song: MP3 upload korle site er player e baje + visualiser nache. YouTube/Spotify link o dite parbi.

Supabase free plan: 1 GB storage, 50 MB per file — onek photo/gaan dhorbe.
