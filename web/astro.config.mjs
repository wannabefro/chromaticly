import { defineConfig } from "astro/config";

import cloudflare from "@astrojs/cloudflare";

export default defineConfig({
  site: "https://chromaticly.com",

  build: {
    format: "file"
  },

  adapter: cloudflare()
});