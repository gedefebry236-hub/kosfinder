-- ============================================================
-- KosFinder — Initial Schema & RLS Policies
-- ============================================================

-- 1. Tabel kos
CREATE TABLE public.kos (
    id                    uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id               uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    nama                  text NOT NULL,
    alamat                text NOT NULL,
    harga                 integer NOT NULL CHECK (harga >= 0),
    tipe                  text NOT NULL CHECK (tipe IN ('Putra', 'Putri', 'Campur')),
    fasilitas_wifi        boolean NOT NULL DEFAULT false,
    fasilitas_ac          boolean NOT NULL DEFAULT false,
    fasilitas_kmd         boolean NOT NULL DEFAULT false,
    fasilitas_parkir      boolean NOT NULL DEFAULT false,
    fasilitas_kasur_lemari boolean NOT NULL DEFAULT false,
    jumlah_kamar          integer NOT NULL CHECK (jumlah_kamar >= 0),
    no_hp                 text NOT NULL,
    deskripsi             text CHECK (length(deskripsi) <= 300),
    created_at            timestamptz NOT NULL DEFAULT now(),
    updated_at            timestamptz NOT NULL DEFAULT now()
);

-- 2. Index untuk pencarian area (case-insensitive) dan urutan terbaru
CREATE INDEX idx_kos_alamat_lower ON public.kos (lower(alamat));
CREATE INDEX idx_kos_created_at   ON public.kos (created_at DESC);

-- 3. Aktifkan RLS
ALTER TABLE public.kos ENABLE ROW LEVEL SECURITY;

-- 4. Policies

-- SELECT: semua orang boleh melihat (pencari tidak perlu login)
CREATE POLICY "kos_select_all"
    ON public.kos FOR SELECT
    USING (true);

-- INSERT: hanya user yang terautentikasi, dan user_id harus sama dengan uid
CREATE POLICY "kos_insert_owner"
    ON public.kos FOR INSERT
    TO authenticated
    WITH CHECK (auth.uid() = user_id);

-- UPDATE: hanya pemilik kos yang bersangkutan
CREATE POLICY "kos_update_owner"
    ON public.kos FOR UPDATE
    TO authenticated
    USING (auth.uid() = user_id)
    WITH CHECK (auth.uid() = user_id);

-- DELETE: hanya pemilik kos yang bersangkutan
CREATE POLICY "kos_delete_owner"
    ON public.kos FOR DELETE
    TO authenticated
    USING (auth.uid() = user_id);

-- 5. Trigger untuk auto-update updated_at
CREATE OR REPLACE FUNCTION public.set_updated_at()
RETURNS trigger AS $$
BEGIN
    NEW.updated_at = now();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_kos_updated_at
    BEFORE UPDATE ON public.kos
    FOR EACH ROW
    EXECUTE FUNCTION public.set_updated_at();
