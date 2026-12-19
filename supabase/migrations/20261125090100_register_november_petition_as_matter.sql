-- 請願は既存の審議フローに載せ、委員会採択と本会議の最終結果を区別する。
ALTER TABLE public.bills ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.bill_contents ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.diet_sessions ENABLE ROW LEVEL SECURITY;

INSERT INTO public.bills
(id, name, originating_house, status, status_note, publish_status, published_at,
 is_featured, is_review_completed, diet_session_id, submitted_date, slug, committee_name, shugiin_url)
SELECT 'ce8beed9-6ae9-4878-9a4a-0a303e3e1b49',
 '請願第1号　草津市駒井沢地先「湖南幹線」交差点の信号機設置および閉鎖解除に関する請願書',
 'PETITION', 'in_receiving_house', '産業建設常任委員会で採択。本会議での採決待ち。',
 'published', now(), false, false, id, '2026-11-10T00:00:00+00', 'r8-11-seigan-1', '産業建設常任委員会',
 'https://ohihifbenhmjofxjjbfd.supabase.co/storage/v1/object/public/session-documents/r8-11-teireikai/petition-1-committee-adopted.pdf'
FROM public.diet_sessions
WHERE slug = 'r8-11-teireikai'
ON CONFLICT (id) DO NOTHING;

INSERT INTO public.bill_contents (bill_id, difficulty_level, title, summary, content)
SELECT id, 'normal',
 '請願第1号：湖南幹線の交差点に信号機の設置と通行再開を求める請願',
 '湖南幹線中央交差点の信号機設置・閉鎖解除と、周辺道路や通学路の安全対策などを市に求める請願です。産業建設常任委員会で採択され、本会議の採決待ちです。',
 $petition_normal$## どんな請願？
草津市駒井沢地先の湖南幹線にある中央交差点について、信号機を設置し、閉鎖を解除するよう市に求める請願です。

## 現在の審議状況
産業建設常任委員会で採択されました。本会議での採決待ちです。
委員会での採択と、本会議での最終的な採択は別の段階です。

## 求めていること
1. 市が県警察本部との協議を始め、交差点への信号機設置を進めること。
2. 信号機の設置・交差点の開放まで、狭い市道や通学路への車の流入を防ぐ安全対策を行うこと。
3. 周辺交差点の安全対策と渋滞対策を行うこと。
4. 地元の商業地の発展に向け、企業誘致を支援すること。

## 請願の基本情報
- 請願番号：請願第1号
- 請願書の日付：2026年11月10日
- 請願者：川原町自治会・駒井沢町自治会
- 紹介議員：瀬川裕海議員
- 付託先：産業建設常任委員会

## 原文
[請願文書表を読む（PDF）](https://ohihifbenhmjofxjjbfd.supabase.co/storage/v1/object/public/session-documents/r8-11-teireikai/petition-1-committee-adopted.pdf)
$petition_normal$
FROM public.bills WHERE id = 'ce8beed9-6ae9-4878-9a4a-0a303e3e1b49' AND originating_house = 'PETITION'
ON CONFLICT (bill_id, difficulty_level) DO NOTHING;

INSERT INTO public.bill_contents (bill_id, difficulty_level, title, summary, content)
SELECT id, 'hard',
 '請願第1号　草津市駒井沢地先「湖南幹線」交差点の信号機設置および閉鎖解除に関する請願書',
 '中央交差点の信号機設置と閉鎖解除、通学路等への車両流入対策、周辺交差点の安全対策・渋滞緩和、企業誘致支援を求める請願。産業建設常任委員会で採択。本会議の採決待ち。',
 $petition_hard$## 請願件名
請願第1号　草津市駒井沢地先「湖南幹線」交差点の信号機設置および閉鎖解除に関する請願書

## 審査経過
- 産業建設常任委員会へ付託。
- 同委員会で採択。
- 本会議での採決待ち。委員会の採択を本会議の最終結果として扱ってはいません。
採択日、賛否の内訳、本会議の結果は現時点の登録情報に含めていません。

## 願意
請願者は、主要地方道草津守山線（湖南幹線）と市道が交差する中央交差点について、仮設ガードレールによる閉鎖の早期解除と信号制御による供用開始を求めています。

## 請願事項
1. 草津市駒井沢地先の湖南幹線中央交差点への信号機早期設置に向け、市が滋賀県警察本部との協議を直ちに開始すること。
2. 信号機設置・交差点開放までの間、狭隘な市道や通学路への車両流入を防ぐ実効性のある安全対策を講じること。
3. 周辺交差点（栗東志那中線・笠縫東小学校前）の安全対策と渋滞緩和に向けた暫定措置を講じること。
4. 特定商業地域・近隣商業地域としての発展に向け、交通インフラを理由とする優良店舗の撤退を防ぐための企業誘致支援を行うこと。

## 提出情報
- 請願書日付：2026年11月10日
- 請願者：川原町自治会・駒井沢町自治会
- 紹介議員：瀬川裕海議員
- 所管委員会：産業建設常任委員会

## 出典
[請願文書表（公開用PDF）](https://ohihifbenhmjofxjjbfd.supabase.co/storage/v1/object/public/session-documents/r8-11-teireikai/petition-1-committee-adopted.pdf)
$petition_hard$
FROM public.bills WHERE id = 'ce8beed9-6ae9-4878-9a4a-0a303e3e1b49' AND originating_house = 'PETITION'
ON CONFLICT (bill_id, difficulty_level) DO NOTHING;

-- PDFは請願詳細ページの出典に引き継ぐ。所信表明など他の会期資料は保持する。
UPDATE public.diet_sessions s
SET related_documents = COALESCE(
  (SELECT jsonb_agg(d) FROM jsonb_array_elements(s.related_documents) d
   WHERE d->>'url' IS DISTINCT FROM 'https://ohihifbenhmjofxjjbfd.supabase.co/storage/v1/object/public/session-documents/r8-11-teireikai/petition-1-committee-adopted.pdf'),
  '[]'::jsonb)
WHERE s.slug = 'r8-11-teireikai'
  AND EXISTS (SELECT 1 FROM public.bills b
              WHERE b.id = 'ce8beed9-6ae9-4878-9a4a-0a303e3e1b49'
                AND b.diet_session_id = s.id AND b.originating_house = 'PETITION');
