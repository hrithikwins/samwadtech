import * as React from "react";
import type { ColumnMeta } from "@/lib/schema-meta";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { Textarea } from "@/components/ui/textarea";

interface RecordFormFieldsProps {
  fields: ColumnMeta[];
  formState: Record<string, string>;
  onChange: (name: string, value: string) => void;
}

export function RecordFormFields({
  fields,
  formState,
  onChange,
}: RecordFormFieldsProps) {
  return (
    <div className="grid grid-cols-1 sm:grid-cols-2 gap-3.5">
      {fields.map((col) => {
        const isLong = col.dataType === "text" || col.dataType.includes("json");
        return (
          <div
            key={col.name}
            className={isLong ? "sm:col-span-2 space-y-1" : "space-y-1"}
          >
            <Label htmlFor={col.name}>
              {col.name} {!col.isNullable && !col.hasDefault ? "*" : ""}
            </Label>
            {isLong ? (
              <Textarea
                id={col.name}
                value={formState[col.name] ?? ""}
                onChange={(e) => onChange(col.name, e.target.value)}
                placeholder={col.dataType}
              />
            ) : (
              <Input
                id={col.name}
                value={formState[col.name] ?? ""}
                onChange={(e) => onChange(col.name, e.target.value)}
                placeholder={col.hasDefault ? "Auto / Default" : col.dataType}
              />
            )}
          </div>
        );
      })}
    </div>
  );
}
