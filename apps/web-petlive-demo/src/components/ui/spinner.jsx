import { Loader2Icon } from "lucide-react";
import { cn } from "@/lib/utils";

export function Spinner(
  {
    className,
    ...props
  }
) {
  return (
    <Loader2Icon
      aria-hidden="true"
      className={cn("animate-spin", className)}
      {...props} />
  );
}
