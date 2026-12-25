import { defineConfig } from "astro/config";
import cloudflare from "@astrojs/cloudflare";

export default defineConfig({
  site: "https://chromaticly.com",
  build: {
    format: "file"
  },
  i18n: {
    defaultLocale: "en",
    locales: ["en", "fr", "de", "es", "ja"],
    routing: {
      prefixDefaultLocale: false
    }
  },
  adapter: cloudflare()
});
