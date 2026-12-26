<script setup lang="ts">
const route = useRoute()
useHead({ link: [{ rel: 'canonical', href: () => site.url + route.path }] })
</script>

<template>
  <div class="site">
    <NuxtLayout>
      <NuxtPage />
    </NuxtLayout>
  </div>
</template>
