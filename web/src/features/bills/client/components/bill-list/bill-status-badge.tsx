import { Badge } from "@/components/ui/badge";
import type { BillStatusEnum, HouseEnum } from "../../../shared/types";
import {
  getCardStatusLabel,
  getStatusVariant,
} from "../../../shared/utils/bill-status";

interface BillStatusBadgeProps {
  status: BillStatusEnum;
  originatingHouse?: HouseEnum;
  className?: string;
}

export function BillStatusBadge({
  status,
  originatingHouse,
  className,
}: BillStatusBadgeProps) {
  return (
    <Badge variant={getStatusVariant(status)} className={className}>
      {getCardStatusLabel(status, originatingHouse)}
    </Badge>
  );
}
