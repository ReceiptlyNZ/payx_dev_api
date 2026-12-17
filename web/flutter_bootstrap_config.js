// Flutter Web Configuration for modern initialization
// This approach avoids the deprecated window.flutterConfiguration completely

// This script will be replaced by Flutter's bootstrap during build
// For now, we provide a minimal configuration that works with the modern approach

// Modern Flutter initialization using the new loader API
window.addEventListener('load', function () {
    console.log('Initializing Flutter with modern bootstrap...');

    // The _flutter.loader will be available after flutter_bootstrap.js loads
    if (window._flutter && window._flutter.loader) {
        // Use the modern loader approach
        window._flutter.loader.loadEntrypoint({
            serviceWorker: {
                serviceWorkerVersion: null,
            },
            onEntrypointLoaded: function (engineInitializer) {
                console.log('Flutter entrypoint loaded, initializing engine...');

                // Initialize the Flutter engine using the modern API
                engineInitializer.initializeEngine().then(function (appRunner) {
                    console.log('Flutter engine initialized successfully');

                    // Run the Flutter app
                    appRunner.runApp().then(function () {
                        console.log('Flutter app started successfully');

                        // Notify that Flutter is ready
                        window.dispatchEvent(new Event('flutter-first-frame'));
                    });
                }).catch(function (error) {
                    console.error('Flutter engine initialization failed:', error);
                    window.dispatchEvent(new CustomEvent('flutter-initialization-error', {
                        detail: error
                    }));
                });
            }
        });
    } else {
        console.warn('Flutter loader not available, waiting...');
        // If loader isn't ready yet, try again after a short delay
        setTimeout(function () {
            window.dispatchEvent(new Event('load'));
        }, 100);
    }
});

// Handle initialization errors
window.addEventListener('flutter-initialization-error', function (event) {
    console.error('Flutter initialization error:', event.detail);

    // Show error state in loading screen
    const errorContainer = document.getElementById('error-container');
    if (errorContainer) {
        errorContainer.style.display = 'block';
    }

    const spinner = document.querySelector('.spinner');
    if (spinner) {
        spinner.style.display = 'none';
    }

    const progressBar = document.querySelector('.progress-bar');
    if (progressBar) {
        progressBar.style.display = 'none';
    }

    const loadingText = document.querySelector('.loading-text');
    if (loadingText) {
        loadingText.textContent = 'Failed to load PayX Portal';
    }
});

// Handle direct navigation for SPA routing
if (window.location.pathname !== '/') {
    console.log('Direct navigation detected:', window.location.pathname);
    // Store the intended route for Flutter to handle
    window.sessionStorage.setItem('intended_route', window.location.pathname);
}
