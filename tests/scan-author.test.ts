import { describe, expect, it, vi } from "vitest";
import { createScan } from "../src/handlers/scan";

describe("createScan", () => {
  it("records the authenticated user's id as author and ignores the client's", async () => {
    const insert = vi.fn().mockResolvedValue({ error: null });
    const res: any = {
      locals: { user: { id: "user-uuid", email: "a@test.dev" }, db: { from: () => ({ insert }) } },
      status: vi.fn().mockReturnThis(),
      json: vi.fn(),
    };
    const req: any = {
      body: { id: 42, author: "someone-else", project_id: "11111111-1111-4111-8111-111111111111" },
    };

    await createScan(req, res);

    expect(insert).toHaveBeenCalledWith(expect.objectContaining({ author: "user-uuid", id: 42 }));
    expect(res.status).toHaveBeenCalledWith(201);
  });
});
