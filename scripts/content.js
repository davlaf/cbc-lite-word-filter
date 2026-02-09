// Selector constants based on research
const ARTICLE_SELECTOR = 'li[class*="__article"]';
const TITLE_SELECTOR = 'a[class*="__title"]';

let blockedWords = [];

// Initialize
chrome.storage.sync.get(['blockedWords'], (result) => {
    blockedWords = result.blockedWords || [];
    filterArticles();
});

// Listen for storage changes
chrome.storage.onChanged.addListener((changes, area) => {
    if (area === 'sync' && changes.blockedWords) {
        blockedWords = changes.blockedWords.newValue || [];
        filterArticles();
    }
});

function filterArticles() {
    console.log('Filtering articles with words:', blockedWords);
    const articles = document.querySelectorAll(ARTICLE_SELECTOR);
    articles.forEach(article => {
        const titleElement = article.querySelector(TITLE_SELECTOR);
        if (titleElement) {
            const titleText = titleElement.innerText.toLowerCase();
            const shouldBlock = blockedWords.some(word => titleText.includes(word.toLowerCase()));
            
            if (shouldBlock) {
                article.style.display = 'none';
            } else {
                article.style.display = '';
            }
        }
    });
}

// Observe for new articles
const observer = new MutationObserver((mutations) => {
    filterArticles();
});

observer.observe(document.body, {
    childList: true,
    subtree: true
});
