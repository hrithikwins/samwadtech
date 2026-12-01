import * as React from "react";
import { Check } from "lucide-react";
import { cn } from "@/lib/utils";

export interface StepItem {
  id: number;
  label: string;
  description?: string;
}

interface StepperProps {
  steps: StepItem[];
  currentStep: number;
  className?: string;
  onStepClick?: (stepId: number) => void;
}

export function Stepper({ steps, currentStep, className, onStepClick }: StepperProps) {
  return (
    <nav aria-label="Onboarding Progress" className={cn("w-full", className)}>
      <ol className="flex items-center justify-between gap-1 sm:gap-2">
        {steps.map((step, idx) => {
          const isCompleted = currentStep > step.id;
          const isCurrent = currentStep === step.id;
          const isClickable = isCompleted && onStepClick;

          const content = (
            <div className="flex items-center gap-1.5 sm:gap-2">
              <div
                className={cn(
                  "w-7 h-7 sm:w-8 sm:h-8 rounded-full flex items-center justify-center font-mono text-[11px] sm:text-xs font-bold transition-all shrink-0",
                  isCompleted && "bg-liberty-green text-white",
                  isCurrent && "bg-government-blue text-white ring-2 ring-[#D4AF37] ring-offset-1 shadow-sm",
                  !isCompleted && !isCurrent && "bg-cream border border-[#ebdcd9] text-charcoal/50"
                )}
                aria-current={isCurrent ? "step" : undefined}
              >
                {isCompleted ? <Check className="w-3.5 h-3.5" /> : step.id < 10 ? `0${step.id}` : `${step.id}`}
              </div>
              <div className="hidden lg:block text-left">
                <p
                  className={cn(
                    "font-mono text-[10px] uppercase tracking-wider font-bold leading-tight truncate max-w-[100px]",
                    isCurrent ? "text-government-blue" : isCompleted ? "text-charcoal/80" : "text-charcoal/50"
                  )}
                >
                  {step.label}
                </p>
                {step.description && (
                  <p className="font-mono text-[9px] text-[#5a4632]/70 leading-none truncate max-w-[100px]">
                    {step.description}
                  </p>
                )}
              </div>
            </div>
          );

          return (
            <li key={step.id} className="flex-1 flex items-center gap-1 sm:gap-2 min-w-0">
              {isClickable ? (
                <button
                  type="button"
                  onClick={() => onStepClick(step.id)}
                  className="flex items-center gap-1.5 sm:gap-2 text-left focus:outline-none focus-visible:ring-2 focus-visible:ring-government-blue rounded-lg p-0.5 hover:opacity-80 transition-opacity"
                  title={`Go back to step ${step.id}: ${step.label}`}
                >
                  {content}
                </button>
              ) : (
                <div className="flex items-center gap-1.5 sm:gap-2">{content}</div>
              )}
              {idx < steps.length - 1 && (
                <div
                  className={cn(
                    "flex-1 h-[2px] transition-colors min-w-[8px]",
                    isCompleted ? "bg-liberty-green" : "bg-[#ebdcd9]"
                  )}
                />
              )}
            </li>
          );
        })}
      </ol>
    </nav>
  );
}
