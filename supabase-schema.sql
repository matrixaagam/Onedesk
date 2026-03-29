-- ============================================================
-- OneDesk — Supabase SQL Schema
-- Run this in your Supabase SQL Editor
-- ============================================================

-- NOTES TABLE
CREATE TABLE IF NOT EXISTS notes (
  id          uuid DEFAULT gen_random_uuid() PRIMARY KEY,
  class       int NOT NULL,
  subject     text NOT NULL,
  chapter     text NOT NULL,
  title       text,
  content     text NOT NULL,
  source_url  text,
  created_at  timestamptz DEFAULT now(),
  updated_at  timestamptz DEFAULT now()
);

CREATE INDEX idx_notes_class_subject ON notes(class, subject);
CREATE INDEX idx_notes_chapter ON notes(chapter);

-- PYQ TABLE
CREATE TABLE IF NOT EXISTS pyq (
  id            uuid DEFAULT gen_random_uuid() PRIMARY KEY,
  class         int NOT NULL,
  subject       text NOT NULL,
  chapter       text NOT NULL,
  year          int NOT NULL,
  question_type text NOT NULL, -- 'Long Answer', 'Short Answer', 'Very Short Answer', 'MCQ', 'Case Based'
  marks         int NOT NULL DEFAULT 1,
  question      text NOT NULL,
  answer        text,
  set_name      text,          -- e.g. 'Set 1', 'Set 2', 'Set 3'
  created_at    timestamptz DEFAULT now()
);

CREATE INDEX idx_pyq_class_subject ON pyq(class, subject);
CREATE INDEX idx_pyq_chapter ON pyq(chapter);
CREATE INDEX idx_pyq_year ON pyq(year);

-- USER PROGRESS TABLE (optional, for multi-device sync)
CREATE TABLE IF NOT EXISTS user_progress (
  id                  uuid DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id             uuid REFERENCES auth.users(id) ON DELETE CASCADE,
  completed_chapters  text[] DEFAULT '{}',
  weak_areas          text[] DEFAULT '{}',
  study_streak        int DEFAULT 0,
  last_study_date     date,
  today_minutes       int DEFAULT 0,
  daily_goal_minutes  int DEFAULT 120,
  flashcard_scores    jsonb DEFAULT '{}',
  updated_at          timestamptz DEFAULT now()
);

-- ROW LEVEL SECURITY
ALTER TABLE notes ENABLE ROW LEVEL SECURITY;
ALTER TABLE pyq ENABLE ROW LEVEL SECURITY;
ALTER TABLE user_progress ENABLE ROW LEVEL SECURITY;

-- Public read for notes and PYQ (no login needed to read)
CREATE POLICY "Public can read notes" ON notes
  FOR SELECT USING (true);

CREATE POLICY "Public can read pyq" ON pyq
  FOR SELECT USING (true);

-- Admin can insert/update notes and PYQ
CREATE POLICY "Service role can manage notes" ON notes
  FOR ALL USING (auth.role() = 'service_role');

CREATE POLICY "Service role can manage pyq" ON pyq
  FOR ALL USING (auth.role() = 'service_role');

-- Users can only see their own progress
CREATE POLICY "Users can manage own progress" ON user_progress
  FOR ALL USING (auth.uid() = user_id);

-- ============================================================
-- SAMPLE DATA — Insert some notes and PYQs to get started
-- ============================================================

-- Sample Physics Class 12 Notes
INSERT INTO notes (class, subject, chapter, title, content) VALUES
(12, 'Physics', 'Electric Charges and Fields',
 'Electric Charges and Fields — Complete Notes',
 '# Electric Charges and Fields

## Key Concepts

**Electric Charge** is a fundamental property of matter. Two types:
- **Positive charge** (protons)
- **Negative charge** (electrons)

### Coulomb''s Law
Force between two point charges: **F = kq₁q₂/r²**
k = 9×10⁹ N·m²/C²

### Electric Field Intensity
E = F/q₀ = kQ/r²

For dipole:
- Axial: E = 2kp/r³
- Equatorial: E = kp/r³

## Gauss''s Law
φ = Q_enc/ε₀

Applications:
- Infinite line charge: E = λ/2πε₀r
- Infinite plane sheet: E = σ/2ε₀
- Outside sphere: E = kQ/r²
- Inside shell: E = 0

## Important Formulas
| Quantity | Formula |
|---|---|
| Electric force | F = kq₁q₂/r² |
| Electric field | E = kQ/r² |
| Electric flux | φ = E·A·cosθ |
| Dipole moment | p = q·2a |'
);

-- Sample PYQ data
INSERT INTO pyq (class, subject, chapter, year, question_type, marks, question, answer) VALUES
(12, 'Physics', 'Electric Charges and Fields', 2023, 'Long Answer', 5,
 'State Gauss''s law. Using Gauss''s law, derive an expression for the electric field intensity due to a uniformly charged infinite plane sheet.',
 'Gauss''s Law: The total electric flux through a closed surface = Q_enc/ε₀

Derivation:
- Consider infinite sheet with surface charge density σ
- Cylindrical Gaussian surface perpendicular to sheet
- Flux through curved surface = 0
- Total flux = 2EA = σA/ε₀
- Therefore E = σ/2ε₀'
),
(12, 'Physics', 'Current Electricity', 2023, 'Short Answer', 3,
 'Define drift velocity. Obtain the expression for current in terms of drift velocity.',
 'Drift velocity: Average velocity of free electrons under applied electric field.
I = nAev_d
n = electron density, A = area, e = charge, v_d = drift velocity'
),
(12, 'Mathematics', 'Integrals', 2023, 'Long Answer', 6,
 'Find ∫(x² + 1)/(x⁴ + 1) dx',
 'Divide by x²: ∫(1 + 1/x²)/(x² + 1/x²) dx
Let t = x - 1/x, dt = (1 + 1/x²)dx
= ∫dt/(t² + 2) = (1/√2)tan⁻¹(t/√2) + C
= (1/√2)tan⁻¹((x² - 1)/(√2·x)) + C'
),
(12, 'Chemistry', 'Electrochemistry', 2023, 'Long Answer', 5,
 'Explain the working of a Daniel cell. Write electrode reactions and calculate the standard EMF.',
 'Daniel Cell:
Anode (Zn): Zn → Zn²⁺ + 2e⁻ (oxidation), E° = +0.76V
Cathode (Cu): Cu²⁺ + 2e⁻ → Cu (reduction), E° = +0.34V
E°cell = E°cathode - E°anode = 0.34 - (-0.76) = 1.10V'
);

-- ============================================================
-- HOW TO BULK INSERT PYQs (use Supabase Table Editor or CSV import)
-- Download CBSE PYPs from cbse.gov.in and insert chapter-wise
-- ============================================================
