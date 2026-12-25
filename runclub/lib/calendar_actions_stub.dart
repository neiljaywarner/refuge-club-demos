/// Non-web fallback for opening an external calendar URL.
bool openExternalUrl(String url) => false;

/// Non-web fallback for triggering a client-side `.ics` download.
bool downloadIcsFile({required String filename, required String icsContent}) =>
    false;
