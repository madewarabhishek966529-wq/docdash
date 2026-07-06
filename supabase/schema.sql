-- =============================================================
-- DOCDASH – Supabase Backend Schema
-- Run this entire file in Supabase SQL Editor (once)
-- =============================================================

-- ─────────────────────────────────────────────
-- 0. EXTENSIONS
-- ─────────────────────────────────────────────
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- ─────────────────────────────────────────────
-- 1. ENUM TYPES
-- ─────────────────────────────────────────────
DO $$ BEGIN
  CREATE TYPE user_role AS ENUM ('patient', 'doctor', 'admin');
EXCEPTION WHEN duplicate_object THEN NULL; END $$;

DO $$ BEGIN
  CREATE TYPE appointment_status AS ENUM ('pending', 'accepted', 'rejected');
EXCEPTION WHEN duplicate_object THEN NULL; END $$;

-- ─────────────────────────────────────────────
-- 2. USERS TABLE (extends auth.users)
-- ─────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS public.users (
  id              UUID         PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  name            TEXT         NOT NULL,
  role            user_role    NOT NULL DEFAULT 'patient',
  specialization  TEXT,                         -- only for doctors
  email           TEXT         NOT NULL,
  phone           TEXT,
  avatar_url      TEXT,
  location        TEXT         DEFAULT '',
  created_at      TIMESTAMPTZ  NOT NULL DEFAULT NOW(),

  -- doctors only: extra profile fields
  hospital        TEXT,
  qualifications  TEXT,
  rating          NUMERIC(3,2) DEFAULT 0,
  review_count    INT          DEFAULT 0,
  experience_years INT         DEFAULT 0,
  patients_count  INT          DEFAULT 0,
  consultation_fee NUMERIC(10,2) DEFAULT 0,
  about           TEXT,
  is_available    BOOLEAN      DEFAULT TRUE,

  CONSTRAINT chk_specialization CHECK (
    role != 'doctor' OR specialization IS NOT NULL
  )
);

-- ─────────────────────────────────────────────
-- 3. APPOINTMENTS TABLE
-- ─────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS public.appointments (
  id           UUID             PRIMARY KEY DEFAULT uuid_generate_v4(),
  patient_id   UUID             NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
  doctor_id    UUID             NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
  date         DATE             NOT NULL,
  time         TIME             NOT NULL,
  status       appointment_status NOT NULL DEFAULT 'pending',
  notes        TEXT,
  created_at   TIMESTAMPTZ      NOT NULL DEFAULT NOW(),

  CONSTRAINT chk_no_self_appt CHECK (patient_id != doctor_id)
);

-- Index for fast role-based queries
CREATE INDEX IF NOT EXISTS idx_appointments_patient ON public.appointments(patient_id);
CREATE INDEX IF NOT EXISTS idx_appointments_doctor  ON public.appointments(doctor_id);
CREATE INDEX IF NOT EXISTS idx_appointments_status  ON public.appointments(status);

-- ─────────────────────────────────────────────
-- 4. AVAILABILITY TABLE (optional)
-- ─────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS public.availability (
  id         UUID  PRIMARY KEY DEFAULT uuid_generate_v4(),
  doctor_id  UUID  NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
  day        TEXT  NOT NULL,          -- e.g. 'Monday'
  time_slots JSONB NOT NULL DEFAULT '[]'::JSONB,

  UNIQUE (doctor_id, day)
);

CREATE INDEX IF NOT EXISTS idx_availability_doctor ON public.availability(doctor_id);

-- ─────────────────────────────────────────────
-- 5. AUTO-CREATE USER PROFILE ON SIGNUP
--    Called by auth trigger below
-- ─────────────────────────────────────────────
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  INSERT INTO public.users (id, name, email, role, avatar_url)
  VALUES (
    NEW.id,
    COALESCE(
      NEW.raw_user_meta_data->>'name',
      NEW.raw_user_meta_data->>'full_name',
      split_part(NEW.email, '@', 1)
    ),
    NEW.email,
    COALESCE((NEW.raw_user_meta_data->>'role')::user_role, 'patient'),
    COALESCE(
      NEW.raw_user_meta_data->>'avatar_url',
      NEW.raw_user_meta_data->>'picture'
    )
  )
  ON CONFLICT (id) DO NOTHING;
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();

-- ─────────────────────────────────────────────
-- 6. ROW LEVEL SECURITY
-- ─────────────────────────────────────────────

-- ── users ──────────────────────────────────

ALTER TABLE public.users ENABLE ROW LEVEL SECURITY;

-- Anyone can read doctor profiles
CREATE POLICY "Doctors are publicly readable"
  ON public.users FOR SELECT
  USING (role = 'doctor');

-- Users can read their own profile (any role)
CREATE POLICY "Users can read own profile"
  ON public.users FOR SELECT
  USING (auth.uid() = id);

-- Users can update only their own profile
CREATE POLICY "Users can update own profile"
  ON public.users FOR UPDATE
  USING (auth.uid() = id)
  WITH CHECK (auth.uid() = id);

-- ── appointments ───────────────────────────

ALTER TABLE public.appointments ENABLE ROW LEVEL SECURITY;

-- Patients can INSERT their own appointments
CREATE POLICY "Patients can create appointments"
  ON public.appointments FOR INSERT
  WITH CHECK (auth.uid() = patient_id);

-- Patients can view only their own appointments
CREATE POLICY "Patients can view own appointments"
  ON public.appointments FOR SELECT
  USING (auth.uid() = patient_id);

-- Doctors can view appointments assigned to them
CREATE POLICY "Doctors can view their appointments"
  ON public.appointments FOR SELECT
  USING (auth.uid() = doctor_id);

-- Doctors can update status of appointments assigned to them
CREATE POLICY "Doctors can update appointment status"
  ON public.appointments FOR UPDATE
  USING (auth.uid() = doctor_id)
  WITH CHECK (auth.uid() = doctor_id);

-- Patients can cancel (update) their own appointments
CREATE POLICY "Patients can cancel appointments"
  ON public.appointments FOR UPDATE
  USING (auth.uid() = patient_id)
  WITH CHECK (auth.uid() = patient_id);

-- ── availability ───────────────────────────

ALTER TABLE public.availability ENABLE ROW LEVEL SECURITY;

-- Everyone can read availability (to book)
CREATE POLICY "Availability is publicly readable"
  ON public.availability FOR SELECT
  USING (true);

-- Only the doctor themselves can manage their availability
CREATE POLICY "Doctors manage own availability"
  ON public.availability FOR ALL
  USING (auth.uid() = doctor_id)
  WITH CHECK (auth.uid() = doctor_id);


-- =============================================================
-- EXAMPLE QUERIES (copy & paste into your Flutter service)
-- =============================================================

/*
── A. Sign Up (patient) ──────────────────────────────────────
  supabase.auth.signUp(
    email: email,
    password: password,
    data: {'name': name, 'role': 'patient'},
  );

── B. Sign In ────────────────────────────────────────────────
  supabase.auth.signInWithPassword(
    email: email,
    password: password,
  );

── C. Fetch All Doctors ─────────────────────────────────────
  supabase
    .from('users')
    .select()
    .eq('role', 'doctor')
    .eq('is_available', true)
    .order('rating', ascending: false);

── D. Insert Appointment (status = 'pending') ───────────────
  supabase.from('appointments').insert({
    'patient_id': supabase.auth.currentUser!.id,
    'doctor_id': doctorId,
    'date': date,         // 'YYYY-MM-DD'
    'time': time,         // 'HH:MM:SS'
    'status': 'pending',
  });

── E. Patient: Get Own Appointments ─────────────────────────
  supabase
    .from('appointments')
    .select('*, doctor:doctor_id(name, specialization, avatar_url)')
    .eq('patient_id', supabase.auth.currentUser!.id)
    .order('date', ascending: false);

── F. Doctor: Get Pending Appointments ──────────────────────
  supabase
    .from('appointments')
    .select('*, patient:patient_id(name, avatar_url)')
    .eq('doctor_id', supabase.auth.currentUser!.id)
    .eq('status', 'pending')
    .order('date', ascending: true);

── G. Doctor: Update Appointment Status ─────────────────────
  supabase
    .from('appointments')
    .update({'status': 'accepted'})      // or 'rejected'
    .eq('id', appointmentId)
    .eq('doctor_id', supabase.auth.currentUser!.id);

── H. Fetch Doctor Availability ─────────────────────────────
  supabase
    .from('availability')
    .select()
    .eq('doctor_id', doctorId);
*/
