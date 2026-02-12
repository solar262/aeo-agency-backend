# AEO Agency Backend Deployment Instructions

## Deploy to Render.com (Free Tier)

### 1. **Sign Up for Render**
Visit: https://render.com/register

### 2. **Create Web Service**
1. Click "New +" → "Web Service"
2. Choose "Public Git repository"
3. Enter this directory path or upload the `backend-deploy` folder

### 3. **Configuration**
- **Name**: `aeo-agency-api`
- **Runtime**: Node
- **Build Command**: `npm install`
- **Start Command**: `npm start`
- **Instance Type**: Free

### 4. **Environment Variables**
Add these in Render dashboard:
```
PORT=3000
STRIPE_SECRET_KEY=sk_test_your_key_here
NODE_ENV=production
```

### 5. **Deploy**
Click "Create Web Service" - Render will:
- Install dependencies
- Start the server
- Give you a live URL like: `https://aeo-agency-api.onrender.com`

### 6. **Update Frontend**
Update your frontend at `aeo-agency-system.surge.sh` to point API calls to your new Render URL.

## Alternative: Quick Test with Glitch

1. Visit: https://glitch.com
2. Create new project → Import from GitHub
3. Upload `server.js` and `package.json`
4. Your API will be live instantly at: `https://your-project.glitch.me`

## Even Simpler: Run Backend Locally with Ngrok

```bash
# Terminal 1: Start backend
node pocket-server.cjs

# Terminal 2: Expose it
npx ngrok http 3000
```

Your API will be live at the ngrok URL (e.g., `https://abc123.ngrok.io`)
