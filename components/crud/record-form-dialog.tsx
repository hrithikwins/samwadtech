"use client";

import React, { useEffect, useState } from "react";
import { ArrowLeft, ArrowRight, Save } from "lucide-react";
import type { ColumnMeta } from "@/lib/schema-meta";
import { Button } from "@/components/ui/button";
import { Dialog, DialogContent, DialogTitle } from "@/components/ui/dialog";
import { Stepper, type StepItem } from "@/components/ui/stepper";
import {
  buildPayload,
  getEditableColumns,
  splitColumnsIntoSteps,
} from "./multi-step-form-helpers";
import { RecordFormFields } from "./record-form-fields";
import { RecordFormReview } from "./record-form-review";

interface RecordFormDialogProps {
  open: boolean;
  onOpenChange: (open: boolean) => void;
  columns: ColumnMeta[];
  initialData: Record<string, unknown> | null;
  onSubmit: (values: Record<string, unknown>) => Promise<void>;
}

export function RecordFormDialog({
  open,
  onOpenChange,
  columns,
  initialData,
  onSubmit,
}: RecordFormDialogProps) {
  const [formState, setFormState] = useState<Record<string, string>>({});
  const [currentStep, setCurrentStep] = useState(1);
  const [saving, setSaving] = useState(false);
  const [error, setError] = useState<string | null>(null);

  const editableCols = getEditableColumns(columns);
  const { step1, step2 } = splitColumnsIntoSteps(columns);
  const hasStep2 = step2.length > 0;
  const reviewStepId = hasStep2 ? 3 : 2;

  const steps: StepItem[] = [
    { id: 1, label: "Core Fields" },
    ...(hasStep2 ? [{ id: 2, label: "Attributes" }] : []),
    { id: reviewStepId, label: "Review & Commit" },
  ];

  useEffect(() => {
    const next: Record<string, string> = {};
    for (const col of editableCols) {
      const raw = initialData?.[col.name];
      if (raw === undefined || raw === null) next[col.name] = "";
      else if (typeof raw === "object") next[col.name] = JSON.stringify(raw, null, 2);
      else next[col.name] = String(raw);
    }
    setFormState(next);
    setCurrentStep(1);
    setError(null);
  }, [initialData, open]);

  const activeFields =
    currentStep === 1 ? step1 : currentStep === 2 && hasStep2 ? step2 : [];

  const handleNext = () => {
    for (const col of activeFields) {
      if (!col.isNullable && !col.hasDefault && !formState[col.name]?.trim()) {
        setError(`Please provide a value for required field: ${col.name}`);
        return;
      }
    }
    setError(null);
    setCurrentStep((s) => Math.min(s + 1, reviewStepId));
  };

  const handleSave = async () => {
    setSaving(true);
    setError(null);
    try {
      const payload = buildPayload(editableCols, formState);
      await onSubmit(payload);
      onOpenChange(false);
    } catch (err) {
      setError(err instanceof Error ? err.message : "Failed to save record");
    } finally {
      setSaving(false);
    }
  };

  return (
    <Dialog open={open} onOpenChange={onOpenChange}>
      <DialogContent className="max-w-xl">
        <DialogTitle className="mb-2">
          {initialData ? "Update Ledger Record" : "New Record Onboarding"}
        </DialogTitle>
        <Stepper steps={steps} currentStep={currentStep} />
        {error && (
          <div className="mb-4 rounded-xl border border-destructive/30 bg-destructive/10 px-4 py-2 font-mono text-xs text-destructive">
            {error}
          </div>
        )}
        <div className="space-y-4 min-h-[200px]">
          {currentStep < reviewStepId ? (
            <RecordFormFields
              fields={activeFields}
              formState={formState}
              onChange={(name, val) => setFormState((p) => ({ ...p, [name]: val }))}
            />
          ) : (
            <RecordFormReview columns={editableCols} formState={formState} />
          )}
        </div>
        <div className="flex items-center justify-between border-t border-[#EFE9DC] pt-4 mt-4">
          <Button
            type="button"
            variant="outline"
            disabled={currentStep === 1}
            onClick={() => setCurrentStep((s) => Math.max(s - 1, 1))}
          >
            <ArrowLeft className="w-3.5 h-3.5" /> Previous
          </Button>
          {currentStep < reviewStepId ? (
            <Button type="button" variant="gold" onClick={handleNext}>
              Next Step <ArrowRight className="w-3.5 h-3.5" />
            </Button>
          ) : (
            <Button type="button" variant="gold" disabled={saving} onClick={handleSave}>
              <Save className="w-3.5 h-3.5" /> {saving ? "Committing..." : "Confirm & Commit"}
            </Button>
          )}
        </div>
      </DialogContent>
    </Dialog>
  );
}
