console.log("Content script actif dans :", window.location.href);

function extractUrl() {
    const el = document.querySelector(".media-container#bcg-img-url");
    if (!el) return null;

    const bg = getComputedStyle(el).backgroundImage;
    if (!bg || !bg.startsWith("url(")) return null;

    let url = bg.slice(5, -2);
    if (url.startsWith("/th?id=")) {
        url = "https://www.bing.com" + url;
    }
    return url;
}

function getSpotlightImage(callback) {
    let tries = 0;

    function check() {
        const url = extractUrl();
        if (url) return callback(url);

        tries++;
        if (tries < 20) {
            setTimeout(check, 150);
        } else {
            console.log("Impossible de trouver l'image Spotlight.");
        }
    }

    check();
}

chrome.runtime.onMessage.addListener((msg) => {
    if (msg.action === "openSpotlight") {
        getSpotlightImage((url) => {
            chrome.runtime.sendMessage({ open: url });
        });
    }
});
