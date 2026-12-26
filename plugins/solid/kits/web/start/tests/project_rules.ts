/** This project's settings for the checks; updates never touch this file. */

/** Accepted exceptions, each with its decision row in PLAN.md: { 'styles app/components/Map.vue': 'D07: why' }. Rules: styles, calls, cleanup. */
export const accepted: Record<string, string> = {}

/** Other addresses the pages may ask without a click, e.g. the project's own server. Each needs a decision row. */
export const allowedHosts: string[] = []
