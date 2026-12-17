/*
 * Light / dark theme toggle, adapted from the communs-ia website.
 *
 * Loaded in the head, so that the stored choice (localStorage "theme") applies
 * before the first paint. Without a stored choice, the system setting applies.
 * The toggle stays hidden when scripts do not run.
 */

const root = document.documentElement;

try {
  const stored = localStorage.getItem("theme");
  if (stored === "dark" || stored === "light") root.dataset.theme = stored;
} catch {
  /* storage unavailable: the system setting applies */
}

document.addEventListener("DOMContentLoaded", () => {
  const toggle = document.querySelector(".theme-toggle");
  const isDark = () =>
    root.dataset.theme
      ? root.dataset.theme === "dark"
      : matchMedia("(prefers-color-scheme: dark)").matches;

  toggle.setAttribute("aria-pressed", isDark());
  toggle.parentElement.hidden = false;

  toggle.addEventListener("click", () => {
    const theme = isDark() ? "light" : "dark";
    root.dataset.theme = theme;
    toggle.setAttribute("aria-pressed", theme === "dark");
    try {
      localStorage.setItem("theme", theme);
    } catch {
      /* storage unavailable: the choice holds for this page */
    }
  });
});
