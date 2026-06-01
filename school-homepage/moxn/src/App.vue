<template>
  <div id="app-root">
    <TopHeader />
    <MainNav />
    <main class="app-main">
      <router-view />
    </main>
    <PageFooter />
    <FloatLoginBtn />
  </div>
</template>

<script setup>
import TopHeader from '@/home/components/common/TopHeader.vue'
import MainNav from '@/home/components/main/MainNav.vue'
import PageFooter from '@/home/components/common/PageFooter.vue'
import FloatLoginBtn from '@/home/components/common/FloatLoginBtn.vue'
</script>

<style>
*,
*::before,
*::after {
  margin: 0;
  padding: 0;
  box-sizing: border-box;
}

body {
  font-family: 'Microsoft YaHei', 'PingFang SC', 'Helvetica Neue', sans-serif;
  background: #f5f5f5;
  color: #333;
  line-height: 1.6;
}

a {
  text-decoration: none;
  color: inherit;
}

ul {
  list-style: none;
}

.app-main {
  min-height: calc(100vh - 200px);
}
</style>
