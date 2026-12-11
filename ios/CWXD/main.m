#import <UIKit/UIKit.h>
#import <WebKit/WebKit.h>

@interface AppDelegate : UIResponder <UIApplicationDelegate>
@property (nonatomic, strong) UIWindow *window;
@property (nonatomic, strong) WKWebView *web;
@end

@implementation AppDelegate

- (BOOL)application:(UIApplication *)application
    didFinishLaunchingWithOptions:(NSDictionary *)launchOptions {

    self.window = [[UIWindow alloc] initWithFrame:[UIScreen mainScreen].bounds];
    self.window.backgroundColor = [UIColor blackColor];

    WKWebViewConfiguration *cfg = [[WKWebViewConfiguration alloc] init];
    cfg.allowsInlineMediaPlayback = YES;
    cfg.suppressesIncrementalRendering = NO;
    if (@available(iOS 10.0, *)) {
        cfg.mediaTypesRequiringUserActionForPlayback = WKAudiovisualMediaTypeNone;
    }

    WKWebView *wv = [[WKWebView alloc] initWithFrame:self.window.bounds configuration:cfg];
    wv.backgroundColor = [UIColor blackColor];
    wv.opaque = NO;
    wv.scrollView.scrollEnabled = NO;
    wv.scrollView.bounces = NO;
    wv.scrollView.maximumZoomScale = 1.0;
    wv.scrollView.minimumZoomScale = 1.0;
    wv.scrollView.contentInsetAdjustmentBehavior = UIScrollViewContentInsetAdjustmentNever;
    wv.allowsBackForwardNavigationGestures = NO;
    wv.allowsLinkPreview = NO;

    NSBundle *b = [NSBundle mainBundle];
    NSString *dir = [b pathForResource:@"Game" ofType:nil];
    NSString *path = dir ? [dir stringByAppendingPathComponent:@"index.html"]
                         : [b pathForResource:@"index" ofType:@"html"];
    if (path) {
        NSURL *u = [NSURL fileURLWithPath:path];
        [wv loadFileURL:u
            allowingReadAccessToURL:dir ? [NSURL fileURLWithPath:dir]
                                        : [u URLByDeletingLastPathComponent]];
    }
    self.web = wv;

    UIViewController *vc = [[UIViewController alloc] init];
    vc.view = wv;
    self.window.rootViewController = vc;
    [self.window makeKeyAndVisible];

    application.idleTimerDisabled = YES;
    return YES;
}

- (void)applicationDidBecomeActive:(UIApplication *)application { application.idleTimerDisabled = YES; }

@end

int main(int argc, char *argv[]) {
    @autoreleasepool {
        return UIApplicationMain(argc, argv, nil, @"AppDelegate");
    }
}