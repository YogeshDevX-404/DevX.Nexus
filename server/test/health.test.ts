import request from "supertest";
import { describe, expect, it } from "vitest";
import { createApp } from "../src/app.js";

process.env.NODE_ENV = "test";

describe("API foundation", () => {
  it("returns service health", async () => {
    const response = await request(createApp()).get("/api/v1/health");

    expect(response.status).toBe(200);
    expect(response.body).toEqual({ status: "ok", service: "devx-nexus-api" });
  });

  it("returns the structured 404 shape", async () => {
    const response = await request(createApp()).get("/api/v1/missing");

    expect(response.status).toBe(404);
    expect(response.body.error.code).toBe("NOT_FOUND");
  });
});
