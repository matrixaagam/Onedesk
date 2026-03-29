# OneDesk — CBSE Study Companion

A modern, full-featured study app for CBSE Class 11 & 12 students.

## Features
1. **Notes Database** — Chapter-wise notes for all CBSE subjects (AI-generated if not in DB)
2. **Flashcard Generator** — AI-generated cards with scoring and weak area detection
3. **Topic Explainer** — Select any text in notes to get an AI explanation
4. **Study Timer** — Pomodoro/custom timer with background music
5. **Student Dashboard** — Streak, syllabus checklist, progress, AI advisor
6. **Weak Area Plan** — AI study plans based on your weak areas
7. **PYQ Bank** — Previous year questions with AI hints and answers

## Tech Stack
- **Frontend**: Vite + React
- **State**: Zustand (persisted to localStorage)
- **Database**: Supabase (Postgres, free tier)
- **AI**: Anthropic Claude API
- **Hosting**: Vercel (free tier)
- **Fonts**: DM Serif Display + DM Sans (Google Fonts)

---

## Setup Guide

### Step 1 — Clone & Install

```bash
# In your terminal
npm create vite@latest onedesk -- --template react
cd onedesk

# Replace all files with the provided OneDesk files

npm install
```

Install all dependencies:
```bash
npm install @supabase/supabase-js lucide-react react-router-dom zustand react-hot-toast date-fns
```

---

### Step 2 — Set Up Supabase (FREE)

1. Go to [supabase.com](https://supabase.com) → Sign up (free)
2. Click **New Project**
3. Set a name (e.g. `onedesk`) and a database password
4. Wait ~2 mins for the project to provision
5. Go to **SQL Editor** (left sidebar)
6. Paste the entire contents of `supabase-schema.sql` and click **Run**
7. Go to **Settings → API**:
   - Copy the **Project URL** (looks like `https://xxxx.supabase.co`)
   - Copy the **anon/public** key

---

### Step 3 — Get Anthropic API Key

1. Go to [console.anthropic.com](https://console.anthropic.com)
2. Sign up and go to **API Keys**
3. Click **Create Key**
4. Copy the key (starts with `sk-ant-...`)

> **Note**: Claude API is pay-per-use. For student use, typical cost is < ₹50/month.
> For production, move AI calls to Vercel Edge Functions to protect your key.

---

### Step 4 — Configure Environment Variables

Create a `.env` file in the project root:

```env
VITE_SUPABASE_URL=https://yourproject.supabase.co
VITE_SUPABASE_ANON_KEY=your_supabase_anon_key_here
VITE_ANTHROPIC_API_KEY=sk-ant-your-key-here
```

---

### Step 5 — Run Locally

```bash
npm run dev
```

Open [http://localhost:5173](http://localhost:5173)

---

### Step 6 — Deploy to Vercel (FREE)

```bash
# Install Vercel CLI
npm install -g vercel

# Deploy
vercel

# Follow the prompts:
# - Link to existing project or create new
# - Framework: Vite
# - Build command: npm run build
# - Output directory: dist
```

**Add environment variables in Vercel:**
1. Go to your project on [vercel.com](https://vercel.com)
2. Settings → Environment Variables
3. Add the same 3 variables from your `.env` file

Then redeploy:
```bash
vercel --prod
```

---

## Adding Notes to Supabase

Use the Supabase Table Editor (GUI) or import via CSV:

**Via Table Editor:**
1. Go to Supabase → Table Editor → `notes`
2. Click Insert Row
3. Fill: class, subject, chapter, title, content (markdown), source_url

**Via CSV import:**
1. Prepare a CSV with columns: class, subject, chapter, title, content
2. Supabase → Table Editor → Import Data

**AI-generated fallback**: If a chapter has no notes in Supabase, the app auto-generates them using Claude AI when the student opens that chapter.

---

## Adding PYQs to Supabase

Download past papers from [cbse.gov.in](https://cbse.gov.in) and add chapter-wise:

**Via SQL:**
```sql
INSERT INTO pyq (class, subject, chapter, year, question_type, marks, question, answer)
VALUES (12, 'Physics', 'Current Electricity', 2024, 'Long Answer', 5, 'Question text...', 'Answer...');
```

**Quick method**: Use ChatGPT/Claude to extract questions from CBSE PDFs and format as SQL INSERT statements, then paste into Supabase SQL Editor.

---

## Project Structure

```
src/
├── components/
│   ├── layout/       Layout + sidebar
│   └── ui/           Reusable components (Button, Card, Badge…)
├── lib/
│   ├── ai.js         Claude API wrapper
│   ├── supabase.js   Supabase client
│   └── curriculum.js Full CBSE syllabus data
├── pages/
│   ├── Dashboard.jsx
│   ├── Notes.jsx
│   ├── Flashcards.jsx
│   ├── Timer.jsx
│   ├── PYQ.jsx
│   └── WeakAreaPlan.jsx
├── store/
│   └── index.js      Zustand global state
└── index.css         Design system / CSS variables
```

---

## Free Tier Limits

| Service | Free Limit | OneDesk Usage |
|---------|-----------|---------------|
| Vercel Hosting | 100GB bandwidth/mo | Well within limits |
| Supabase DB | 500MB storage, 50MB file | Sufficient for notes |
| Supabase API | 2M requests/mo | More than enough |
| Anthropic API | Pay-per-use | ~₹0.50–₹2 per AI request |

> The app works completely offline for non-AI features (notes from DB, timer, checklist). AI features require the API key.

---

## Security Note

For production with many users, proxy the Anthropic API through a Vercel Edge Function:

```js
// api/ai.js (Vercel serverless function)
export default async function handler(req, res) {
  const response = await fetch('https://api.anthropic.com/v1/messages', {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      'x-api-key': process.env.ANTHROPIC_API_KEY, // Server-side only
      'anthropic-version': '2023-06-01',
    },
    body: JSON.stringify(req.body),
  })
  const data = await response.json()
  res.json(data)
}
```

Then update `src/lib/ai.js` to call `/api/ai` instead of the Anthropic URL directly.
