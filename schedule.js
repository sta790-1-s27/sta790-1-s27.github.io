const info = document.querySelector(".schedule-info");
if (info) {
  let pinned = false;
  const close = () => { pinned = false; info.open = false; };
  info.addEventListener("pointerenter", (event) => {
    if (event.pointerType === "mouse") info.open = true;
  });
  info.addEventListener("pointerleave", () => {
    if (!pinned && !info.matches(":focus-within")) info.open = false;
  });
  info.querySelector("summary").addEventListener("click", (event) => {
    event.preventDefault();
    pinned = !pinned;
    info.open = pinned;
  });
  info.addEventListener("keydown", (event) => {
    if (event.key === "Escape") close();
  });
  info.addEventListener("focusout", (event) => {
    if (!info.contains(event.relatedTarget)) close();
  });
  document.addEventListener("click", (event) => {
    if (!info.contains(event.target)) close();
  });
}
