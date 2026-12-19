-- 既存の市長提出・議員提出と区別して請願を登録する。
-- 新しいenum値の利用は次のマイグレーションで行う。
ALTER TYPE public.house_enum ADD VALUE IF NOT EXISTS 'PETITION';
ALTER TABLE public.bills ENABLE ROW LEVEL SECURITY;
