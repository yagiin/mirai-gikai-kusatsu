import { describe, expect, it } from "vitest";
import { BILL_CSV_COLUMNS, parseBillCsv, serializeBillCsv } from "./bill-csv";

const header = BILL_CSV_COLUMNS.join(",");

describe("bill CSV", () => {
  it("IDが空欄の行を新規議案として読み込む", () => {
    const csv = `${header}
,議第1号,introduced,,,2026-06-01,published,true,false,mayor,r8-6,gi-1,https://example.com,議第1号,概要,本文,,,
`;

    expect(parseBillCsv(csv)).toEqual([
      expect.objectContaining({
        id: null,
        name: "議第1号",
        originatingHouse: "HR",
        sessionSlug: "r8-6",
        hardTitle: "議第1号",
        hardSummary: "概要",
        hardContent: "本文",
      }),
    ]);
  });

  it("IDがある行を既存議案として読み込む", () => {
    const csv = `${header}
existing-id,議第2号,enacted,可決,予算常任委員会,2026-06-02,draft,false,true,member,r8-6,,,議第2号,概要,本文,詳しい議第2号,詳しい概要,詳しい本文
`;

    expect(parseBillCsv(csv)[0]).toEqual(
      expect.objectContaining({
        id: "existing-id",
        status: "enacted",
        statusNote: "可決",
        committeeName: "予算常任委員会",
        originatingHouse: "HC",
      })
    );
  });

  it("所管委員会の旧名称を拒否する", () => {
    const csv = `${header}
,議第3号,introduced,,予算委員会,2026-06-03,published,false,false,mayor,r8-6,,,議第3号,,,,,
`;

    expect(() => parseBillCsv(csv)).toThrow(
      "2行目: committee_nameは指定された委員会名または空欄にしてください"
    );
  });

  it("不正な真偽値を拒否する", () => {
    const csv = `${header}
,議第3号,introduced,,,2026-06-03,published,yes,false,mayor,r8-6,,,議第3号,,,,,
`;

    expect(() => parseBillCsv(csv)).toThrow(
      "2行目: is_featuredはtrue/falseまたは1/0にしてください"
    );
  });

  it("Excelで大文字になる真偽値と1/0を読み込む", () => {
    const csv = `${header}
,議第4号,introduced,,,2026-06-08,published,TRUE,0,mayor,r8-6,gi-4,,議第4号,概要,本文,,,
`;

    expect(parseBillCsv(csv)[0]).toEqual(
      expect.objectContaining({
        isFeatured: true,
        isReviewCompleted: false,
      })
    );
  });

  it("Excelで変換されやすいスラッシュ区切りの日付を正規化する", () => {
    const csv = `${header}
,議第4号,introduced,,,2026/6/8,published,false,false,mayor,r8-6,gi-4,,議第4号,概要,本文,,,
`;

    expect(parseBillCsv(csv)[0]?.submittedDate).toBe("2026-06-08");
  });

  it("存在しない日付を拒否する", () => {
    const csv = `${header}
,議第5号,introduced,,,2026/2/30,published,false,false,mayor,r8-6,gi-5,,議第5号,概要,本文,,,
`;

    expect(() => parseBillCsv(csv)).toThrow(
      "2行目: submitted_dateに存在しない日付があります"
    );
  });

  it("Excel向けのBOM付きCSVを出力する", () => {
    expect(serializeBillCsv([])).toBe(`\uFEFF${header}\n\n`);
  });
});

describe("petition CSV", () => {
  it("preserves petition type through CSV export and import", () => {
    const csv =
      header +
      "\n,請願第1号,in_receiving_house,産業建設常任委員会で採択,産業建設常任委員会,2026-11-10,published,false,false,petition,r8-11-teireikai,seigan-1,https://example.com/petition.pdf,請願第1号,概要,本文,,,\n";
    const rows = parseBillCsv(csv);
    expect(rows[0].originatingHouse).toBe("PETITION");
    expect(parseBillCsv(serializeBillCsv(rows))).toEqual(rows);
  });
});
