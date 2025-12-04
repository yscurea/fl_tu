<template>
  <div class="slidev-layout section">
    <div class="title">
      <slot name="title" />
    </div>
    <div class="divider" />
    <div class="content content-split">
      <div class="col left">
        <slot name="left"/>
      </div>
      <div class="col right">
        <slot name="right"/>
      </div>
    </div>
  </div>
</template>

<style>
/* Section slide layout: clean, readable, and slide-like */
.slidev-layout.section {
  height: 100%;
  padding: 1.0em;
  box-sizing: border-box;
  background: transparent; /* remove decorative backgrounds */
}

.slidev-layout.section .title {
  display: flex;
  align-items: flex-end;
  margin: 0; /* ensure no extra space around title container */
  padding: 0; /* ensure no extra space inside title container */
}
.slidev-layout.section .divider {
  border: 0;
  border-top: 2px solid rgba(0,0,0,0.5);
  margin: 0;
}

.slidev-layout.section .title :where(h1, h2, h3) {
  margin: 0;
  padding: 0; /* remove any inner spacing on headings */
  font-weight: 800;
  letter-spacing: -0.02em;
  line-height: 1.1;
  color: #111827; /* neutral-900 */
  text-shadow: none; /* remove unnecessary shadow */
}

.slidev-layout.section .title :where(h1) { font-size: 2.4rem; }
.slidev-layout.section .title :where(h2) { font-size: 2rem; }
.slidev-layout.section .title :where(h3) { font-size: 1.7rem; }

.slidev-layout.section .content {
  font-size: 1rem;
  line-height: 1.6;
  margin: 0;
  padding: 0;
}

/* Two-column split layout */
.slidev-layout.section .content-split {
  display: flex;
  gap: 1rem;
}
.slidev-layout.section .content-split .col {
  flex: 1 1 0;
  min-width: 0; /* allow content to shrink properly */
}
.slidev-layout.section .content-split .left {}
.slidev-layout.section .content-split .right {}

/* Responsive: stack on small screens */
@media (max-width: 900px) {
  .slidev-layout.section .content-split {
    flex-direction: column;
  }
}

/* Code blocks pop slightly */
.slidev-layout.section .content pre,
.slidev-layout.section .content code {
  background: rgba(17,24,39,0.05);
  border: 1px solid rgba(17,24,39,0.08);
  border-radius: 8px;
}

.slidev-layout.section .content pre {
  overflow: auto;
}

.slidev-layout.section .content .card {
  background: rgba(255,255,255,0.85);
  border: 1px solid rgba(0,0,0,0.06);
  box-shadow: none; /* remove extra animation-like shadow */
  border-radius: 12px;
  padding: 0; /* remove card padding */
}

/* Dark theme overrides */
.dark .slidev-layout.section {
  background: transparent;
}

.dark .slidev-layout.section .title {
}
.dark .slidev-layout.section .divider {
  border-top-color: rgba(255,255,255,0.5);
}

.dark .slidev-layout.section .title :where(h1, h2, h3) {
  color: #f3f4f6; /* neutral-100 */
}

.dark .slidev-layout.section .content {
  color: #e5e7eb; /* neutral-200 */
}

.dark .slidev-layout.section .content pre,
.dark .slidev-layout.section .content code {
  background: rgba(255,255,255,0.06);
  border: 1px solid rgba(255,255,255,0.12);
}

.dark .slidev-layout.section .content .card {
  background: rgba(31,41,55,0.6); /* slate-800 with transparency */
  border: 1px solid rgba(255,255,255,0.12);
}
</style>