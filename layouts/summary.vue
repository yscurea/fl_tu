<template>
  <div class="slidev-layout summary">
    <div class="center-slot">
      <slot />
    </div>
  </div>
</template>

<style>
.slidev-layout.summary {
  height: 100%;
}

.slidev-layout.summary > .center-slot {
  display: flex;
  align-items: center;
  justify-content: center;
  width: 100%;
  height: 100%;
}

/* Minimal, clean center text */
.slidev-layout.summary > .center-slot > * {
  font-size: clamp(24px, 5vw, 30px);
  font-weight: 600;
  line-height: 1.3;
  letter-spacing: 0.01em;
  text-align: center;
  margin: 0;
  color: var(--slidev-theme-text, inherit);
  text-decoration-line: underline;
  text-decoration-thickness: 0.08em;
  text-underline-offset: 0.18em;
  text-decoration-color: currentColor;
}
</style>