const wordInput = document.getElementById('word-input');
const addBtn = document.getElementById('add-btn');
const blockList = document.getElementById('block-list');

let blockedWords = [];

// Load saved words
chrome.storage.sync.get(['blockedWords'], (result) => {
    blockedWords = result.blockedWords || [];
    renderList();
});

// Add word
addBtn.addEventListener('click', () => {
    const word = wordInput.value.trim();
    if (word && !blockedWords.includes(word)) {
        blockedWords.push(word);
        saveWords();
        wordInput.value = '';
    }
});

// Allow Enter key to add word
wordInput.addEventListener('keypress', (e) => {
    if (e.key === 'Enter') {
        addBtn.click();
    }
});

function saveWords() {
    chrome.storage.sync.set({ blockedWords }, () => {
        renderList();
    });
}

function renderList() {
    blockList.innerHTML = '';
    blockedWords.sort().forEach(word => {
        const li = document.createElement('li');
        li.innerHTML = `
            <span>${word}</span>
            <button class="remove-btn" data-word="${word}">&times;</button>
        `;
        blockList.appendChild(li);
    });

    // Add remove listeners
    document.querySelectorAll('.remove-btn').forEach(btn => {
        btn.addEventListener('click', (e) => {
            const wordToRemove = e.target.getAttribute('data-word');
            blockedWords = blockedWords.filter(w => w !== wordToRemove);
            saveWords();
        });
    });
}
