-- 令和8年11月定例会の本会議結果を反映する。
-- 人事案件は委員会審査なし。請願は委員会採択と本会議不採択を区別する。
ALTER TABLE public.bills ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.bill_contents ENABLE ROW LEVEL SECURITY;

UPDATE public.bills b
SET status = CASE WHEN b.originating_house = 'PETITION'
    THEN 'rejected'::bill_status_enum ELSE 'enacted'::bill_status_enum END,
  status_note = CASE
    WHEN b.slug = 'r8-11-seigan-1'
      THEN '産業建設常任委員会で採択。本会議で否決され、請願は不採択（2026年12月22日）。'
    WHEN b.slug = 'r8-11-gidai-78'
      THEN '本会議で承認'
    WHEN b.slug IN (
      'r8-11-gidai-98', 'r8-11-gidai-99', 'r8-11-gidai-100',
      'r8-11-gidai-101', 'r8-11-gidai-102', 'r8-11-gidai-103'
    ) THEN '本会議で同意（2026年12月22日）'
    ELSE b.committee_name || 'で可決。本会議で可決（2026年12月22日）'
  END,
  updated_at = now()
FROM public.diet_sessions s
WHERE b.diet_session_id = s.id
  AND s.slug = 'r8-11-teireikai'
  AND (
    b.slug = 'r8-11-seigan-1'
    OR b.slug ~ '^r8-11-gidai-(7[8-9]|8[0-9]|9[0-9]|10[0-4])$'
  );

-- 請願の公開本文から「本会議での採決待ち」を除き、最終結果を示す。
UPDATE public.bill_contents c
SET summary = replace(
    c.summary,
    '産業建設常任委員会で採択され、本会議の採決待ちです。',
    '産業建設常任委員会で採択されましたが、本会議で否決され、請願は不採択となりました。'
  ),
  content = replace(
    c.content,
    E'## 現在の審議状況\n産業建設常任委員会で採択されました。本会議での採決待ちです。\n委員会での採択と、本会議での最終的な採択は別の段階です。',
    E'## 審議結果\n産業建設常任委員会では採択されましたが、2026年12月22日の本会議で否決されました。請願の最終結果は不採択です。'
  ),
  updated_at = now()
FROM public.bills b
JOIN public.diet_sessions s ON s.id = b.diet_session_id
WHERE c.bill_id = b.id
  AND b.slug = 'r8-11-seigan-1'
  AND s.slug = 'r8-11-teireikai'
  AND c.difficulty_level = 'normal';

UPDATE public.bill_contents c
SET summary = replace(
    c.summary,
    '産業建設常任委員会で採択。本会議の採決待ち。',
    '産業建設常任委員会で採択。本会議で否決され、請願は不採択。'
  ),
  content = replace(
    c.content,
    E'- 本会議での採決待ち。委員会の採択を本会議の最終結果として扱ってはいません。\n採択日、賛否の内訳、本会議の結果は現時点の登録情報に含めていません。',
    E'- 2026年12月22日の本会議で否決。請願の最終結果は不採択です。\n委員会の採択日と賛否の内訳は、この登録情報には含まれていません。'
  ),
  updated_at = now()
FROM public.bills b
JOIN public.diet_sessions s ON s.id = b.diet_session_id
WHERE c.bill_id = b.id
  AND b.slug = 'r8-11-seigan-1'
  AND s.slug = 'r8-11-teireikai'
  AND c.difficulty_level = 'hard';

-- 最終日提案7件の本文に残る「採決結果は含まれない」を更新する。
UPDATE public.bill_contents c
SET content = replace(
    c.content,
    E'## 審議状況\n2026年12月22日の最終日に提案された議案です。採決結果は、この登録情報には含まれていません。',
    E'## 審議結果\n2026年12月22日の最終日に提案され、'
      || CASE WHEN b.slug = 'r8-11-gidai-104'
        THEN '予算常任委員会と本会議で可決されました。'
        ELSE '本会議で同意されました。' END
  ),
  updated_at = now()
FROM public.bills b
JOIN public.diet_sessions s ON s.id = b.diet_session_id
WHERE c.bill_id = b.id
  AND s.slug = 'r8-11-teireikai'
  AND b.slug IN (
    'r8-11-gidai-98', 'r8-11-gidai-99', 'r8-11-gidai-100',
    'r8-11-gidai-101', 'r8-11-gidai-102', 'r8-11-gidai-103',
    'r8-11-gidai-104'
  );
