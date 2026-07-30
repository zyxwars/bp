/**
 * Express router for form submission endpoints
 */
import express from "express";
import {
  FormSubmissionRequest,
  submitForm,
} from "../handlers/formSubmission.ts";

export const formRouter = express.Router();

formRouter.post("/", (req, res) => {
  const reqDto = FormSubmissionRequest.parse(req.body);
  submitForm(reqDto);
  res.json({});
});
