#import <AppKit/AppKit.h>

static BOOL isProxyURL(NSString *value) {
    NSURLComponents *url = [NSURLComponents componentsWithString:value];
    NSString *scheme = url.scheme.lowercaseString;
    return url.URL != nil &&
           ([scheme isEqualToString:@"http"] || [scheme isEqualToString:@"https"]) &&
           url.host.length > 0 && url.port.integerValue > 0 && url.port.integerValue <= 65535 &&
           url.user == nil && url.password == nil && url.query == nil && url.fragment == nil &&
           (url.path.length == 0 || [url.path isEqualToString:@"/"]);
}

int main(int argc, const char *argv[]) {
    @autoreleasepool {
        if (argc < 2 || argc > 3) {
            fprintf(stderr, "Usage: %s PROXY_URL [CHATGPT_APP_PATH]\n", argv[0]);
            return 2;
        }
        NSString *proxy = [NSString stringWithUTF8String:argv[1]];
        if (proxy == nil || !isProxyURL(proxy)) {
            fputs("Provide an HTTP(S) proxy URL with a port and without credentials.\n", stderr);
            return 2;
        }

        NSString *appPath = argc == 3 ? [NSString stringWithUTF8String:argv[2]] : @"/Applications/ChatGPT.app";
        NSBundle *app = appPath ? [NSBundle bundleWithPath:appPath] : nil;
        if (app.bundleIdentifier.length == 0 || !app.executableURL) {
            fputs("The ChatGPT application was not found. Pass its .app path as the second argument.\n", stderr);
            return 2;
        }
        if ([NSRunningApplication runningApplicationsWithBundleIdentifier:app.bundleIdentifier].count > 0) {
            fputs("Quit ChatGPT before launching it with a different proxy.\n", stderr);
            return 1;
        }

        NSTask *task = [[NSTask alloc] init];
        task.executableURL = [NSURL fileURLWithPath:@"/usr/bin/open"];
        task.arguments = @[
            @"-a", appPath,
            @"--env", [@"HTTP_PROXY=" stringByAppendingString:proxy],
            @"--env", [@"HTTPS_PROXY=" stringByAppendingString:proxy],
            @"--env", [@"http_proxy=" stringByAppendingString:proxy],
            @"--env", [@"https_proxy=" stringByAppendingString:proxy],
            @"--env", @"NODE_USE_ENV_PROXY=1",
            @"--env", @"NO_PROXY=localhost,127.0.0.1,::1",
            @"--env", @"no_proxy=localhost,127.0.0.1,::1",
            @"--args", [@"--proxy-server=" stringByAppendingString:proxy]
        ];
        if (![task launchAndReturnError:NULL]) {
            fputs("Could not start the macOS application launcher.\n", stderr);
            return 1;
        }
        [task waitUntilExit];
        return task.terminationStatus;
    }
}
