chrome.action.onClicked.addListener((tab) => {
    chrome.tabs.sendMessage(tab.id, { action: "openSpotlight" });
});

chrome.runtime.onMessage.addListener((msg) => {
    if (msg.open) {
        chrome.tabs.create({ url: msg.open });
    }
});
