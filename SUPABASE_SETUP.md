# Supabase Database Setup Guide

## Required Tables & RLS Policies

### 1. users table (Auth Profile)

```sql
CREATE TABLE IF NOT EXISTS users (
  id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  email TEXT UNIQUE NOT NULL,
  role TEXT NOT NULL,
  business_name TEXT NOT NULL,
  business_address TEXT NOT NULL,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);
-- Jika tabel users sudah ada tetapi belum memiliki kolom business_address,
-- jalankan perintah berikut di SQL Editor Supabase:
-- 1) Tambahkan kolom (jika belum ada) dan isi nilai kosong sementara
--    agar trigger otomatis Supabase (yang menyalin dari auth.users) tidak gagal
--
-- ALTER TABLE users ADD COLUMN IF NOT EXISTS business_address TEXT;
-- ALTER TABLE users ADD COLUMN IF NOT EXISTS business_name TEXT;
-- UPDATE users SET business_name = '' WHERE business_name IS NULL;
-- UPDATE users SET business_address = '' WHERE business_address IS NULL;
--
-- 2) Set default kosong untuk mencegah kegagalan insert dari trigger
--
-- ALTER TABLE users ALTER COLUMN business_name SET DEFAULT '';
-- ALTER TABLE users ALTER COLUMN business_address SET DEFAULT '';
--
-- 3) (Opsional) Setelah memastikan trigger atau alur pembuatan user
--    mengisi kolom-kolom ini, Anda bisa menetapkan NOT NULL kembali:
--
-- ALTER TABLE users ALTER COLUMN business_name SET NOT NULL;
-- ALTER TABLE users ALTER COLUMN business_address SET NOT NULL;

ALTER TABLE users ENABLE ROW LEVEL SECURITY;

-- Users can view their own profile
CREATE POLICY "Users can view own profile"
  ON users FOR SELECT
  USING (auth.uid() = id);

-- Users can insert their own profile  
CREATE POLICY "Users can insert own profile"
  ON users FOR INSERT
  WITH CHECK (auth.uid() = id);

-- Users can update their own profile
CREATE POLICY "Users can update own profile"
  ON users FOR UPDATE
  USING (auth.uid() = id)
  WITH CHECK (auth.uid() = id);
```

### 2. menu_items table

```sql
CREATE TABLE IF NOT EXISTS menu_items (
  id TEXT PRIMARY KEY,
  user_id UUID REFERENCES users(id) ON DELETE CASCADE,
  name TEXT NOT NULL,
  price INTEGER NOT NULL,
  category TEXT,
  image_path TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS menu_items_user_id_idx ON menu_items(user_id);

ALTER TABLE menu_items ENABLE ROW LEVEL SECURITY;

-- Users can view their own menu items
CREATE POLICY "Users can view own menu items"
  ON menu_items FOR SELECT
  USING (auth.uid() = user_id OR user_id IS NULL);

-- Users can create menu items
CREATE POLICY "Users can create menu items"
  ON menu_items FOR INSERT
  WITH CHECK (auth.uid() = user_id);

-- Users can update their own menu items
CREATE POLICY "Users can update own menu items"
  ON menu_items FOR UPDATE
  USING (auth.uid() = user_id)
  WITH CHECK (auth.uid() = user_id);

-- Users can delete their own menu items
CREATE POLICY "Users can delete own menu items"
  ON menu_items FOR DELETE
  USING (auth.uid() = user_id);
```

### 3. categories table

```sql
CREATE TABLE IF NOT EXISTS categories (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID REFERENCES users(id) ON DELETE CASCADE,
  name TEXT NOT NULL,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  UNIQUE(user_id, name)
);

ALTER TABLE categories ENABLE ROW LEVEL SECURITY;

-- Anyone can view categories (shared)
CREATE POLICY "Anyone can view categories"
  ON categories FOR SELECT
  USING (true);

-- Users can create categories
CREATE POLICY "Users can create categories"
  ON categories FOR INSERT
  WITH CHECK (auth.uid() = user_id);

-- Users can update their own categories
CREATE POLICY "Users can update own categories"
  ON categories FOR UPDATE
  USING (auth.uid() = user_id)
  WITH CHECK (auth.uid() = user_id);

-- Users can delete their own categories
CREATE POLICY "Users can delete own categories"
  ON categories FOR DELETE
  USING (auth.uid() = user_id);
```

### 4. order_history table

```sql
CREATE TABLE IF NOT EXISTS order_history (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID REFERENCES users(id) ON DELETE CASCADE,
  items TEXT NOT NULL,
  subtotal INTEGER NOT NULL,
  tax INTEGER NOT NULL,
  total INTEGER NOT NULL,
  order_date TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  customer_name TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS order_history_user_id_idx ON order_history(user_id);

ALTER TABLE order_history ENABLE ROW LEVEL SECURITY;

-- Users can view their own orders
CREATE POLICY "Users can view own orders"
  ON order_history FOR SELECT
  USING (auth.uid() = user_id);

-- Users can create orders
CREATE POLICY "Users can create orders"
  ON order_history FOR INSERT
  WITH CHECK (auth.uid() = user_id);
```

-- Grant basic table permissions to authenticated users
GRANT USAGE ON SCHEMA public TO authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON TABLE public.users TO authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON TABLE public.menu_items TO authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON TABLE public.categories TO authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON TABLE public.order_history TO authenticated;

## How to Apply in Supabase

1. Go to **Supabase Dashboard** → Your Project → **SQL Editor**
2. Copy each section above and run in the SQL Editor
3. Check the **Tables** section to verify all tables are created
4. Check **Authentication** → **Policies** to verify RLS policies

## Storage Setup

### menu-images bucket
1. Go to **Storage** → **Create new bucket**
2. Name: `menu-images`
3. Make **PUBLIC** (allow unauthenticated access to view)
4. Set permissions:
   - ✅ Authenticated users can upload
   - ✅ Public can read/view

## Troubleshooting

### Error: "Database error saving new user"
**Causes & Solutions:**
1. **users table doesn't exist** → Create it using SQL above
2. **RLS policies blocking insert** → Make sure policies allow `auth.uid() = id`
3. **Missing foreign key** → Ensure id is UUID type, not TEXT
4. **Email not unique** → Try different email, or delete existing one in users table

### Error: Menu items don't appear after insert
**Causes & Solutions:**
1. **RLS policies blocking read** → Check menu_items SELECT policy allows `user_id = auth.uid()`
2. **userId not being passed** → Check Flutter logs to see if userId is set correctly
3. **user_id column is NULL** → Verify userId is passed when inserting menu items
4. Check Supabase logs for detailed error messages

### Rate limiting issue "Terlalu banyak permintaan"
**Causes & Solutions:**
1. Wait 10-15 minutes (rate limit resets)
2. Check if behind VPN/Proxy (shared IP address)
3. Clear app cache and restart: `flutter clean`
4. Check Supabase Auth dashboard for rate limit details

## Debug Checklist

- [ ] All 4 tables created in Supabase
- [ ] RLS enabled on all tables
- [ ] All policies created correctly
- [ ] menu-images storage bucket is PUBLIC
- [ ] Email confirmation is DISABLED (for development)
- [ ] User can register successfully
- [ ] User profile appears in users table
- [ ] User can add menu items
- [ ] Menu items appear in menu_items table with correct user_id
- [ ] Menu items display in app after refresh

## Next Steps if Still Having Issues

1. Check Supabase **Logs** (top right → Logs)
2. Enable **Debug Console** in Flutter: `flutter run -v`
3. Share exact error messages from Supabase logs
4. Verify table schema matches above
5. Check user_id values in database are not NULL
