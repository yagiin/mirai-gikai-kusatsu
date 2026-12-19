import type { Database } from "@mirai-gikai/supabase";

type SubmissionType = Database["public"]["Enums"]["house_enum"];
export const SUBMISSION_LABELS: Record<SubmissionType, string> = {
  HR: "市長提出",
  HC: "議員提出",
  PETITION: "請願（市民等から提出）",
};

export function getDecisionLabel(
  status: "enacted" | "rejected",
  submissionType?: SubmissionType | null
): string {
  if (submissionType === "PETITION") {
    return status === "enacted" ? "採択" : "不採択";
  }
  return status === "enacted" ? "可決" : "否決";
}
