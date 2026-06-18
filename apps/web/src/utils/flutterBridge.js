export function postFlutterBridgeEvent(type, payload = {}) {
    const channel = window?.NutriPawBridge;
    if (!channel?.postMessage) {
        return false;
    }

    try {
        channel.postMessage(JSON.stringify({
            type,
            payload,
            timestamp: new Date().toISOString(),
        }));
        return true;
    } catch (error) {
        console.warn('[FlutterBridge] postMessage failed', error);
        return false;
    }
}
