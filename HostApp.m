#import <Cocoa/Cocoa.h>

@interface AppDelegate : NSObject <NSApplicationDelegate>
@property (strong) NSWindow *window;
@end

@implementation AppDelegate

- (void)applicationDidFinishLaunching:(NSNotification *)notification {
    NSRect frame = NSMakeRect(0, 0, 520, 260);
    self.window = [[NSWindow alloc]
        initWithContentRect:frame
        styleMask:NSWindowStyleMaskTitled |
                  NSWindowStyleMaskClosable |
                  NSWindowStyleMaskMiniaturizable
        backing:NSBackingStoreBuffered
        defer:NO];
    self.window.title = @"JLabTextQuickLook";
    [self.window center];

    NSTextField *label = [NSTextField wrappingLabelWithString:
        @"JLabTextQuickLook is installed.\n\n"
         "In Finder, select an .inp, .hist, .report, .dat, .gen, or .geni "
         "file and press Space to preview it.\n\n"
         "If previews are disabled, enable “JLab Text Preview” in:\n"
         "System Settings → General → Login Items & Extensions → Quick Look"];
    label.font = [NSFont systemFontOfSize:15];
    label.frame = NSMakeRect(30, 35, 460, 180);
    [self.window.contentView addSubview:label];
    [self.window makeKeyAndOrderFront:nil];
    [NSApp activateIgnoringOtherApps:YES];
}

- (BOOL)applicationShouldTerminateAfterLastWindowClosed:(NSApplication *)sender {
    return YES;
}

@end

int main(int argc, const char *argv[]) {
    @autoreleasepool {
        NSApplication *application = [NSApplication sharedApplication];
        AppDelegate *delegate = [AppDelegate new];
        application.delegate = delegate;
        [application run];
    }
    return 0;
}
