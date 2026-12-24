function fit(window) {
    const screen = window.output.geometry;
    const current = window.frameGeometry;
    const width = Math.min(current.width, screen.width);
    const height = Math.min(current.height, screen.height);
    const x = Math.max(screen.x, Math.min(current.x, screen.x + screen.width - width));
    const y = Math.max(screen.y, Math.min(current.y, screen.y + screen.height - height));
    if (current.x !== x || current.y !== y || current.width !== width || current.height !== height) {
        window.frameGeometry = { x, y, width, height };
    }
}

function report(event) {
    callDBus("org.kde.plasma.keyboard", "/SteamKeyboard", "org.kde.plasma.keyboard.Steam", event);
}

function watch(window) {
    // Steam translates the keyboard's title.
    if (window.resourceClass === "steam" && window.utility) {
        fit(window);
        window.frameGeometryChanged.connect(() => fit(window));
        window.closed.connect(() => report("windowClosed"));
        report("windowOpened");
    }
}

workspace.windowList().forEach(watch);
workspace.windowAdded.connect(watch);
