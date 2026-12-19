import { describe, expect, it } from "vitest";
import { getDecisionLabel, SUBMISSION_LABELS } from "./bill-matter";

describe("petition decisions", () => {
  it("labels final petition decisions as adoption rather than bill enactment", () => {
    expect(getDecisionLabel("enacted", "PETITION")).toBe("採択");
    expect(getDecisionLabel("rejected", "PETITION")).toBe("不採択");
    expect(SUBMISSION_LABELS.PETITION).toContain("請願");
  });
  it("preserves bill decisions for existing and unspecified submission types", () => {
    for (const type of ["HR", "HC", undefined, null] as const) {
      expect(getDecisionLabel("enacted", type)).toBe("可決");
      expect(getDecisionLabel("rejected", type)).toBe("否決");
    }
  });
});
