import cors from "cors";
import express from "express";
import helmet from "helmet";
import { env } from "./config/env.js";

export function createApp() {
  const app = express();

  app.disable("x-powered-by");
  app.use(helmet());
  app.use(cors({ origin: env.CORS_ORIGIN, credentials: true }));
  app.use(express.json({ limit: "1mb" }));

  app.get("/api/v1/health", (_request, response) => {
    response.status(200).json({ status: "ok", service: "devx-nexus-api" });
  });

  app.use((_request, response) => {
    response.status(404).json({
      error: {
        code: "NOT_FOUND",
        message: "Route not found",
        fields: {},
      },
    });
  });

  app.use(
    (
      error: unknown,
      _request: express.Request,
      response: express.Response,
      _next: express.NextFunction,
    ) => {
      const isOperational = error instanceof Error;
      response.status(500).json({
        error: {
          code: "INTERNAL_ERROR",
          message: isOperational
            ? "An unexpected error occurred"
            : "An unexpected error occurred",
          fields: {},
        },
      });
    },
  );

  return app;
}
