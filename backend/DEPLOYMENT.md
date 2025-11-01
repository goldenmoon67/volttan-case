# Deployment Guide

## Render.com Deployment

### Step 1: Prepare Repository

```bash
git init
git add .
git commit -m "Initial commit"
git remote add origin <your-github-repo-url>
git push -u origin main
```

### Step 2: Deploy to Render

1. Go to [Render.com](https://render.com) and sign up/login
2. Click **"New +"** → **"Web Service"**
3. Connect your GitHub repository
4. Render will auto-detect `render.yaml`
5. Add environment variable: `FAL_API_KEY`
6. Click **"Create Web Service"**
7. Wait for deployment (5-10 minutes)

Your API will be live at: `https://your-service-name.onrender.com`

### Step 3: Test

```bash
curl https://your-service-name.onrender.com/api/health
```

## Environment Variables

| Variable | Required | Description |
|----------|----------|-------------|
| `FAL_API_KEY` | ✅ | Your fal.ai API key |
| `DATABASE_URL` | ❌ | Database URL (default: SQLite) |
| `ALLOWED_ORIGINS` | ❌ | CORS origins (default: *) |

## Render.com Notes

- **Free tier**: Service sleeps after 15 min inactivity
- **File storage**: Ephemeral (files deleted on restart)
- **Database**: SQLite is ephemeral on free tier

## Alternative Platforms

### Railway.app
1. Connect GitHub repository
2. Add environment variables
3. Auto-deploys

### Heroku
1. `heroku create your-app-name`
2. `heroku config:set FAL_API_KEY=your-key`
3. `git push heroku main`

## Production Checklist

- [ ] Change `ALLOWED_ORIGINS` from `*` to specific domain
- [ ] Use PostgreSQL for persistent storage
- [ ] Set up cloud storage (S3) for images
- [ ] Add monitoring/health checks
- [ ] Enable HTTPS

## Troubleshooting

**Service won't start:**
- Check logs in Render dashboard
- Verify dependencies in `requirements.txt`

**CORS errors:**
- Update `ALLOWED_ORIGINS` to your frontend domain

**Database errors:**
- Verify `DATABASE_URL` format
- For PostgreSQL: install `psycopg2-binary`
