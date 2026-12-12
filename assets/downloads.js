(function () {
    'use strict';

    async function updateDownloadCount() {
        var el = document.getElementById('download-count');
        if (!el) return;

        try {
            var response = await fetch('/api/downloads', { cache: 'no-store' });
            if (!response.ok) {
                throw new Error('API unavailable');
            }

            var data = await response.json();
            if (typeof data.total_downloads !== 'number' || !Number.isFinite(data.total_downloads)) {
                throw new Error('Invalid download count');
            }

            var locale = (document.documentElement.lang || '').toLowerCase().indexOf('tr') === 0 ? 'tr-TR' : 'en-US';
            el.textContent = data.total_downloads.toLocaleString(locale);
        } catch (error) {
            el.textContent = '\u2014';
        }
    }

    if (document.readyState === 'loading') {
        document.addEventListener('DOMContentLoaded', updateDownloadCount, { once: true });
    } else {
        updateDownloadCount();
    }
})();
