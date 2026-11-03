// A web link opened from Slack lands in a NORMAL window of this (Slack-only) profile: hand it to the main
// Chromium through the native host, then drop the tab. App windows (Slack itself) and popups (SSO) are untouched.
const HOST = 'com.lmas.slack_link_router';
const done = new Set();
async function route(tab, url) {
  if (!url || !/^https?:/.test(url) || done.has(tab.id)) return;
  let win;
  try { win = await chrome.windows.get(tab.windowId); } catch { return; }
  if (win.type !== 'normal') return;
  done.add(tab.id);
  chrome.runtime.sendNativeMessage(HOST, { url }, () => void chrome.runtime.lastError);
  chrome.tabs.remove(tab.id).catch(() => {});
}
chrome.tabs.onCreated.addListener((tab) => route(tab, tab.pendingUrl || tab.url));
chrome.tabs.onUpdated.addListener((id, info, tab) => route(tab, info.url || tab.pendingUrl));
chrome.tabs.onRemoved.addListener((id) => done.delete(id));
