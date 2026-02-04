-- INSTRUCTIONS TO MAKE A USER AN ADMIN
-- 1. Sign up a new user in the app (or use an existing one).
-- 2. Replace 'your_email@example.com' with the user's email address below.
-- 3. Run this query in your Supabase SQL Editor.

UPDATE public.profiles
SET role = 'admin'
WHERE email = 'your_email@example.com';

-- Verify the change
SELECT * FROM public.profiles WHERE role = 'admin';
