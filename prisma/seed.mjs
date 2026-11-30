import { spawn } from "node:child_process";
import { validateSeedEnvironment } from "./seed-safety.mjs";

validateSeedEnvironment();

const child = spawn(
  "npx",
  ["prisma", "db", "execute", "--file", "prisma/seed.sql"],
  { stdio: "inherit", shell: process.platform === "win32" },
);
child.on("error", (error) => {
  console.error(error);
  process.exitCode = 1;
});
child.on("exit", (code) => {
  process.exitCode = code ?? 1;
});
