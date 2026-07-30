/**
 * Form submission persistence
 */
import { mkdirSync, writeFileSync } from "node:fs";
import path from "node:path";
import z from "zod";
import { config } from "../config/config.ts";

const FormResults = z.record(
  z.string(),
  z.union([z.string(), z.number(), z.array(z.string())])
);

export const FormSubmissionRequest = z.object({
  userId: z.string(),
  sessionId: z.string(),
  formType: z.enum(["pregame", "postgame"]),
  data: FormResults,
});

export type FormSubmissionRequest = z.infer<typeof FormSubmissionRequest>;

export function submitForm(dto: FormSubmissionRequest) {
  mkdirSync(config.logDir, { recursive: true });
  const filePath = path.join(
    config.logDir,
    `${
      dto.userId.length > 0 ? dto.userId : "undefined"
    }-${dto.sessionId.replaceAll(":", "-")}-${dto.formType}-form.json`
  );

  writeFileSync(
    filePath,
    JSON.stringify({ timestamp: new Date().toISOString(), ...dto.data })
  );
}
