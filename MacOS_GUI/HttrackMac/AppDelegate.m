//#import <Availability.h>
#import "retro_comp.h"

#if defined(HAS_XCODE8) && !defined(ON_GCC)
# import <os/log.h>
#endif

#if !defined(ON_GCC)
# import <AppKit/AppKit.h>
#else
//#error ???
#endif

#import "AppDelegate.h"

@interface AppDelegate () {
    NSStatusItem* _backgroundStatusItem;
    IBOutlet NSWindow *_window;
    IBOutlet NSView *_AppIcon;
    IBOutlet id _logic;
    IBOutlet NSView* _statusBarView;
    IBOutlet NSProgressIndicator* _globalProgress;
}

@end

BOOL is_download_en_cours(NSProgressIndicator*pi_) {
    return [pi_ isIndeterminate] == NO && [pi_ doubleValue] < [pi_ maxValue];
}

@implementation AppDelegate
-(NSView *)AppIcon {
    return _AppIcon;
}
// MARK: - Overrides
- (void)applicationDidFinishLaunching:(NSNotification *)aNotification {
    // Insert code here to initialize your application
    
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(onWindowClose:) name:NSWindowWillCloseNotification object:nil];
    
    //[NSApp setPresentationOptions:NSApplicationPresentationDisableAppleMenu];
    //NSLog(@"%@", [NSConnection allConnections]);
    //NSLog(@"%@", [NSConnection defaultConnection]);
    // NSLog(@"tile size= %@", NSStringFromSize( _window.dockTile.size));
    NSView* w = [[NSView alloc] initWithFrame:NSMakeRect(0, 0, 128, 128)];
    self.AppIcon.wantsLayer = YES;
    self.AppIcon.layer.backgroundColor = NSColor.greenColor.CGColor;
//    self.window.dockTile.contentView = _AppIcon;
//    [self.window.dockTile.contentView addSubview:w];
//    self.window.dockTile.badgeLabel = @"toto";
//    [self.window.dockTile setShowsApplicationBadge:YES];
//    [self.window.dockTile display];
    //_window.toolbarStyle = NSWindowToolbarStyleUnified;//
    
    if(0) {
#if defined(HAS_XCODE8)
        os_log_t log = os_log_create("com.meithal.httpack", "service");
        
        os_log(log, "here toto delegate\n");
        os_log_info(log, "here toto info delegate\n");
        os_log_debug(log, "here toto debug delegate\n");
#endif
    }
}
- (void)applicationWillTerminate:(NSNotification *)aNotification {
    [[NSNotificationCenter defaultCenter] removeObserver:self];
    [_backgroundStatusItem autorelease];
    [[NSStatusBar systemStatusBar] removeStatusItem:_backgroundStatusItem];
}
- (BOOL)applicationSupportsSecureRestorableState:(NSApplication *)app {
    return YES;
}
- (BOOL)applicationShouldTerminateAfterLastWindowClosed:(NSApplication *)theApplication
{
    return !is_download_en_cours(_globalProgress);
}

#pragma mark notification listeners
-(void)onWindowClose:(NSNotification*)notif {
    [self performSelector:@selector(performWindowCheck:) withObject:[notif object] afterDelay:0.0];
    /// permet de faire la verification au prochain cyclem, une fois la fenetre bien fermée
}

-(void)performWindowCheck:(NSWindow*) window {
    if(window == _window) {
        if(_backgroundStatusItem != nil)
            return;
        if(!is_download_en_cours(_globalProgress)) {
            return;
        }

        NSStatusItem* it = [[NSStatusBar systemStatusBar] statusItemWithLength:NSVariableStatusItemLength];
        NSMenu* status_menu = [[NSMenu allocWithZone:[self zone]] initWithTitle:@"Web Librarian"];
        NSMenuItem* mitt = [NSMenuItem sectionHeaderWithTitle:@"Web Librarian"];
        [status_menu addItem: mitt];
        
        NSMenuItem*mitadv = [[NSMenuItem alloc] initWithTitle:@"Progression" action:nil keyEquivalent:@""];
        [mitadv setTarget:nil];
        [mitadv setAction:nil];
//        NSProgressIndicator*pi_ =[[NSProgressIndicator alloc] initWithFrame:[mitadv view].frame];
//        [pi_ setDoubleValue:0.6];
        [mitadv setView:_statusBarView];
        [status_menu addItem:[mitadv autorelease]];
        
        [status_menu addItem:[NSMenuItem separatorItem]];
        [status_menu addItem:[[[NSMenuItem alloc] initWithTitle:@"Show details..." action:@selector(resurrect:) keyEquivalent:@""] autorelease]];
        [status_menu addItem:[[[NSMenuItem alloc] initWithTitle:@"Quit Web Librarian" action:@selector(terminate:) keyEquivalent:@""] autorelease]];
        
        //[it setView:_statusBarView];
        [it setMenu:[status_menu autorelease]];
//        [[it button] setImage:[NSImage imageNamed:NSImageNameDotMac]];
        [[it button] setImage:[NSImage imageWithSystemSymbolName:@"tray.and.arrow.down" accessibilityDescription:@"Web Librarian"]];
        [[it button] setAction:@selector(toggleMenu:)];
        _backgroundStatusItem = [it retain];
        
        [NSApp setActivationPolicy:NSApplicationActivationPolicyAccessory];
        
        [[it button] performClick:nil];
    }

}

-(IBAction) resurrect:(id)handler {
    [_window makeKeyAndOrderFront:handler];
    [_backgroundStatusItem autorelease];
    [[NSStatusBar systemStatusBar] removeStatusItem:_backgroundStatusItem];
    _backgroundStatusItem = nil;
    [NSApp setActivationPolicy:NSApplicationActivationPolicyRegular];
}

#pragma mark global application logic
@end
