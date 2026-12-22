#if defined(__clang__) /** we are using gcc only to check retrocomp, do not fill the error log with system headers incompatibilities */
#import <AppKit/AppKit.h>
#import <WebKit/WebKit.h>
#import <QuickLookThumbnailing/QuickLookThumbnailing.h>
#endif

#import "htscore.h"

#import "retro_comp.h"
#import "ModelsApp.h"
#import "CoreLogic.h"

#import "ControllerMainMenu.h"

NS_ASSUME_NONNULL_BEGIN

static NSToolbarIdentifier IDENTIFIER_toolbar_main_separator = @"main_separator";
static NSToolbarItem* g_sep;

@implementation ControllerMainMenu
-(void) awakeFromNib {
    [_logic setDelegate:self];
    [_logic setLoopCallback:@selector(updateGlobalStats:) withObject:self];
    [_logic setAvancementCallback:@selector(updateGlobalAdvancement:)];
    
    if(0) { // todo, appli miniature
        [[_myParentWindow contentView] setFrame:NSMakeRect(0, 0, 0, 0)];
        return;
    }
    //[_myParentWindow validateFi]
    
    [self changeMainAppearance];
    
    /// On crée le NSDrawer programmatiquement vu qu'on ne peut pas le créer via interface builder
    CGSize size = _myParentWindow.contentView.frame.size;
    size.height /= 2;
    _drawerLiens = [[NSDrawer alloc] initWithContentSize:size preferredEdge:NSRectEdgeMinY];
    [_drawerLiens setParentWindow:_myParentWindow];
    //[self->_myParentWindow addChildWindow:_drawerLiens ordered:NSWindowBelow];
    [_drawerLiens setMinContentSize:size];
    size.height *= 2;
    [_drawerLiens setMaxContentSize:size];
    
    [self->_viewDrawerLiens setFrameSize:_drawerLiens.contentView.frame.size];
    [self->_viewDrawerLiens setAutoresizingMask:_drawerLiens.contentView.autoresizingMask];

    [self->_viewDrawerLiens setNeedsLayout:YES];
    [self->_viewDrawerLiens setNeedsDisplay:YES];
    [self->_viewDrawerLiens resizeSubviewsWithOldSize:_drawerLiens.contentView.frame.size];
    [_drawerLiens setContentView:self->_viewDrawerLiens];
    
    [_drawerLiens setDelegate:self];
}
-(void) dealloc {
    [_logic setDelegate:nil];
    [_logic setLoopCallback:nil withObject:nil];
    [_logic setAvancementCallback:nil];
    [_drawerLiens release];
    [_drawerProjets release];
    
    [_sidebarvc release];
    [_centervc release];
    [_mainSplitViewController release];
    
    [super dealloc];
}
#pragma mark getters de template
-(NSTextField *)httrSiteUrl {
    return _httrSiteUrl;
}
#pragma mark Apparence globale de l'App
-(void)changeMainAppearance {
    NSUserDefaults* defaults = [NSUserDefaults standardUserDefaults];
    id style = [defaults valueForKey:PREFERENCE_app_style];
    enum APP_STYLE app_style = APP_STYLE_TIGER;
    if(style == nil) { /// premier demarrage
        if(@available(macOS 11.0, *)) {
            app_style = APP_STYLE_BIG_SUR;
        } else if(@available(macOS 10.7, *)) {
            app_style = APP_STYLE_LION;
        } else {
            app_style = APP_STYLE_TIGER;
        }
    } else {
        app_style = [style intValue];
        // securité en cas de retrogradation de machine
        if(@available(macOS 10.7, *)) {
            
        } else {
            app_style = APP_STYLE_TIGER;
        }
    }

    BOOL want_drawer, want_viewtable;
    want_drawer = (app_style == APP_STYLE_TIGER || app_style == APP_STYLE_LION);
    want_viewtable = (app_style == APP_STYLE_LION || app_style == APP_STYLE_BIG_SUR);
    /// Instantie le projects outline dans un drawer
    if(want_drawer) {
        [_myParentWindow setStyleMask:[_myParentWindow styleMask] & ~NSWindowStyleMaskFullSizeContentView];
        if(_drawerProjets == nil) {
            CGSize pdsize = _projectsOutlineScrollView.frame.size;
            _drawerProjets = [[NSDrawer alloc] initWithContentSize:pdsize preferredEdge:NSRectEdgeMinX];
            [_drawerProjets setParentWindow:_myParentWindow];
            [_drawerProjets setMinContentSize:CGSizeMake(pdsize.width/2, pdsize.height)];
        }
        [_drawerProjets setContentView:_projectsOutlineScrollView];
        [_drawerProjets open];
        if(@available(macOS 15.0, *)) {
            [_toolbar removeItemWithItemIdentifier:IDENTIFIER_toolbar_main_separator];
        } else {
            int idx = 0;
            for(NSToolbarItem *item in [_toolbar items]) {
                if([item itemIdentifier] == IDENTIFIER_toolbar_main_separator) {
                    [_toolbar removeItemAtIndex:idx];
                    break;
                }
                idx++;
            }
        }
        if(_mainSplitViewController) {
            [_myParentWindow setContentView:[_contenuPreview superview]];
            [_myParentWindow setContentViewController:nil];
            while([[_mainSplitViewController splitViewItems] count]) {
                NSSplitViewItem* svi = [[_mainSplitViewController splitViewItems] firstObject];
                [_mainSplitViewController removeSplitViewItem:svi];
            }
        }
        if(@available(macOS 11.0, *)) {
            [_projectsOutlineView setStyle:NSTableViewStylePlain];
        }
        [_projectsOutlineView setHeaderView:[[[NSTableHeaderView alloc] init] autorelease] ];
    } else {
        /// Instantie un SplitViewController si on le supporte
        if(@available(macOS 11.0, *)) {
            [_drawerProjets close];
            [_myParentWindow setStyleMask:[_myParentWindow styleMask] | NSWindowStyleMaskFullSizeContentView];
            
            if(_mainSplitViewController == nil) {
                _mainSplitViewController = [[NSSplitViewController alloc] init];
                _sidebarvc = [[NSViewController alloc] init];
                _centervc = [[NSViewController alloc] init];
                
                g_sep = [[NSTrackingSeparatorToolbarItem trackingSeparatorToolbarItemWithIdentifier:IDENTIFIER_toolbar_main_separator splitView:[_mainSplitViewController splitView] dividerIndex:0] retain];
                
                [_toolbar insertItemWithItemIdentifier:IDENTIFIER_toolbar_main_separator atIndex:1];
            }
            [_sidebarvc setView:_projectsOutlineScrollView];
            NSSplitViewItem* sidebarsvi = [NSSplitViewItem sidebarWithViewController:_sidebarvc];
            [_centervc setView:[_contenuPreview superview]];
            NSSplitViewItem* centervcsvi = [NSSplitViewItem contentListWithViewController:_centervc];
            [_mainSplitViewController addSplitViewItem:sidebarsvi];
            [_mainSplitViewController addSplitViewItem:centervcsvi];
            
            [_myParentWindow setContentViewController:_mainSplitViewController];
            [_projectsOutlineView setStyle:NSTableViewStyleSourceList];
            [_projectsOutlineView setHeaderView:nil];
        }
    }
    if(want_viewtable) {
        [_projectsOutlineView switchTo:APP_STYLE_LION];
    } else {
        [_projectsOutlineView switchTo:APP_STYLE_TIGER];
    }
}
#pragma mark drawer des projets
-(IBAction)toggleDrawerProjects:(id)sender {
    if(_mainSplitViewController && [_myParentWindow contentViewController]) {
        [_mainSplitViewController toggleSidebar:sender];
    } else {
        [_drawerProjets toggle:sender];
    }
}
#pragma mark section du drawer du bas
-(void)updateState {
    /// le cas où on utilise le drawer
    if(_drawerLiens.contentView.subviews.count > 0) {
        NSDrawerState state = [_drawerLiens state];
        if(state == NSDrawerClosedState || state == NSDrawerClosingState) {
            [_liensDrawerButton setState:NSControlStateValueOff];
            [_splitOrientationChanger setHidden:YES];
            [_detachButton setHidden:YES];
        } else {
            [_liensDrawerButton setState:NSControlStateValueOn];
            [_splitOrientationChanger setHidden:NO];
            [_detachButton setHidden:NO];
        }
    } else { /// le cas où on utilise le panel
        if(_isDownloadsStatsPanelClosing) {
            [_liensDrawerButton setState:NSControlStateValueOff];
            [_splitOrientationChanger setHidden:YES];
            [_detachButton setHidden:YES];
        } else {
            [_liensDrawerButton setState:NSControlStateValueOn];
            [_splitOrientationChanger setHidden:NO];
            [_detachButton setHidden:NO];
        }
    }
}
/// callbacks du delegate de nsdrawer quand celui ci se ferme ou s'ouvre
- (void)drawerDidOpen:(NSNotification *)notification {
    [self updateState];
}
- (void)drawerDidClose:(NSNotification *)notification {
    [self updateState];
}
/// delegate quand les stats sont dans une fenetre détachée
- (void)windowWillClose:(NSNotification *)notification {
    _isDownloadsStatsPanelClosing = YES;
    [self updateState];
}
-(void)windowDidBecomeKey:(NSNotification *)notification {
    _isDownloadsStatsPanelClosing = NO;
    [self updateState];
}
-(IBAction)toggleLinksDrawer:(id)sender {
    if(_drawerLiens.contentView.subviews.count > 0) {
        NSDrawerState state = [_drawerLiens state];
        if(state == NSDrawerClosedState || state == NSDrawerClosingState) {
            [_drawerLiens open];
        } else {
            [_drawerLiens close];
        }
    } else {
        if(_downloadStatsPanel.contentView.window.isVisible) {
            [_downloadStatsPanel.contentView.window close];
        } else {
            [_downloadStatsPanel.contentView.window makeKeyAndOrderFront:self];
        }
    }
}
-(IBAction)rotateSplitStats:(id)sender {
    [_splitLiens setVertical:![_splitLiens isVertical]];
}
#pragma mark fenetre des stats
-(IBAction)detachStats:(id)sender {
    if(_drawerLiens.contentView.subviews.count > 0) {
        [_downloadStatsPanel setContentView:_viewDrawerLiens];
        [_downloadStatsPanel makeKeyAndOrderFront:self];
        [_drawerLiens close];
    } else {
        [_drawerLiens setContentView:_viewDrawerLiens];
        [_downloadStatsPanel performClose:self];
        [_drawerLiens open];
    }
}
#pragma mark reste
-(ProjectsOutlineView*)projectsOutlineView {
    return _projectsOutlineView;
}
-(MonContenuPreview*) contenuPreview {
    return _contenuPreview;
}
-(void)changeWindowSubtitle:(NSString*)newSubtitle
{
    if(@available(macOS 11.0, *)) {
        [[[NSApplication sharedApplication] mainWindow] setSubtitle:newSubtitle];
    }
    [_httrSiteName setStringValue:newSubtitle];
}
-(void)warnUser:(NSString*)description domain:(NSErrorDomain) domain code:(NSInteger) code
{
    NSError * underlyingError = [[NSError alloc] initWithDomain:domain code:code userInfo:nil];
    
    NSDictionary<NSErrorUserInfoKey, id> * errorDictionary = @{
        NSLocalizedDescriptionKey : description,
        NSUnderlyingErrorKey : underlyingError,
        NSLocalizedRecoverySuggestionErrorKey: @"Try a a different URL",
        //NSURLErrorKey : url
    };

    NSError * error= [[NSError alloc] initWithDomain:domain code:code userInfo:errorDictionary];
    [[NSAlert alertWithError:error] runModal];
}
- (IBAction)httrDowloadButton:(NSButton *)sender {
    [self changeWindowSubtitle:[[self httrSiteUrl] stringValue]];
    //[self.coreLogic indexOfDownloadedSites];
    [_logic
     dowloadSite:[[self httrSiteUrl] stringValue]
     onError:^(NSString *description, NSErrorDomain domain, NSInteger code) {
        [self warnUser:description domain:domain code:code];
    }];
}
-(IBAction)segmentedControl:(NSSegmentedControl*)sender {
    switch ([sender selectedTag]) {
        case HTR_CONTROL_PLAY:
            [_logic pauseMirror:0];
            break;
        case HTR_CONTROL_PAUSE:
            [_logic pauseMirror:1];
            break;
        case HTR_CONTROL_STOP:
            [_logic stopMirror];
            break;
        default:
            break;
    }
}
-(void)updateGlobalStats:(hts_stat_struct *) stats {
        
    /// partie qui gere la mise a jour des sdtatistiques globales de httrack
    if(stats == NULL)
        return;
    
    [_httrTotalRecvLabel setStringValue:[NSString stringWithFormat:@"%ld bytes", stats->HTS_TOTAL_RECV]];
    [_httrTotalBytesWrittenLabel setStringValue:[NSString stringWithFormat:@"%ld bytes", stats->stat_bytes]];
    NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
    [formatter setDateStyle:NSDateFormatterMediumStyle];
    [formatter setTimeStyle:NSDateFormatterMediumStyle];
    [formatter setLocale:[NSLocale currentLocale]];

    NSString *localized = [formatter stringFromDate:[NSDate dateWithTimeIntervalSince1970: stats->stat_timestart]];
    [_httrTimeStartLabel setStringValue:localized];
    
    [_httrTotalUnpackedReceivedLabel setStringValue:[NSString stringWithFormat:@"%ld", stats->total_unpacked]];
    [_httrTotalPackedReceivedLabel setStringValue:[NSString stringWithFormat:@"%ld", stats->total_packed]];
    [_httrTotalPackedFilesLabel setStringValue:[NSString stringWithFormat:@"%d", stats->total_packedfiles]];
    [_httrTotalWrittenFilesLabel setStringValue:[NSString stringWithFormat:@"%d", stats->stat_files]];
    [_httrTotalUpdatedFilesLabel setStringValue:[NSString stringWithFormat:@"%d", stats->stat_updated_files]];
    [_httrTotalBackgroundFilesLabel setStringValue:[NSString stringWithFormat:@"%d", stats->stat_background]];
    [_httrTotalSockRequestsLabel setStringValue:[NSString stringWithFormat:@"%d", stats->stat_nrequests]];
    [_httrTotalSocksAllocatedLabel setStringValue:[NSString stringWithFormat:@"%d", stats->stat_sockid]];
    [_httrTotalSocksLabel setStringValue:[NSString stringWithFormat:@"%d", stats->stat_nsocket]];
    [_httrTotalErrorsLabel setStringValue:[NSString stringWithFormat:@"%d", stats->stat_errors]];
    [_httrTotalFrontErrorsLabel setStringValue:[NSString stringWithFormat:@"%d", stats->stat_errors_front]];
    [_httrTotalWarningsLabel setStringValue:[NSString stringWithFormat:@"%d", stats->stat_warnings]];
    [_httrTotalInfosLabel setStringValue:[NSString stringWithFormat:@"%d bytes", stats->stat_infos]];
    [_httrTotalBackgroundAnticLabel setStringValue:[NSString stringWithFormat:@"%d", stats->nbk]];
    [_httrTotalTransferedLabel setStringValue:[NSString stringWithFormat:@"%ld bytes", stats->nb]];
    [_httrRateLabel setStringValue:[NSString stringWithFormat:@"%ld bytes/s", stats->rate]];
    [_httrLastConnectLabel setStringValue:[formatter stringFromDate:[NSDate dateWithTimeIntervalSince1970: stats->last_connect/1000]]];
    [_httrLastRequestLabel setStringValue:[formatter stringFromDate:[NSDate dateWithTimeIntervalSince1970: stats->last_request/1000]]];

    [formatter release];
}
-(void)coreLogicDownloadWillStart:(NSObject<CoreLogicDelegate> *)sender {
    [_downloadButton setEnabled:NO];
    [_playpausestopControl setSelectedSegment:HTR_CONTROL_PLAY];
    [_playpausestopControl setEnabled:YES forSegment:HTR_CONTROL_PAUSE];
    [_playpausestopControl setEnabled:YES forSegment:HTR_CONTROL_STOP];
    [_playpausestopControl setEnabled:NO forSegment:HTR_CONTROL_PLAY];
}
-(void)coreLogicDownloadDidStop:(CoreLogic*)sender {
    [NSApp requestUserAttention:NSInformationalRequest]; /// make bounce
    /// when dowload is complete or error happened
    
    [_downloadButton setEnabled:YES];
    [_playpausestopControl setSelectedSegment:HTR_CONTROL_STOP];
    [_playpausestopControl setEnabled:NO forSegment:HTR_CONTROL_PAUSE];
    [_playpausestopControl setEnabled:NO forSegment:HTR_CONTROL_STOP];
    [_playpausestopControl setEnabled:NO forSegment:HTR_CONTROL_PLAY];
}
-(void)coreLogicDownloadDidPause:(CoreLogic*)sender {
    [_playpausestopControl setSelectedSegment:HTR_CONTROL_PAUSE];
    [_playpausestopControl setEnabled:NO forSegment:HTR_CONTROL_PAUSE];
    [_playpausestopControl setEnabled:YES forSegment:HTR_CONTROL_STOP];
    [_playpausestopControl setEnabled:YES forSegment:HTR_CONTROL_PLAY];
}
- (void)coreLogicPageAdded:(CoreLogic *)sender lien:(NSString*)link {
    [[self projectsOutlineView] reloadData];
    
    if([[link lastPathComponent] isEqualToString: @"favicon.ico"]) {
        [_httrFavicon setImage:[[[NSImage alloc] initByReferencingFile:link]autorelease]];
    }
}
- (void)coreLogicUpdateLinks:(CoreLogic *)sender links:(lien_back *)liens total:(int)tot { 
    
    [self->_tableBacking reloadData];
    [self->_tableLiens reloadData];
    if(tot>-1)
        [self->_stepperSockets setMaxValue:tot];
}
-(IBAction)generalStatsClick:(MyToolbarStatsButton*)sender {
    if(_httrackStatsPanel.isVisible) {
        [_httrackStatsPanel close];
    } else {
        [_myParentWindow addChildWindow:_httrackStatsPanel ordered:NSWindowAbove];
        [_httrackStatsPanel makeKeyAndOrderFront:sender];
    }
}
-(IBAction)nbSocketsStepper:(id)sender {
    
}
- (void)updateGlobalAdvancement:(DownloadAvancement*)da {
    [_progressGlobal setIndeterminate:NO];
    [_progressGlobal setMinValue:0];
    [_progressGlobal setMaxValue:da->lien_max];
    [_progressGlobal setDoubleValue:da->lien_n];
    [_progressLabel setStringValue:[NSString stringWithFormat:@"%@: %d%% (%d/%d) links parsed", da->site_name, (int)da->lien_n * 100 / (int)da->lien_max, (int)da->lien_n, (int)da->lien_max]];
    
    if(@available(macOS 11.0, *)) {
        if(da->lien_n > 1 && da->lien_n == da->lien_max) {
            [[[NSApplication sharedApplication] mainWindow] setSubtitle:@"Website archiver"];
        } else {
            [[[NSApplication sharedApplication] mainWindow] setSubtitle:[NSString stringWithFormat:@"%@: %d%% (%d/%d)", da->site_name, (int)da->lien_n * 100 / (int)da->lien_max, (int)da->lien_n, (int)da->lien_max]];
        }
    }

}
@end

#define VIG_MIN_ZOOM 0.5
#define VIG_MAX_ZOOM 2.0
#define VIG_HEIGHT 297
#define VIG_WIDTH 210

@implementation MonContenuPreview
-(void)awakeFromNib {
    NSImage* back = [NSImage imageNamed:@"TexturedFullScreen"];
    if(back) {
        _fond = [[NSColor colorWithPatternImage:back] retain];
    }
    _chemin = nil;
    _zoom_vignettes = 1.0; /// TODO: sauvegarder cette valeur
    /// pour la conserver au redemarrage
    
    float maxv = [_vignetteSize maxValue];
    float minv = [_vignetteSize minValue];
    float ratio = (_zoom_vignettes - VIG_MIN_ZOOM) / (VIG_MAX_ZOOM - VIG_MIN_ZOOM);
    float vratio = ratio * maxv + minv;
    [_vignetteSize setIntValue:vratio];
    [self updateControlsState:@""];
    
//    _undo_manager = [[NSUndoManager alloc] init];
}
-(void)dealloc {
    [_fond release];
    [[NSNotificationCenter defaultCenter] removeObserver:self];
//    [_undo_manager release];
    
    [super dealloc];
}
-(void)drawRect:(NSRect)dirtyRect {
    [super drawRect:dirtyRect];
    
    if(_fond) {
        NSRectClip(self.bounds);
        
        [_fond setFill];
        
        NSRectFill(dirtyRect);
    }
    if(!_isFullHeight && [[self window] styleMask] & NSWindowStyleMaskFullSizeContentView) {
        NSRect r = [self frame];
        r.size.height -= 42;
        [self setFrameSize:r.size];

        _isFullHeight = YES;
    }
    if(_isFullHeight && !([[self window] styleMask] & NSWindowStyleMaskFullSizeContentView)) {
        NSRect r = [self frame];
        r.size.height += 42;
        [self setFrameSize:r.size];

        _isFullHeight = NO;
    }
}
-(IBAction)home:(id)sender {
    [self mainChangePreview:@""];
}
-(IBAction)undoredo:(NSSegmentedControl*)sender {
    switch([sender selectedTag]) {
        case HTR_CONTROL_UNDO:
            [sender sendAction:@selector(undo:) to:nil];
            break;
        case HTR_CONTROL_REDO:
            [sender sendAction:@selector(redo:) to:nil];
            break;
    }
}
-(IBAction)clickVignette:(NSControl*)sender {
    [self mainChangePreview:[sender identifier]];
}
-(void)updateControlsState:(NSString*)chemin {
    NSUndoManager* um = [[self window] undoManager];
    [_home setHighlighted:chemin == nil || [chemin isEqualToString:@""]];
    [_undoredo setEnabled:[um canUndo] forSegment:0];
    [_undoredo setEnabled:[um canRedo] forSegment:1];
}
-(void)onFileAdded:(NSNotification*)n {
    if(_vignettes_view == nil)
        return;
    MyDowloadableFile* file = [n object];
    MyDirectoryElements* dir = [file parent];
    
    if(![[[dir hd_path] stringByStandardizingPath] isEqualToString:[_chemin stringByStandardizingPath]]) {
        return;
    }
    if(![[[file name] pathExtension] isEqualToString:@"html"])
        return;
        
    NSUInteger i = [[dir filesWithExtension:@"html"] indexOfObject:file];
    
    int line_width = (VIG_WIDTH*_zoom_vignettes + 16) * floor([self frame].size.width/(VIG_WIDTH*_zoom_vignettes + 16));
    
    NSRect contentRect;
    if(@available(macOS 11.0, *)) {
        contentRect = self.safeAreaRect;
    } else {
        contentRect = self.bounds;
    }
    CGFloat vig_max_h =16 + (VIG_HEIGHT*_zoom_vignettes + 36)
    * (((int)(contentRect.origin.x + ([[dir filesWithExtension:@"html"]count] - 1) * (VIG_WIDTH*_zoom_vignettes + 16))/line_width)) + (VIG_HEIGHT*_zoom_vignettes + 36);
    
    [[NSOperationQueue mainQueue] addOperationWithBlock:^{
        [_vignettes_view setFrame:NSMakeRect(contentRect.origin.x, contentRect.origin.y,
                                             line_width,
                                             max(vig_max_h, self.frame.size.height)
                                             )
        ];
    }];
    
    NSURL* full_url = [NSURL fileURLWithPath:[file hd_path]];
    if(@available(macOS 10.15, *)) {
        [[QLThumbnailGenerator sharedGenerator] generateBestRepresentationForRequest:[[QLThumbnailGenerationRequest alloc]initWithFileAtURL:full_url size:CGSizeMake(VIG_WIDTH*_zoom_vignettes, VIG_HEIGHT*_zoom_vignettes) scale:_zoom_vignettes representationTypes:QLThumbnailGenerationRequestRepresentationTypeAll] completionHandler:^(QLThumbnailRepresentation * _Nullable thumbnail, NSError * _Nullable error) {
            if(thumbnail == nil)
                return;
            //NSLog(@"%@ - %@", thumbnail, error);
            __block QLThumbnailRepresentation * thumb = thumbnail;
            [[NSOperationQueue mainQueue] addOperationWithBlock:^{
                //NSImageView *iv =[NSImageView imageViewWithImage:];
                if(!_vignettes_view) // possible when quickly clicking on
                    // several pages
                    return;
                NSTextField *tf= [NSTextField labelWithString:[file name]];
                NSButton*iv = [NSButton buttonWithImage:[thumb NSImage] target:self action:@selector(clickVignette:)];
                [iv setBezelStyle:NSBezelStyleSmallSquare];
                
                [iv setToolTip:[file name]];
                [iv setFrame:NSMakeRect(
                                        20 + (int)(i * (VIG_WIDTH*_zoom_vignettes + 16))%line_width,
                                        16 + _vignettes_view.frame.size.height - (VIG_HEIGHT*_zoom_vignettes + 36)
                                        * (1 + ((int)(contentRect.origin.x + i * (VIG_WIDTH*_zoom_vignettes + 16))/line_width)),
                                        VIG_WIDTH*_zoom_vignettes,
                                        VIG_HEIGHT*_zoom_vignettes
                                        )];
                [tf setToolTip:[file name]];
                [[tf cell] setTruncatesLastVisibleLine:YES];
                [tf setFrame:NSMakeRect([iv frame].origin.x, [iv frame].origin.y - [tf bounds].size.height, [iv bounds].size.width, [tf bounds].size.height)];
                [iv setAutoresizingMask:NSViewMaxXMargin | NSViewMinYMargin ];
                [tf setAutoresizingMask:NSViewMaxXMargin | NSViewMinYMargin ];
                [iv setIdentifier:[file hd_path]];
            
                [_vignettes_view addSubview:iv];
                [_vignettes_view addSubview:tf];
            }];
            
        }];
        //                NSImage*im = [[NSWorkspace sharedWorkspace] iconForFile:[f hd_path]];
        //                NSImageRep*imr = [im bestRepresentationForRect:NSMakeRect(0, 0, 100, 200) context:nil hints:nil];
        //                NSImage*imf = [[NSImage alloc] initWithData:[im TIFFRepresentation]];
        //[imf addRepresentation:];
    }

}
-(IBAction)zoomVignettes:(id)sender {
    float val = [sender floatValue];
    float dv = [_vignetteSize maxValue] - [_vignetteSize minValue];
    float v = val - [_vignetteSize minValue];
    float vratio = v / dv;
    float ratio = vratio * (VIG_MAX_ZOOM-VIG_MIN_ZOOM) + VIG_MIN_ZOOM;
    _zoom_vignettes = ratio;
    if(_chemin)
        [self mainChangePreview:_chemin];
}
-(void)mainChangePreview:(NSString*)chemin {

    if(_chemin != chemin) {
        NSUndoManager* um = [[self window] undoManager];
        [um registerUndoWithTarget:self selector:@selector(mainChangePreview:) object:_chemin];
        NSString*t;
        if([um isUndoing]) {
            t =[_chemin lastPathComponent];
        } else {
            t =[chemin lastPathComponent];
        }
        if(t==nil || [t isEqualToString:@""]) {
            t=@"home";
        }
        [um setActionName:[NSString stringWithFormat:@"Navigate to %@", t]];
        
        /// retarde l'action pour qu'on ne soit plus dans un undo/redo state
        [self performSelector:@selector(updateControlsState:) withObject:chemin afterDelay:0];

        [_chemin release];
        _chemin = [chemin copy];
    }
    if(0) { /// a garder en tete pour comment envoyer des notifications plus tard
        //NSBeginCriticalAlertSheet(@"hello", @"ok?", @"nvm", @"what", [NSApp mainWindow], nil, nil, nil, NULL, @"Un truc s'est mal passé");
        NSAlert * na = [[NSAlert alloc] init];
        //NSDottedFrameRect(NSMakeRect(10, 10, 400, 300));

        NSString* s = @("foo");
        [NSColor underPageBackgroundColor];
    }
    
    [[NSNotificationCenter defaultCenter] removeObserver:self];

    for (NSView* v in [self subviews]) {
        [v removeFromSuperview];
    }
    BOOL should_show_vignette_slider = NO;

    BOOL isDir;
    if(![[NSFileManager defaultManager] fileExistsAtPath:chemin isDirectory:&isDir])
        return;
    
    if (isDir) {
        if(@available(macOS 10.15, *)) {
            /// TODO: systeme avec webview takeSnapshotWithConfiguration
            /// pour version antererieures
            
            [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(onFileAdded:) name:MyNotificationFileAdded object:nil];
            
            should_show_vignette_slider = YES;
            
            NSView *v;
            NSRect contentRect;
            if(@available(macOS 11.0, *)) {
                contentRect = self.safeAreaRect;
            } else {
                contentRect = self.bounds;
            }
            
            NSScrollView* sv;
            v = [[NSView alloc] initWithFrame: NSInsetRect(contentRect, 20.f, 20.f)];
            _vignettes_view = v;
            
            sv = [[NSScrollView alloc] initWithFrame:contentRect];
            [sv setDrawsBackground:NO];
            
            MyDirectoryElements* dir = [[ModelsApp fromPath:[NSString stringWithFormat:@"%@/.", _chemin] inArbo:[_logic websites]] parent];

            NSUInteger i, ct;
            for(i = 0, ct = [[dir filesWithExtension:@"html"] count]; i < ct; i++) {
                MyDowloadableFile*f = [[dir filesWithExtension:@"html"] objectAtIndex:i];
                [self onFileAdded:[NSNotification notificationWithName:MyNotificationFileAdded object:f]];
            }
            
            [v setAutoresizingMask:NSViewMaxXMargin|NSViewMinYMargin|NSViewHeightSizable|NSViewWidthSizable];
            [sv setAutoresizingMask:self.autoresizingMask];
            [sv setHasVerticalScroller:YES];
            [sv setHasHorizontalScroller:YES];
            
            [sv setDocumentView:v];
            //[sv renewGState];
            
            [v autorelease];
            [sv autorelease];
            
            
            [self addSubview:sv];
            //[[sv contentView] scrollToBeginningOfDocument:nil];
        } else {
            // WKWebView* wv = [[WKWebView alloc] initWithFrame:NSMakeRect(0, 0, 200, 300) configuration:[[[WKWebViewConfiguration alloc]init]autorelease]];
            //[wv loadFileURL:full_url allowingReadAccessToURL:[NSURL fileURLWithPath:[[f parent] hd_path]]];
            //                WKSnapshotConfiguration* wsnc = [[WKSnapshotConfiguration alloc] init];
            //                [wsnc setAfterScreenUpdates:YES];
            //                [wsnc setRect:CGRectMake(0, 0, 200, 300)];
            //                [wsnc setSnapshotWidth:[NSNumber numberWithInt:200]];
            //                WKNavigation*nav =  [wv loadRequest:[NSURLRequest requestWithURL:[NSURL fileURLWithPath:[f hd_path]]]];
            //
            //                [wv takeSnapshotWithConfiguration:[wsnc autorelease] completionHandler:^(NSImage* im, NSError*err){
            //                    NSImageView* iv = [NSImageView imageViewWithImage:im];
            //                    [iv setFrame:NSMakeRect(self.frame.origin.x, self.frame.origin.y, self.frame.size.width, self.frame.size.height)];
            //                    [iv setAutoresizingMask:self.autoresizingMask];
            //
            //                    [v addSubview:iv];
            //                }];
            //[wv release];
        }

    } else if ([_chemin.pathExtension.lowercaseString isEqualTo:@"html"]) {
        WKWebViewConfiguration* wvc = [[WKWebViewConfiguration alloc] init];
        WKWebView* wv;
        if(@available(macOS 11.0, *)) {
            wv = [[WKWebView alloc] initWithFrame:self.safeAreaRect];
        } else {
            wv = [[WKWebView alloc] initWithFrame:self.bounds];
        }
        
        [wv setNavigationDelegate:self];
        [wv setUIDelegate:self];
        [wv setAllowsBackForwardNavigationGestures:YES];
        [wv setAllowsMagnification:YES];
        [wv setAllowsLinkPreview:YES];
        
        [wv loadRequest:[NSURLRequest requestWithURL:[NSURL fileURLWithPath:_chemin]]];
        
        [wvc autorelease];
        [wv autorelease];
        [wv setAutoresizingMask:self.autoresizingMask];
        
        [self addSubview:wv];
    } else {
        NSImage* im = [[NSImage alloc] initByReferencingFile:chemin];
        if([im isValid]) {
            NSImageView* iv = [NSImageView imageViewWithImage:im];
            [iv setFrame:NSMakeRect(self.frame.origin.x, self.frame.origin.y, self.frame.size.width, self.frame.size.height)];
            [im autorelease];
            [iv setAutoresizingMask:self.autoresizingMask];
            
            [self addSubview:iv];
        }
        else {
            NSTextView* tv = [[NSTextView alloc] initWithFrame:self.bounds];
            NSScrollView* sv;
            if(@available(macOS 11.0, *)) {
                sv = [[NSScrollView alloc] initWithFrame:self.safeAreaRect];
            } else {
                sv = [[NSScrollView alloc] initWithFrame:self.bounds];
            }
            [tv setAutoresizingMask:self.autoresizingMask];
            [tv setAllowsUndo:YES];
            [sv setAutoresizingMask:self.autoresizingMask];
            
            [sv setHasVerticalScroller:YES];
            [sv setHasHorizontalScroller:YES];
             
//            [tv setFrame:NSMakeRect(self.frame.origin.x, self.frame.origin.y, self.frame.size.width, self.frame.size.height)];
            
            NSString* contents = [NSString stringWithContentsOfFile:chemin encoding:NSISOLatin1StringEncoding error:nil];
            [tv setString:contents];
            //[sv setAutoresizingMask:NSViewWidthSizable|NSViewHeightSizable];

            [sv setDocumentView:tv];

            [tv autorelease];
            [sv autorelease];
            
            [self addSubview:sv];
        }
    }
    
    [_vignetteSize setHidden:!should_show_vignette_slider];
}
- (void)webView:(WKWebView *)webView decidePolicyForNavigationAction:(WKNavigationAction *)navigationAction decisionHandler:(void (^)(WKNavigationActionPolicy))decisionHandler {
    decisionHandler(WKNavigationActionPolicyAllow);
}
- (void)webView:(WKWebView *)webView decidePolicyForNavigationResponse:(WKNavigationResponse *)navigationResponse decisionHandler:(void (^)(WKNavigationResponsePolicy))decisionHandler {
    decisionHandler(WKNavigationResponsePolicyAllow);
}
- (void)webView:(WKWebView *)webView didFailProvisionalNavigation:(null_unspecified WKNavigation *)navigation withError:(NSError *)error {
    if([error code] == NSURLErrorFileIsDirectory) {
        /// Par defaut le webview n'arricve pas a gerer les url qui pointent sur des dossiers: on force redirection a /index.html
        if([[error userInfo] objectForKey:@"NSErrorFailingURLStringKey"]) {
            assert([[error userInfo] objectForKey:@"NSErrorFailingURLStringKey"]);
            NSString* red =[(NSString*)[[error userInfo] objectForKey:@"NSErrorFailingURLStringKey"]stringByAppendingString:@"/index.html" ];
            NSURL* url = [[[NSURL alloc] initWithString:red] autorelease];
            
            [webView loadRequest:[NSURLRequest requestWithURL: url]];
        }
    }
}

-(void)webView:(WKWebView *)webView didFailNavigation:(null_unspecified WKNavigation *)navigation withError:(NSError *)error {
    
}
@end

#pragma mark Notre barre de recherche
@interface MySearchInputField: NSSearchField<NSToolbarDelegate, NSTextViewDelegate> {
    BOOL _completePosting;
    IBOutlet CoreLogic* _logic;
}
@end

@implementation MySearchInputField
-(void)awakeFromNib
{
    //[self setDelegate:self]; // cause autocompletion incontrolable
    NSSearchFieldCell * cell = [self cell];
    if(@available(macOS 11.0, *)) {
        [[cell searchButtonCell] setImage: [NSImage imageWithSystemSymbolName:@"tray.and.arrow.down" accessibilityDescription:@"The URL to download"]];
    }
    if(@available(macOS 14.0, *)) { // autocompletion de type URL disponible a partir de Sonoma
        [self setContentType:NSTextContentTypeURL];
    }
    //[self complete:self];
}
- (BOOL)becomeFirstResponder {
    //[self complete:nil];
    BOOL res = [super becomeFirstResponder];
    if(res)
        // FIXME: peut lancer NSXPCSpellServerTimeoutException "Spell server connection timeout sending suggestCompletionsForPartialWordRange"
        // utiliser requestCheckingOfString:range:types:options:inSpellDocumentWithTag:completionHandler:
        [[self currentEditor] complete:self];
    
    return res;
}
- (void)controlTextDidChange:(NSNotification *)notification
{
    NSTextView *textView = [notification.userInfo objectForKey:@"NSFieldEditor"];
    
    // prevent calling "complete" too often
    if(!_completePosting) {
        _completePosting = YES;
        [textView complete:textView];
        _completePosting = NO;
    }
}
- (TYPED_CONTAINER(NSArray,NSString *) *)textView:(NSTextView *)textView completions:(TYPED_CONTAINER(NSArray,NSString *) *)words forPartialWordRange:(NSRange)charRange indexOfSelectedItem:(nullable NSInteger *)index
{
    if([[textView string] isEqualToString: @""]) /// autocompletion uniquement quand on vient de cliquer sur le champ
        return [[NSUserDefaults standardUserDefaults] valueForKey:PREFERENCE_autocomplete_copied_sites];
    return nil;
}
- (TYPED_CONTAINER(NSArray,NSString *) *)recentSearches {
    return [_logic.sitesOnHardDrive copy];
}
@end

@implementation ProjectsDataSource
#pragma mark NSOutlineViewDataSource
- (BOOL)outlineView:(NSOutlineView *)outlineView isItemExpandable:(MyDirectoryElements *)item {
    if(item.class == MyDowloadableFile.class) // ou != MyDirectoryElements.class
        return NO;

    return item.directories.count || item.files.count;
}

- (NSInteger)outlineView:(NSOutlineView *)outlineView numberOfChildrenOfItem:(nullable MyDirectoryElements *)item {
    if(item == nil)
        return _logic.websites.directories.count;
    else if (item.class == MyDowloadableFile.class)
        return 0;
    else
        return item.directories.count + item.files.count;
}
- (id)outlineView:(NSOutlineView *)outlineView child:(NSInteger)index ofItem:(nullable MyDirectoryElements*)item {
    if(item == nil)
        return [_logic.websites.directories objectAtIndex:index];
    else {
        if(index < [[item directories] count])
            return [[item directories] objectAtIndex:index];
        else
            return [[item files] objectAtIndex:index - [[item directories] count]];
    }
}
#pragma mark NSOutlineViewDelegate
- (BOOL) outlineView:(NSOutlineView *) outlineView
         isGroupItem:(MyDirectoryElements *) item
{
    if([item class] != [MyDirectoryElements class])
        return NO;
    return item.depth < 2;
}
- (void) outlineViewSelectionDidChange:(NSNotification *) notification
{
    if([[notification userInfo] objectForKey:@"NSTableViewCurrentRowSelectionUserInfoKey"] == nil)
        return;
    
    NSIndexSet* ids = (NSIndexSet*)[[notification userInfo] objectForKey: @"NSTableViewCurrentRowSelectionUserInfoKey"];
    if([ids count] < 1)
        return;
    
    if(_current_selection != ids) {
        [_current_selection release];
        _current_selection = [ids copy];
    }
    
    NSUInteger idx =[ids firstIndex];
    ProjectsOutlineView* ov = [notification object];
    
    MyDowloadableFile* orow = [ov itemAtRow:idx ];
    [ov.mainController.contenuPreview mainChangePreview:[orow hd_path]];
}
- (NSString *)outlineView:(NSOutlineView *)outlineView toolTipForCell:(NSCell *)cell rect:(NSRectPointer)rect tableColumn:(nullable NSTableColumn *)tableColumn item:(id)item mouseLocation:(NSPoint)mouseLocation {
    return @"todo"; // TODO: faire ca pour la V1
}
-(NSIndexSet*)selection {
    return _current_selection;
}
@end

@implementation ProjectsDataSourceTiger
- (nullable id)outlineView:(NSOutlineView *)outlineView objectValueForTableColumn:(nullable NSTableColumn *)tableColumn byItem:(nullable MyDirectoryElements *)item {
    if(item == nil) return @"nil";
    
    if(item.class == MyDirectoryElements.class) {
        if([tableColumn.identifier isEqualToString:@"PageName"])
            return item.name;
        else if(([tableColumn.identifier isEqualToString:@"Avancement"]))
            return [NSNumber numberWithFloat:[item avancement]];
        else if([tableColumn.identifier isEqualToString:@"Icone"]) {
            NSImage * im;
            if(item.alternativeIconPath) {
                im = [[NSImage alloc] initByReferencingFile:[item alternativeIconPath]];
                [im autorelease];
            } else {
                im = [NSImage imageNamed:NSImageNameFolder];
            }
            
            return im;
        }
        else raise(42);
    } else if (item.class == MyDowloadableFile.class) {
        MyDowloadableFile * item_cast = (MyDowloadableFile*)item;
        if([tableColumn.identifier isEqualToString:@"PageName"])
            return item_cast.name;
        else if([tableColumn.identifier isEqualToString:@"Avancement"])
            return  [NSNumber numberWithFloat:item_cast.avancement];
        else if([tableColumn.identifier isEqualToString:@"Icone"]) {
            NSImage * im = [[NSImage alloc] initByReferencingFile:item_cast.hd_path];
            [im autorelease];
            return im;
        }
        else raise(42);
    }
}
@end

@implementation ProjectsDataSourceLion
- (nullable NSView *)outlineView:(NSOutlineView *)outlineView viewForTableColumn:(nullable NSTableColumn *)tableColumn item:(id)item {
    if(item == nil) return nil;
    
    if(tableColumn == nil) { // group row
        NSTextField* tf = [NSTextField labelWithString: [item name]];
        //NSTableCellView* cv= [outlineView makeViewWithIdentifier:[tableColumn identifier] owner:self];
        
        NSTableRowView*rv= [[NSTableRowView alloc] init];
        [rv addSubview:tf];
        return [rv autorelease];
    }
    
    if([item class] == MyDirectoryElements.class) {
        NSTableCellView* cv= [outlineView makeViewWithIdentifier:[tableColumn identifier] owner:self];
        MyDirectoryElements*it = item;
        if([tableColumn.identifier isEqualToString:@"PageName"])
            return [NSTextField labelWithString: [[[it name] copy] autorelease]];
        else if(([tableColumn.identifier isEqualToString:@"Avancement"])) {
            NSProgressIndicator*pi_ =[[NSProgressIndicator alloc] init];
            [pi_ setMinValue:0]; [pi_ setMaxValue:100]; [pi_ setDoubleValue:[it avancement]*100];
            return [pi_ autorelease];
        }
        else if([tableColumn.identifier isEqualToString:@"Icone"]) {
            NSImage * im;
            if([it alternativeIconPath]) {
                im = [[NSImage alloc] initByReferencingFile:[it alternativeIconPath]];
                [im autorelease];
            } else {
                im = [NSImage imageNamed:NSImageNameFolder];
            }
            
            return [NSImageView imageViewWithImage:im];
        }
        else raise(42);
    } else if ([item class] == MyDowloadableFile.class) {
        MyDowloadableFile * item_cast = (MyDowloadableFile*)item;
        if([tableColumn.identifier isEqualToString:@"PageName"])
            return [NSTextField labelWithString: [[[item_cast name] copy] autorelease]];
        else if([tableColumn.identifier isEqualToString:@"Avancement"]) {
            //return  [NSNumber numberWithFloat:item_cast.avancement];
            NSProgressIndicator*pi_ =[[NSProgressIndicator alloc] init];
            [pi_ setMinValue:0]; [pi_ setMaxValue:100]; [pi_ setDoubleValue:[item_cast avancement]*100];
            return [pi_ autorelease];
        }
        else if([tableColumn.identifier isEqualToString:@"Icone"]) {
            NSImage * im = [[NSImage alloc] initByReferencingFile:item_cast.hd_path];
            return [NSImageView imageViewWithImage:[im autorelease]];
        }
        else raise(42);
    }
}
@end

#pragma mark ProjectsOutlineView
@implementation ProjectsOutlineView
-(void)awakeFromNib{
    //NSScrollView*sv = [[self superview] superview];
    //[sv setScrollerStyle:NSScrollerStyleLegacy];
    
    [self reloadData];
    
}
-(ControllerMainMenu*)mainController {
    return _mainController;
}
- (BOOL)validateMenuItem:(NSMenuItem *)menuItem {

    switch([menuItem tag]) {
        case 0: // @"show_headers":
            [menuItem setState:[self headerView] != nil];
            return true;
        case 1: { // @"show_in_finder":
            NSIndexSet* idxs = [(ProjectsDataSource*)[self dataSource] selection];
            
            return [idxs count] > 0 ;
        }
    }
}
-(IBAction)toggleHeadersVisible:(id)sender {
    if([self headerView] == nil) {
        [self setHeaderView:[[[NSTableHeaderView alloc] init] autorelease] ];
    } else {
        [self setHeaderView:nil]; // we suppose it is auto released
    }
}
-(IBAction)showInFinder:(id)sender {
    NSIndexSet* idxs = [(ProjectsDataSource*)[self dataSource] selection];

    NSUInteger i;
    for(i=[idxs firstIndex]; i <= [idxs lastIndex]; i = [idxs indexGreaterThanIndex:i]) {
        NSUserDefaults* defaults = [NSUserDefaults standardUserDefaults];
        NSURL * url = [defaults URLForKey:PREFERENCE_default_save_folder]; // TODO: it should become per-project, instead of global
        
        [[NSWorkspace sharedWorkspace] openURL:[NSURL fileURLWithPath:[[self itemAtRow:i] hd_path]]];

    }
}
-(void)switchTo:(enum APP_STYLE)style {
    switch (style) {
        case APP_STYLE_TIGER:
            [self setDelegate:_tiger_delegate];
            [self setDataSource:_tiger_delegate];
            break;
        case APP_STYLE_LION:
        case APP_STYLE_BIG_SUR:
        default:
            [self setDelegate:_lion_delegate];
            [self setDataSource:_lion_delegate];
            break;
    }
    [self reloadData];
    [self setNeedsDisplay:YES];
}
-(void)drawRow:(NSInteger)row clipRect:(NSRect)clipRect{
    /// Ne fait rien mais nécessaire quand on passe de Tiger a Lion
    [super drawRow:row clipRect:clipRect];
}
@end

/// Gere le bouton de la toolbar qui allume ou eteint le panel de stats
@implementation MyToolbarStatsButton
- (void)windowWillClose:(NSNotification *)notification {
    [(NSButton*)[self view] setState:NSControlStateValueOff];
    [[self toolbar] setSelectedItemIdentifier:nil];
}
@end

@implementation LiensDataSource
- (NSInteger)numberOfRowsInTableView:(NSTableView *)tableView
{
    if(self->core_logic == nil)
        return 0;
    
    return self->core_logic.myLiens.count;
}
/* This method is required for the "Cell Based" TableView, and is optional for the "View Based" TableView. If implemented in the latter case, the value will be set to the view at a given row/column if the view responds to -setObjectValue: (such as NSControl and NSTableCellView). Note that NSTableCellView does not actually display the objectValue, and its value is to be used for bindings. See NSTableCellView.h for more information.
 */
- (nullable id)tableView:(NSTableView *)tableView objectValueForTableColumn:(nullable NSTableColumn *)tableColumn row:(NSInteger)row
{
    if(tableColumn == nil)
        return nil;

    if ([tableColumn.identifier isEqualTo:@"TCIurl"]) {
        return [self->core_logic.myLiens lienAt:row]->remoteUrl;
    } else if ([tableColumn.identifier isEqualTo:@"TCIredirection"]) {
        return [self->core_logic.myLiens lienAt:row]->status;
    } else if ([tableColumn.identifier isEqualTo:@"TCIprecedent"]) {
        return [self->core_logic.myLiens lienAt:row]->previous;
    } else if ([tableColumn.identifier isEqualTo:@"TCIprofondeur"]) {
        return [self->core_logic.myLiens lienAt:row]->depth;
    } else if ([tableColumn.identifier isEqualTo:@"TCIsecondepasse"]) {
        return [self->core_logic.myLiens lienAt:row]->passe;
    } else if ([tableColumn.identifier isEqualTo:@"TCIretries"]) {
        return [self->core_logic.myLiens lienAt:row]->retires;
    }

    return @"toto";
}
@end

@implementation BackingDataSource
- (NSInteger)numberOfRowsInTableView:(NSTableView *)tableView
{
    if(self->core_logic == nil)
        return 0;
    
    return self->core_logic.myBacking.count;
}
/* This method is required for the "Cell Based" TableView, and is optional for the "View Based" TableView. If implemented in the latter case, the value will be set to the view at a given row/column if the view responds to -setObjectValue: (such as NSControl and NSTableCellView). Note that NSTableCellView does not actually display the objectValue, and its value is to be used for bindings. See NSTableCellView.h for more information.
 */
- (nullable id)tableView:(NSTableView *)tableView objectValueForTableColumn:(nullable NSTableColumn *)tableColumn row:(NSInteger)row
{
    if(tableColumn == nil)
        return nil;
    assert(row>=0);
    if(row < 0)
        return nil;
    NSUInteger urow = row;
    
    if ([[tableColumn identifier] isEqualTo:@"TCIurl"]) {
        return [self->core_logic.myBacking backAt:urow]->remote;
    } else if ([[tableColumn identifier] isEqualTo:@"TCIlocal"]) {
        return [self->core_logic.myBacking backAt:urow]->local;
    } else if ([[tableColumn identifier] isEqualTo:@"Total size"]) {
        return [NSNumber numberWithFloat:[self->core_logic.myBacking backAt:urow]->totalsize];
    } else if ([[tableColumn identifier] isEqualTo:@"TCIreferer"]) {
        return [self->core_logic.myBacking backAt:urow]->referer;
    } else if ([[tableColumn identifier] isEqualTo:@"TCIstatus"]) {
        return [NSNumber numberWithInt:[self->core_logic.myBacking backAt:urow]->status];
    } else if ([[tableColumn identifier] isEqualTo:@"Progression"]) {
        return [NSNumber numberWithFloat:[self->core_logic.myBacking backAt:urow]->progression];
    }
    return @"toto";
}
@end

@implementation SettingsController
-(void)awakeFromNib {

    _defaults = [[NSUserDefaults standardUserDefaults] retain];
    if(@available(macOS 11.0, *)) {
        [_deletaAllAutocompleteButton setHasDestructiveAction:YES];
    } else {
        [_radioBigSur setTitle:[NSString stringWithFormat:@"%@ - available from Big Sur", [_radioBigSur title]]];
        [_radioBigSur setEnabled:NO];
    }
    if(@available(macOS 10.7, *)) {
        
    } else {
        [_radioLion setTitle:[NSString stringWithFormat:@"%@ - available from Lion", [_radioLion title]]];
        [_radioLion setEnabled:NO];
    }
    [self updateState];
}
-(void)windowDidChangeOcclusionState:(NSNotification *)notification {
    if([((NSWindow*)[notification object]) isVisible] == NO)
        return;
    
    _autocompletions = [[_defaults valueForKey:PREFERENCE_autocomplete_copied_sites] copy];
    _changedAutocompletions = [_autocompletions mutableCopy];
    
    [self updateState];
}
-(void)dealloc {
    [_autocompletions release];
    [_changedAutocompletions release];
    [_defaults release];
    
    [super dealloc];
}
-(void)updateState {
    NSURL * url = [_defaults URLForKey:PREFERENCE_default_save_folder];
    [_defaultSavePathTextField setStringValue:[url relativePath]];
    
    [_saveAutocompleteButton setEnabled:![_autocompletions isEqualToArray:_changedAutocompletions]];
    [_deletaAllAutocompleteButton setEnabled:[_changedAutocompletions count] > 0];
    [_deleteRowAutocomplete setEnabled:[[_autocompleteTable selectedRowIndexes] count] > 0];
    [_undoAutocomplete setEnabled:![_autocompletions isEqualToArray:_changedAutocompletions]];
    
    [_autocompleteTable reloadData];
    
    /// Ici ce n'est pas trop grave si rien n'est defini pour cette preference can nil est converti vers 0
    enum APP_STYLE style = (int)[_defaults integerForKey:PREFERENCE_app_style];
    [_radioTiger setState:(style == APP_STYLE_TIGER)];
    [_radioLion setState:(style == APP_STYLE_LION)];
    [_radioBigSur setState:(style == APP_STYLE_BIG_SUR)];
}
- (NSInteger)numberOfRowsInTableView:(NSTableView *)tableView {
    return [_changedAutocompletions count];
}
- (nullable id)tableView:(NSTableView *)tableView objectValueForTableColumn:(nullable NSTableColumn *)tableColumn row:(NSInteger)row {
    return [_changedAutocompletions objectAtIndex:row];
}
- (void)tableViewSelectionDidChange:(NSNotification *)notification {
    [self updateState];
}
-(IBAction)preferencesResetAppPreferences:(id)sender {
    NSArray* keys = [[_defaults dictionaryRepresentation] allKeys];
    int i, ct;
    for (i = 0, ct = (int)[keys count]; i < ct; i++) {
        if([[keys objectAtIndex:i] isEqualTo:PREFERENCE_autocomplete_copied_sites])
            continue;
        [_defaults setValue:nil forKey:[keys objectAtIndex:i]];
    }
    [_defaults synchronize];
    sanitize_save_folder_user_settings();
    [self updateState];
}
-(IBAction)preferencesDeleteAutocomplete:(id)sender {
    [_changedAutocompletions removeAllObjects];
    [self updateState];
}
-(IBAction)deleteRowAutocomplete:(id)sender {
    NSIndexSet* is = [_autocompleteTable selectedRowIndexes];
    [_changedAutocompletions removeObjectsAtIndexes:is];
    [self updateState];
}
-(IBAction)saveAutocomplete:(id)sender {
    [_defaults removeObjectForKey:PREFERENCE_autocomplete_copied_sites];
    
    [_autocompletions release];
    _autocompletions = [_changedAutocompletions copy];
    
    [_defaults setValue:[_autocompletions copy] forKey:PREFERENCE_autocomplete_copied_sites];
    [_defaults synchronize];
    
    [self updateState];
}
-(IBAction)undoAutocomplete:(id)sender {
    [_changedAutocompletions release];
    _changedAutocompletions = [_autocompletions mutableCopy];
    
    [self updateState];
}
-(IBAction)selectDefaultSaveFolder:(id)sender {
    NSOpenPanel* op = [NSOpenPanel openPanel];
    [op setCanChooseFiles:NO];
    [op setCanChooseDirectories:YES];
    [op setAllowsMultipleSelection:NO];
    [op setAccessoryViewDisclosed:YES];

    __block id weakself = self;
    [op beginWithCompletionHandler:^(NSModalResponse result) {
        if(result) {
            NSUserDefaults* defaults = [NSUserDefaults standardUserDefaults];
            [defaults setURL:[op URL] forKey:PREFERENCE_default_save_folder];
            [defaults synchronize];
            sanitize_save_folder_user_settings();
            [weakself updateState];
        }
    }];
}
-(IBAction)setTiger:(id)sender {
    [_defaults setInteger:APP_STYLE_TIGER forKey:PREFERENCE_app_style];
    [_defaults synchronize];
    [self updateState];
    [_cmm changeMainAppearance];
}
-(IBAction)setLion:(id)sender {
    if(@available(macOS 10.7, *)) {
        [_defaults setInteger:APP_STYLE_LION forKey:PREFERENCE_app_style];
        [_defaults synchronize];
    }
    [self updateState];
    [_cmm changeMainAppearance];
}
-(IBAction)setBigsur:(id)sender {
    if(@available(macOS 11.0, *)) {
        [_defaults setInteger:APP_STYLE_BIG_SUR forKey:PREFERENCE_app_style];
        [_defaults synchronize];
    }
    [self updateState];
    [_cmm changeMainAppearance];
}
@end

@implementation MainToolbarDelegate
- (nullable NSToolbarItem *)toolbar:(NSToolbar *)toolbar itemForItemIdentifier:(NSToolbarItemIdentifier)itemIdentifier willBeInsertedIntoToolbar:(BOOL)flag {
    if([itemIdentifier isEqualTo:IDENTIFIER_toolbar_main_separator]) {
        if(g_sep)
            return g_sep;
    }
    
    return nil;
}

@end
NS_ASSUME_NONNULL_END
