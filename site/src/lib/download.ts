/**
 * Download handling.
 *
 * Google Drive cannot do this. For anything above a few megabytes it serves an
 * HTML virus-scan interstitial instead of the file, so the browser navigates to
 * a page rather than starting a download — and the URL is not stable.
 *
 * GitHub Releases is the right host for an open-source desktop app: the asset
 * URL responds with `Content-Disposition: attachment`, which makes the browser
 * begin downloading immediately with no interstitial and no navigation. It is
 * free, has no bandwidth cap, and counts downloads for you.
 */

export const REPO = 'YOUR_USERNAME/keysense';
export const VERSION = '1.0.0';
export const ASSET = `KeySense-${VERSION}-setup.exe`;

/** Direct asset URL — starts the download rather than opening a page. */
export const DOWNLOAD_URL = `https://github.com/${REPO}/releases/download/v${VERSION}/${ASSET}`;

export const REPO_URL = `https://github.com/${REPO}`;
export const RELEASES_URL = `https://github.com/${REPO}/releases`;
export const ISSUES_URL = `https://github.com/${REPO}/issues`;

export const SIZE_MB = 11.5;
export const SHA256 =
  'CD40FE0C5059FA1F3ACCB941DA279816E818C3F8ACAEBC8EC3C7B3348336E194';

/**
 * Starts the download without leaving the page.
 *
 * A plain <a href> would work, but doing it programmatically lets the button
 * confirm that something happened — on a slow connection the browser gives no
 * feedback for a second or two, and a button that appears to do nothing gets
 * clicked repeatedly.
 */
export function startDownload(): void {
  const a = document.createElement('a');
  a.href = DOWNLOAD_URL;
  // Hints the filename and keeps the browser from navigating. Cross-origin
  // downloads ignore the value, but Content-Disposition already supplies it.
  a.download = ASSET;
  a.rel = 'noopener';
  document.body.appendChild(a);
  a.click();
  document.body.removeChild(a);
}

/**
 * Best-effort platform check.
 *
 * Used to warn rather than to block: userAgent sniffing is unreliable, so
 * someone on an unrecognised platform still gets a working button.
 */
export function isWindows(): boolean {
  if (typeof navigator === 'undefined') return true;
  const ua = navigator.userAgent;
  return /Windows|Win32|Win64|WOW64/i.test(ua);
}
