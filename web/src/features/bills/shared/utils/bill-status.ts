import { getDecisionLabel } from "@mirai-gikai/shared/bill-matter";
import type { BillStatusEnum, HouseEnum } from "../types";

/** カード用の簡略化されたステータスラベルを取得 */
export function getCardStatusLabel(
  status: BillStatusEnum,
  originatingHouse?: HouseEnum
): string {
  switch (status) {
    case "introduced":
    case "in_originating_house":
    case "in_receiving_house":
      return "審議中";
    case "enacted":
      return getDecisionLabel("enacted", originatingHouse);
    case "rejected":
      return getDecisionLabel("rejected", originatingHouse);
    default:
      return originatingHouse === "PETITION" ? "請願提出前" : "議案提出前";
  }
}

/** ステータスに対応するBadgeのvariantを取得 */
export function getStatusVariant(
  status: BillStatusEnum
): "light" | "default" | "dark" | "muted" {
  switch (status) {
    case "introduced":
    case "in_originating_house":
    case "in_receiving_house":
      return "light";
    case "enacted":
      return "default";
    case "rejected":
      return "dark";
    default:
      return "muted";
  }
}
