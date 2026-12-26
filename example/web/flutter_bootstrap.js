{{flutter_js}}
{{flutter_build_config}}

// runApp can return before the first frame is ready.
window.addEventListener('flutter-first-frame', revealApp, { once: true });

_flutter.loader.load({
  config: {
    wasmAllowList: { webkit: true },
  },
  onEntrypointLoaded: async (engineInitializer) => {
    const appRunner = await engineInitializer.initializeEngine({
      hostElement: document.querySelector('#flutter-host'),
    });
    await appRunner.runApp();
  },
});

async function revealApp() {
  const splash = document.querySelector('#splash');
  const warmUp = window.warmUpMenu;
  delete window.warmUpMenu;
  if (!splash) return;

  const reduceMotion = matchMedia('(prefers-reduced-motion: reduce)').matches;
  if (warmUp && !document.hidden && !reduceMotion) {
    // Let Flutter paint the page before capturing a preview.
    await new Promise(requestAnimationFrame);
    try {
      await warmUp();
    } catch (error) {
      console.warn('Skipping menu warm-up', error);
    }
  }

  // Give the browser a clean frame after the preview returns to its tile.
  await new Promise(requestAnimationFrame);
  await new Promise(requestAnimationFrame);
  splash.classList.add('is-hidden');
  const animations = splash.getAnimations();
  await Promise.allSettled(animations.map(animation => animation.finished));
  splash.remove();
}
