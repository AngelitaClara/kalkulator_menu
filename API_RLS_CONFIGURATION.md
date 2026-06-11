# API & RLS Settings Configuration

Panduan lengkap untuk mengonfigurasi 3 setting penting Supabase yang sering terlupakan.

---

## ⚠️ Mengapa 3 Setting Ini Penting?

| Setting | Purpose | Skip = Problem |
|---------|---------|---|
| **Enable Data API** | REST API autogenerate untuk flutter client | Aplikasi tidak bisa akses database |
| **Disable Auto-Expose Tables** | Kontrol manual mana table yang public | Security issue - data exposed unwanted |
| **Enable Auto RLS** | Default-deny approach untuk security | Akses data tidak terkontrol |

---

## 🔧 Step-by-Step Configuration

### Prerequisite
- ✅ Supabase project sudah dibuat
- ✅ Database tables sudah dibuat dengan SQL script

### Configuration

1. **Buka Supabase Dashboard**
   - Masuk ke project Anda di https://supabase.com

2. **Navigate ke Settings → API**
   - Klik **"Settings"** (ikon gear di bawah sidebar)
   - Pilih tab **"API"**

3. **Configure Data API**
   ```
   Cari: "Enable Data API"
   Action: Ensure toggle is ON (blue/enabled)
   Purpose: REST API autogenerate untuk flutter
   ```

4. **Configure Auto-Exposure**
   ```
   Cari: "Automatically expose new tables"
   Action: UNCHECK/DISABLE toggle (gray)
   Purpose: Manual control - lebih aman
   Reason: Prevent accidental exposure table baru
   ```

5. **Configure Automatic RLS**
   ```
   Cari: "Enable automatic RLS"
   Action: CHECK/ENABLE toggle (blue)
   Purpose: Automatic RLS trigger pada table baru
   Reason: Default deny - secure by default
   ```

6. **Save Settings**
   - Klik **"Save"** button
   - Tunggu konfirmasi success

---

## ✅ Verification

Setelah configuration, verify:

### Test 1: Check Data API Status
1. Buka **"Settings"** → **"API"**
2. Under "Data API Settings", cek:
   - ✅ "Enable Data API" = ON
   - ✅ "Automatically expose new tables" = OFF
   - ✅ "Enable automatic RLS" = ON

### Test 2: Verify RLS Policies
1. Buka **"SQL Editor"**
2. Run query:
   ```sql
   SELECT schemaname, tablename, rowsecurity 
   FROM pg_tables 
   WHERE schemaname = 'public';
   ```
3. Verify `rowsecurity` = `true` untuk semua tables

### Test 3: Test API Access
1. Jalankan Flutter app
2. Test Register → berhasil login
3. Test Add Menu → tersimpan di database
4. Ini membuktikan API working

---

## 🐛 Troubleshooting

### Error: "Not authenticated" saat register
**Penyebab:** Data API tidak enable
**Solusi:** 
1. Check Settings → API
2. Pastikan "Enable Data API" = ON

### Error: "Permission denied" saat read menu
**Penyebab:** RLS policy salah atau auto RLS disabled
**Solusi:**
1. Check "Enable automatic RLS" = ON
2. Verify RLS policies di table `menu_items`

### Table baru tidak ada di API
**Penyebab:** "Automatically expose new tables" masih ON
**Solusi:**
1. Set "Automatically expose new tables" = OFF
2. Manually expose table jika perlu

---

## 📊 Visual Reference

### Correct Settings (✅ Safe & Secure)

```
Settings → API

Enable Data API
[✓] ON (blue toggle)

Automatically expose new tables  
[ ] OFF (gray toggle)  ← DISABLED = Secure

Enable automatic RLS
[✓] ON (blue toggle)
```

---

## 🔒 Security Best Practices

1. **Always disable auto-expose**
   - Kontrol manual siapa akses apa
   
2. **Always enable auto RLS**
   - Gunakan RLS policies untuk row-level access
   
3. **Never disable Data API**
   - Client library butuh ini untuk komunikasi
   
4. **Review policies regularly**
   - Audit RLS policies setiap bulan

---

## 📝 Checklist untuk Project Setup

- [ ] Enable Data API = ON
- [ ] Auto-expose tables = OFF
- [ ] Auto RLS = ON
- [ ] Run SQL verification query
- [ ] Test Flutter app Register/Login
- [ ] Test Add Menu
- [ ] Verify data di database
- [ ] All checks passed ✓

---

## 📚 Reference Documentation

- **Supabase Data API**: https://supabase.com/docs/guides/api/rest/overview
- **Row Level Security**: https://supabase.com/docs/guides/auth/row-level-security
- **API Settings**: https://supabase.com/docs/reference/api-settings

---

**Status:** ✅ Settings berhasil dikonfigurasi

Setelah complete, aplikasi Flutter siap akses Supabase dengan aman!
