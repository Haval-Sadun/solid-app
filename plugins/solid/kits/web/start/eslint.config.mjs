import withNuxt from './.nuxt/eslint.config.mjs'

export default withNuxt({ rules: { 'vue/no-v-html': 'error', 'vue/multi-word-component-names': 'off', 'no-console': 'error' } })
