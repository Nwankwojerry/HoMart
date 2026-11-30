import "dotenv/config";
import { defineConfig, env } from "prisma/config";

export default defineConfig({
  schema: "prisma/schema.prisma",
  migrations: {
    path: "prisma/migrations",
  },
  // Prisma Migrate must use Neon's direct (unpooled) connection.
  datasource: {
    url: env("DIRECT_URL"),
  },
});
