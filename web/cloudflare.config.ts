import { defineConfig } from "cf/config";

export default defineConfig({
	worker: {
		name: "chromaticly",
		compatibilityDate: "2026-04-04",
		domains: ["chromaticly.com", "www.chromaticly.com"],
	},
});
