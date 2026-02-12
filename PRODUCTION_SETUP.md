# 🚀 PRODUCTION DEPLOYMENT GUIDE

## Step 1: Deploy Backend to Render

### A. Sign Up for Render
1. Go to: **https://render.com/register**
2. Sign up with GitHub (recommended) or email
3. Verify your email

### B. Create Web Service
1. Click **"New +"** → **"Web Service"**
2. Select **"Build and deploy from a Git repository"**
3. Click **"Public Git repository"**
4. Paste: `https://github.com/YOUR_USERNAME/YOUR_REPO` (or upload folder)

### C. Configure Service
- **Name**: `aeo-agency-api`
- **Runtime**: `Node`
- **Build Command**: `npm install`
- **Start Command**: `npm start`
- **Instance Type**: `Free`

### D. Environment Variables (Add in Render Dashboard)
```
PORT=3000
NODE_ENV=production
STRIPE_SECRET_KEY=sk_live_your_key_here
STRIPE_WEBHOOK_SECRET=whsec_your_webhook_secret
SUPABASE_URL=https://your-project.supabase.co
SUPABASE_KEY=your_anon_key_here
SMTP_HOST=smtp.sendgrid.net
SMTP_PORT=587
SMTP_USER=apikey
SMTP_PASS=your_sendgrid_api_key
```

### E. Deploy
- Click **"Create Web Service"**
- Render will build and deploy automatical
- Your API will be live at: `https://aeo-agency-api.onrender.com`

---

## Step 2: Set Up Supabase Database

### A. Sign Up for Supabase
1. Go to: **https://supabase.com/dashboard**
2. Sign up with GitHub
3. Create new organization

### B. Create Project
1. Click **"New project"**
2. Name: `aeo-agency-db`
3. Database Password: (create strong password)
4. Region: Choose closest to you
5. Click **"Create new project"**

### C. Run Schema
1. In Supabase dashboard, go to **SQL Editor**
2. Copy contents of `supabase-schema.sql`
3. Paste and click **"Run"**
4. Verify tables created in **Table Editor**

### D. Get API Keys
1. Go to **Settings** → **API**
2. Copy **Project URL** (SUPABASE_URL)
3. Copy **anon public** key (SUPABASE_KEY)
4. Add these to Render environment variables

---

## Step 3: Configure Stripe Webhooks

### A. Get Webhook Secret
1. Go to: **https://dashboard.stripe.com/webhooks**
2. Click **"Add endpoint"**
3. Endpoint URL: `https://aeo-agency-api.onrender.com/webhooks/stripe`
4. Events to send:
   - `payment_intent.succeeded`
   - `customer.subscription.created`
   - `customer.subscription.updated`
5. Click **"Add endpoint"**
6. Copy **Signing secret** (starts with `whsec_`)
7. Add to Render as `STRIPE_WEBHOOK_SECRET`

### B. Get API Keys
1. Go to: **https://dashboard.stripe.com/apikeys**
2. Copy **Secret key** (starts with `sk_live_` or `sk_test_`)
3. Add to Render as `STRIPE_SECRET_KEY`

---

## Step 4: Configure SendGrid for Emails

### A. Sign Up for SendGrid
1. Go to: **https://signup.sendgrid.com/**
2. Create free account (100 emails/day free)
3. Verify your email

### B. Create API Key
1. Go to **Settings** → **API Keys**
2. Click **"Create API Key"**
3. Name: `AEO Agency`
4. Permissions: **Full Access**
5. Click **"Create & View"**
6. **COPY THE KEY** (won't be shown again!)

### C. Verify Sender
1. Go to **Settings** → **Sender Authentication**
2. Click **"Verify a Single Sender"**
3. Enter your email address
4. Verify via email link

### D. Add to Environment
Add to Render:
```
SMTP_HOST=smtp.sendgrid.net
SMTP_PORT=587
SMTP_USER=apikey
SMTP_PASS=SG.your_api_key_here
```

---

## Step 5: Test End-to-End

### A. API Health Check
Visit: `https://aeo-agency-api.onrender.com/health`
Should return: `{"status":"healthy","timestamp":"..."}`

### B. Test Campaigns Endpoint
Visit: `https://aeo-agency-api.onrender.com/api/campaigns`
Should return campaign array

### C. Test Lead Scraper Locally
```bash
node src/workers/leadScraper.js "lawyers" "Miami"
```
Check `data/` folder for results

### D. Test Outreach Bot
```bash
node src/workers/outreachBot.js
```
Check console for email preview URL

---

## Step 6: Launch First Campaign!

### A. Update Frontend API URL
1. Create `src/config/api.ts`:
```typescript
export const API_URL = 'https://aeo-agency-api.onrender.com';
```

2. Update fetch calls in pages:
```typescript
fetch(`${API_URL}/api/campaigns`)
```

3. Rebuild and redeploy frontend:
```bash
npm run build
npx surge dist --domain aeo-agency-system.surge.sh
```

### B. Launch Campaign via Dashboard
1. Visit: `https://aeo-agency-system.surge.sh/campaigns`
2. Click **"Launch New Autonomous Campaign"**
3. Enter:
   - Niche: "dentists"
   - Location: "Miami"
4. Watch the magic happen! ✨

### C. Monitor Results
- Check `/leads` for scraped clients
- Check `/financials` for revenue
- Monitor Render logs for activity

---

## 🎯 System Architecture (After Setup)

```
Frontend (Surge) → Backend API (Render) → Database (Supabase)
                          ↓
                    Workers (Local or Cron)
                          ↓
                   Lead Scraper → Outreach Bot → Stripe → Fulfillment
```

---

## 🆘 Troubleshooting

### Backend won't start on Render
- Check logs in Render dashboard
- Verify all environment variables are set
- Ensure `package.json` has correct dependencies

### Database connection fails
- Verify SUPABASE_URL and SUPABASE_KEY are correct
- Check Supabase project is running
- Ensure RLS policies allow service role access

### Stripe webhook not working
- Verify webhook secret matches Render env var
- Check endpoint URL is correct
- Test using Stripe CLI: `stripe listen --forward-to localhost:3000/webhooks/stripe`

### Emails not sending
- Verify SendGrid API key is valid
- Check sender is verified
- Review SendGrid activity logs

---

## ✅ Final Checklist

- [ ] Render deployed and live
- [ ] Supabase database created with schema
- [ ] Stripe webhook configured
- [ ] SendGrid configured with verified sender
- [ ] Frontend updated with production API URL
- [ ] Test campaign launched successfully
- [ ] Monitoring set up (Render logs, Supabase dashboard)

**You're ready to start acquiring customers automatically!** 🚀💰
