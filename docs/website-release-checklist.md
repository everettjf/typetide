# Website release checks

macOS and Windows share release tags but may upload their assets at different times.
The newest release is not necessarily a download source for both platforms.

Before updating `docs/index.html`:

1. Read the public, non-draft, non-prerelease GitHub releases and find the newest
   uploaded DMG and Windows installer separately. Verify their asset URLs.
2. Update both pairs of download buttons and the platform-version line together.
   Keep the all-releases link available for portable ZIPs and older versions.
3. Verify that the Homebrew cask points to an existing Mac asset and matching hash.
4. Base feature claims on the relevant released build. Built-in translation requires a one-time model download and Faithful style.
   Apple Silicon Macs use MLX (about 2.22 GB, resumable downloads); Windows
   packages include a CPU + Vulkan inference runtime and use GGUF weights (about 2.49 GB).
   Intel Macs use Ollama or an API. Keep optional Ollama/API choices visible.
   Describe documented compatibility issues next to the affected download.
5. Keep English and Chinese READMEs, introduction pages, and the AtomSprout catalog
   aligned. Use the lowercase canonical URL `https://atomsprout.com/typetide/`.
6. Check desktop and narrow layouts, local image paths, download-link targets,
   and the live page after GitHub Pages reports a successful deployment.

The platform-specific links intentionally point to verified release assets rather
than the shared `releases/latest` endpoint. Update them as each platform ships.
