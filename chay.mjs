import { createServer } from "node:http";
import { readFile } from "node:fs/promises";
import { extname, join, normalize } from "node:path";

const GOC = join(import.meta.dirname, "web");
const LOAI = { ".html": "text/html; charset=utf-8", ".js": "text/javascript; charset=utf-8", ".css": "text/css; charset=utf-8", ".json": "application/json", ".svg": "image/svg+xml", ".png": "image/png", ".jpg": "image/jpeg", ".webp": "image/webp", ".ico": "image/x-icon" };
const CONG = Number(process.env.PORT ?? 4173);

createServer(async (req, res) => {
  const duong = normalize(decodeURIComponent(new URL(req.url, "http://x").pathname)).replace(/^(\.\.[/\\])+/, "");
  for (const thu of [duong, duong + ".html", join(duong, "index.html")]) {
    try {
      const tep = join(GOC, thu);
      if (!tep.startsWith(GOC)) break;
      const du = await readFile(tep);
      res.writeHead(200, { "Content-Type": LOAI[extname(tep)] ?? "application/octet-stream" });
      return res.end(du);
    } catch {}
  }
  res.writeHead(404, { "Content-Type": "text/html; charset=utf-8" });
  res.end(await readFile(join(GOC, "404.html")).catch(() => "404"));
}).listen(CONG, () => console.log(`http://localhost:${CONG}`));
