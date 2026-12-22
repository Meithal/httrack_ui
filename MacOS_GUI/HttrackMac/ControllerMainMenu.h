NS_ASSUME_NONNULL_BEGIN

enum {
    HTR_CONTROL_PLAY = 0,
    HTR_CONTROL_PAUSE,
    HTR_CONTROL_STOP,
    HTR_CONTROL_UNDO,
    HTR_CONTROL_REDO,
};
@class ProjectsOutlineView;
@class MonContenuPreview;
@class BackingDataSource;
/**
 Notre "controlleur" qui fait l'interface entre l'UI et la logique+données
 */
@interface ControllerMainMenu : NSObject<CoreLogicDelegate, NSDrawerDelegate, NSWindowDelegate>
{
    //IBOutlet AppDelegate *_AppDelegate;
    IBOutlet CoreLogic* _logic;
    IBOutlet NSWindow* _myParentWindow;
    
    enum APP_STYLE {
        APP_STYLE_TIGER,
        APP_STYLE_LION, /// view based tables and outlines
        APP_STYLE_BIG_SUR, /// splitviewcontroller instead of drawers
    } _style;

    /// La partie gauche avec le listing des projets
    IBOutlet NSScrollView* _projectsOutlineScrollView;
    IBOutlet ProjectsOutlineView * _projectsOutlineView;
    NSDrawer *_drawerProjets;
    /// La gestion du panel projets via NSSplitViewController
    NSSplitViewController* _mainSplitViewController;
    NSViewController* _sidebarvc;
    NSViewController* _centervc;
    IBOutlet NSToolbar* _toolbar;
    
    /// Le bouton de dowload en bas a droite (redondant?)
    IBOutlet NSButton* _downloadButton;
    /// Les meme boutons mais dans la toolbar
    IBOutlet NSSegmentedControl* _playpausestopControl;
    IBOutlet NSTextField *_httrSiteUrl;
    
    /// panel de statistiques generales
    IBOutlet NSPanel* _httrackStatsPanel;

    IBOutlet NSTextField* _httrTotalRecvLabel;
    IBOutlet NSTextField* _httrTotalBytesWrittenLabel;
    IBOutlet NSTextField* _httrTimeStartLabel;
    IBOutlet NSTextField* _httrTotalUnpackedReceivedLabel;
    IBOutlet NSTextField* _httrTotalPackedReceivedLabel;
    IBOutlet NSTextField* _httrTotalPackedFilesLabel;
    IBOutlet NSTextField* _httrTotalWrittenFilesLabel;
    IBOutlet NSTextField* _httrTotalUpdatedFilesLabel;
    IBOutlet NSTextField* _httrTotalBackgroundFilesLabel;
    IBOutlet NSTextField* _httrTotalSockRequestsLabel;
    IBOutlet NSTextField* _httrTotalSocksAllocatedLabel;
    IBOutlet NSTextField* _httrTotalSocksLabel;
    IBOutlet NSTextField* _httrTotalErrorsLabel;
    IBOutlet NSTextField* _httrTotalFrontErrorsLabel;
    IBOutlet NSTextField* _httrTotalWarningsLabel;
    IBOutlet NSTextField* _httrTotalInfosLabel;
    IBOutlet NSTextField* _httrTotalBackgroundAnticLabel;
    IBOutlet NSTextField* _httrTotalTransferedLabel;
    IBOutlet NSTextField* _httrRateLabel;
    IBOutlet NSTextField* _httrLastConnectLabel;
    IBOutlet NSTextField* _httrLastRequestLabel;
    
    IBOutlet NSImageView* _httrFavicon;
    IBOutlet NSTextField* _httrSiteName;
    
    /// Preview central
    IBOutlet MonContenuPreview* _contenuPreview;
    
    /// Section des drawers
    
    ///Le drawer qui affiche les stats de téléchargement
    NSDrawer * _drawerLiens;
    IBOutlet NSView * _viewDrawerLiens;
    IBOutlet NSButton* _liensDrawerButton;
    IBOutlet NSTableView* _tableBacking;
    IBOutlet NSTableView* _tableLiens;
    IBOutlet NSSplitView* _splitLiens;
    IBOutlet NSButton* _splitOrientationChanger;
    IBOutlet NSButton* _detachButton;
    
    ///Le panel alternatif pour les stats de téléchargement
    IBOutlet NSPanel* _downloadStatsPanel;
    BOOL _isDownloadsStatsPanelClosing;
        
    /// boutons barre du bas
    IBOutlet NSTextField* _nbSockets;
    IBOutlet NSStepper* _stepperSockets;
    
    /// Barre d'avancement du téléchargement
    IBOutlet NSProgressIndicator* _progressGlobal;
    IBOutlet NSTextField* _progressLabel;
}
-(void)updateGlobalStats:(hts_stat_struct *) stats;
-(void)updateState;
-(ProjectsOutlineView*)projectsOutlineView;
-(MonContenuPreview*) contenuPreview;
-(void)changeWindowSubtitle:(NSString*)newSubtitle;
-(void)changeMainAppearance;
/// Getters
-(NSTextField *)httrSiteUrl;
@end

@interface ProjectsDataSource: NSObject<NSOutlineViewDataSource, NSOutlineViewDelegate>
{
    IBOutlet CoreLogic* _logic;
    NSIndexSet* _current_selection;
}
-(NSIndexSet*)selection;
@end
@interface ProjectsDataSourceLion: ProjectsDataSource {}
@end
@interface ProjectsDataSourceTiger: ProjectsDataSource {}
@end
@interface ProjectsOutlineView: NSOutlineView<NSMenuItemValidation>
{
    IBOutlet ControllerMainMenu* _mainController;
    IBOutlet ProjectsDataSource* _delegate;
    IBOutlet ProjectsDataSourceTiger* _tiger_delegate;
    IBOutlet ProjectsDataSourceLion* _lion_delegate;
}
-(ControllerMainMenu*)mainController;
-(void)switchTo:(enum APP_STYLE)style;
@end

@interface MonContenuPreview: NSView<WKUIDelegate, WKNavigationDelegate> {
    NSColor* _fond;
    IBOutlet CoreLogic* _logic;
    float _zoom_vignettes;
    IBOutlet NSSlider* _vignetteSize;
    NSString*_chemin;
    NSView* _vignettes_view;
//    NSUndoManager* _undo_manager;
    IBOutlet NSSegmentedControl*_undoredo;
    IBOutlet NSControl*_home;
    BOOL _isFullHeight;
}
-(void)mainChangePreview:(NSString*)chemin;
-(IBAction)zoomVignettes:(id)sender;
@end

@interface MyToolbarStatsButton: NSToolbarItem<NSWindowDelegate> {}
@end

/// Les stats de httrack (backing)
@interface BackingDataSource: NSObject<NSTableViewDataSource, NSTableViewDelegate>
{
    IBOutlet CoreLogic* core_logic;
}
@end

/// Les stats de httrack (juste les liens, sans http, networking)
@interface LiensDataSource: NSObject<NSTableViewDataSource, NSTableViewDelegate>
{
    IBOutlet CoreLogic* core_logic;
}
@end

@interface SettingsController: NSObject<NSTableViewDataSource, NSTableViewDelegate, NSWindowDelegate> {
    NSUserDefaults *_defaults;
    
    IBOutlet ControllerMainMenu* _cmm;
    
    IBOutlet NSTextField* _defaultSavePathTextField;
    
    NSArray* _autocompletions;
    NSMutableArray* _changedAutocompletions;
    
    IBOutlet NSButton* _radioTiger;
    IBOutlet NSButton* _radioLion;
    IBOutlet NSButton* _radioBigSur;
    
    IBOutlet NSButton* _deletaAllAutocompleteButton;
    IBOutlet NSButton* _saveAutocompleteButton;
    IBOutlet NSButton* _deleteRowAutocomplete;
    IBOutlet NSButton* _undoAutocomplete;
    IBOutlet NSTableView* _autocompleteTable;
}
-(void)updateState;
@end

@interface MainToolbarDelegate: NSObject <NSToolbarDelegate>
@end
NS_ASSUME_NONNULL_END
