#import <UIKit/UIKit.h>
#import <WebKit/WebKit.h>
#include "UnityInterface.h"

// In-game payment window (owner 2026-12-05): iyzico's page opens inside the game, in a WKWebView laid over the
// framed area the Unity side draws. Frame values are fractions of the Unity view, measured from its top-left corner.
static WKWebView *m3InAppWeb;

extern "C" void _M3WebOpen(const char *url, float x, float y, float w, float h)
{
    NSString *address = [NSString stringWithUTF8String:url ? url : ""];
    dispatch_async(dispatch_get_main_queue(), ^{
        UIView *root = UnityGetGLViewController().view;
        if (m3InAppWeb) { [m3InAppWeb removeFromSuperview]; m3InAppWeb = nil; }
        CGRect b = root.bounds;
        WKWebViewConfiguration *config = [[WKWebViewConfiguration alloc] init];
        m3InAppWeb = [[WKWebView alloc] initWithFrame:CGRectMake(b.size.width * x, b.size.height * y, b.size.width * w, b.size.height * h) configuration:config];
        m3InAppWeb.backgroundColor = UIColor.whiteColor;
        [root addSubview:m3InAppWeb];
        NSURL *target = [NSURL URLWithString:address];
        if (target) [m3InAppWeb loadRequest:[NSURLRequest requestWithURL:target]];
    });
}

extern "C" void _M3WebClose()
{
    dispatch_async(dispatch_get_main_queue(), ^{
        if (m3InAppWeb) { [m3InAppWeb stopLoading]; [m3InAppWeb removeFromSuperview]; m3InAppWeb = nil; }
    });
}

// the page currently shown (Unity frees the returned copy)
extern "C" char *_M3WebUrl()
{
    NSString *current = m3InAppWeb.URL.absoluteString;
    if (!current) return NULL;
    const char *utf8 = current.UTF8String;
    char *copy = (char *)malloc(strlen(utf8) + 1);
    strcpy(copy, utf8);
    return copy;
}
