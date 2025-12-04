<template>
  <div class="slidev-layout content">
    <div class="title">
      <slot name="title"></slot>
    </div>
    <div class="content">
      <slot name="content"/>
    </div>
  </div>
</template>

<style>
.slidev-layout.content {
  display: grid;
  grid-template-rows: auto 1fr;
  gap: 24px;
  height: 100%;
  padding: 48px 64px;
  box-sizing: border-box;
}

.slidev-layout.content .title {
  display: flex;
  align-items: center;
  justify-content: center;
  text-align: center;
  font-size: 3rem;
  font-weight: 700;
  line-height: 1.2;
}

.slidev-layout.content .content {
  display: flex;
  align-items: center;
  justify-content: center;
  text-align: left;
  font-size: 1.25rem;
  line-height: 1.6;
}

/* Optional: constrain to a slide-like stage */
.slidev-layout.content {
  max-width: 1280px;
  margin: 0 auto;
}
</style>