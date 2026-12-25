import { defineConfig } from "astro/config";

import cloudflare from "@astrojs/cloudflare";

export default defineConfig({
  site: "https://chromaticly.app",

  build: {
    format: "file"
  },

  adapter: cloudflare()
});