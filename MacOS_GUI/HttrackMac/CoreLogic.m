//
//  CoreLogic.m
//  HttrackMac
//
//  Created by ivo on 13/02/2026.
//
#include <printf.h>

#if defined(__clang__) /** we are using gcc only to check compatibility with objective-c v1, do not fill the error log with system headers incompatibilities */
#import <Foundation/Foundation.h>
#endif

#import "htscore.h"

#import "retro_comp.h"
#import "ModelsApp.h"

#import "CoreLogic.h"

NS_ASSUME_NONNULL_BEGIN

/// Notre domaine d'erreurs
NSErrorDomain const MacHttrackErrors = @"com.github.meithal";

/// Clés de préférences
NSString *PREFERENCE_autocomplete_copied_sites = @"httpack_autocomplete_copied_sites";
NSString *PREFERENCE_default_save_folder = @"httpack_default_save_folder";
NSString *PREFERENCE_app_style = @"httpack_app_style";

/// Notifications
NSNotificationName MyNotificationFileAdded = @"MyNotificationFileAdded";


static CoreLogic* s_logic;

/// Permet de s'assurer que `preference_default_save_folder` soit jamais nil
void sanitize_save_folder_user_settings(void) {
    NSUserDefaults* defaults = [NSUserDefaults standardUserDefaults];

    if([defaults URLForKey:PREFERENCE_default_save_folder] == nil) {
        [defaults
         setURL:[NSURL URLWithString:@"Mirrored Websites/"
                relativeToURL:[[[NSFileManager defaultManager] URLsForDirectory:NSDocumentDirectory inDomains:NSUserDomainMask] firstObject]
         ]
         forKey:PREFERENCE_default_save_folder];
    }
}

#pragma mark -
#pragma mark fonctions bridge httrack
static int __cdecl my_loop(t_hts_callbackarg * carg, httrackp * opt, lien_back * back,
                           int back_max, int back_index, int lien_n, int lien_tot, int stat_time, hts_stat_struct * stats) {
    // appelé à chaque boucle de HTTrack, permet d'arreter un telechargement
    // si besoin
    
    //printf("loop lien :%s \n");
    [[NSOperationQueue mainQueue] addOperationWithBlock:^{
        assert(s_logic);
        if(!s_logic)
            return;

        //httrackp * opt = [logic httrack_opt];
        
        if(!opt)
            return;

        if(opt->state.stop && [s_logic state] == CORELOGIC_STATE_STOPPED)
            return;

        enum CoreLogicState old_state = [s_logic state];
        if(opt) {
            if(opt->state.stop) {
                if(old_state != CORELOGIC_STATE_STOPPED)
                    [[s_logic delegate] coreLogicDownloadDidStop:s_logic];
                [s_logic setState:CORELOGIC_STATE_STOPPED];
            }
            else if(opt->state._hts_setpause) {
                if(old_state != CORELOGIC_STATE_PAUSED)
                    [[s_logic delegate] coreLogicDownloadDidPause:s_logic];
                [s_logic setState:CORELOGIC_STATE_PAUSED];
            } else {
                if(old_state != CORELOGIC_STATE_RUNNING)
                    [[s_logic delegate] coreLogicDownloadWillStart:s_logic];
                [s_logic setState:CORELOGIC_STATE_RUNNING];
            }
        }
        
        if([s_logic loopCallback]) { // met a jour l'affichage des stats
            [[s_logic objCallback] performSelector:[s_logic loopCallback] withObject:(id)stats];
        }
        
        if([s_logic avancementCallback]) { // met a jour l'affichage des stats
            [[s_logic objCallback] performSelector:[s_logic avancementCallback] withObject:[DownloadAvancement withN:lien_n max:lien_tot siteName:[s_logic website_url]]];
        }
        
        /// met a jour les avancements
        if(back) {
            BOOL changed = NO;
            NSURL * default_url = [[NSUserDefaults standardUserDefaults] URLForKey:PREFERENCE_default_save_folder];

            for(int i = 0; i < back_max; i++) {
                if(back[i].r.soc == INVALID_SOCKET)
                    continue;
                if(back[i].r.totalsize <= 0)
                    continue;
                
                if(strlen(back[i].url_sav) < opt->path_log.length_)
                    continue; /// on ne met pas a jour les fichiers qui ne seront pas sauvegardés sur le disque
                
                if([[[NSString stringWithUTF8String:back[i].url_sav] pathExtension] isEqualToString:@"delayed"])
                    continue;

                float ratio = (float)back[i].r.size / back[i].r.totalsize; /// division par 0 verifiee plus haut
                NSArray<NSString*>* components = [[NSString stringWithUTF8String:(char*)back[i].url_sav+opt->path_log.length_] pathComponents];
                TYPED_CONTAINER(NSArray,NSString*)* components2 = [[NSString stringWithUTF8String:(char*)back[i].url_sav+[[default_url path] lengthOfBytesUsingEncoding:NSUTF8StringEncoding]+1] pathComponents]; // +1 car le / terminal du dossier n'est pas stocké par NSURL

                struct tm buffer;
                struct tm *tm_s = convert_time_rfc822(&buffer, back[i].r.lastmodified);
                time_t t = mktime(tm_s);
                NSDate* nsd = [[NSDate alloc] initWithTimeIntervalSince1970:t];
                
                MyDowloadableFile* f = [ModelsApp addPathComponents:components2 toArborescence:[s_logic websites] atCompletePath:[NSString stringWithUTF8String:back[i].url_sav] createdAt:[nsd autorelease]];
                
                changed = [f updateAdvancement:ratio];
            }
            if(changed)
                [[s_logic delegate] coreLogicPageAdded:s_logic lien:@""]; // sert juste a refresh le outlineView
            
            [s_logic.myBacking updateBacking:back total:back_max];
            [s_logic.myLiens updateLiens:*opt->liens total:opt->lien_tot];
            [[s_logic delegate] coreLogicUpdateLinks:s_logic links:back total:back_max];

        }
    }];
    
    [[NSOperationQueue mainQueue] waitUntilAllOperationsAreFinished];
    
    if(CALLBACKARG_PREV_FUN(carg, loop) != NULL) {
        return CALLBACKARG_PREV_FUN(carg, loop)(CALLBACKARG_PREV_CARG( carg), opt, back, back_max, back_index, lien_n, lien_tot, stat_time, stats);
    }
    
    if(opt->state.stop)  /// evite de rester bloqué dans htsparse.c hts_mirror_process_user_interaction()
        return 0;

    return 1;
}

static void __cdecl my_filesave(t_hts_callbackarg * carg, httrackp * opt, const char *file) {
    // Appellé après avoir sauvegardé un fichier, tend a sauvegarder des fichiers temporaires avec un avancement inexact
    return;
    
    if(0)
    printf("TOTO my_filesave %s\n", file);
    
    NSURL * default_url = [[NSUserDefaults standardUserDefaults] URLForKey:PREFERENCE_default_save_folder];

    TYPED_CONTAINER(NSArray,NSString*)* components = [[NSString stringWithUTF8String:(char*)file+opt->path_log.length_] pathComponents];
    TYPED_CONTAINER(NSArray,NSString*)* components2 = [[NSString stringWithUTF8String:(char*)file+[[default_url path] lengthOfBytesUsingEncoding:NSUTF8StringEncoding]+1] pathComponents]; // +1 car le / terminal du dossier n'est pas stocké par NSURL
    NSString *sfile = [NSString stringWithUTF8String:file];
    
    //[default_url relative]

    if([components2 count] < 3)
        return; /// on veut pas sauvegarder les fichiers d'intendance qui se trouvent a la racine
    
    [[NSOperationQueue mainQueue] addOperationWithBlock:^{

        assert(s_logic);
        NSError*error;
        NSDate* createdAt = [[[NSFileManager defaultManager] attributesOfItemAtPath:[NSString stringWithCString:file encoding:NSUTF8StringEncoding] error:&error] valueForKey:NSFileCreationDate];

        MyDowloadableFile* f = [ModelsApp addPathComponents:components2 toArborescence:s_logic.websites atCompletePath:sfile createdAt:createdAt];
        
        [f updateAdvancement:1];

        [[s_logic delegate] coreLogicPageAdded:s_logic lien:sfile];
    }];

    [[NSOperationQueue mainQueue] waitUntilAllOperationsAreFinished];
    
    if(CALLBACKARG_PREV_FUN(carg, filesave) != NULL) {
        CALLBACKARG_PREV_FUN(carg, filesave)(CALLBACKARG_PREV_CARG(carg), opt, file);
    }
}

static void my_filesave2(t_hts_callbackarg * carg, httrackp * opt, const char *adr,
     const char *file, const char *sav, int is_new, int is_modified, int not_updated) {
    // Appellé avant de sauvegarder un fichier
    
    //printf("TOTO my_filesave2 adr: %s file: %s sav: %s is new %d is modified %d not updated %d\n", adr, file, sav, is_new, is_modified, not_updated);
    
    
    if(CALLBACKARG_PREV_FUN(carg, filesave2) != NULL) {
        CALLBACKARG_PREV_FUN(carg, filesave2)(CALLBACKARG_PREV_CARG(carg), opt, adr, file, sav, is_new, is_modified, not_updated);
    }
}

static int my_end(t_hts_callbackarg * carg, httrackp * opt) {
    if(0) printf("TOTO my_end\n");
    
    [[NSOperationQueue mainQueue] addOperationWithBlock:^{
        if([s_logic avancementCallback]) { // met a jour l'affichage des stats
            [[s_logic objCallback] performSelector:[s_logic avancementCallback] withObject:[DownloadAvancement withN:opt->lien_tot max:opt->lien_tot siteName:[s_logic website_url]]];
        }
    }];
    
    /* call parent functions if multiple callbacks are chained. you can skip this part, if you don't want previous callbacks to be called. */
    if (CALLBACKARG_PREV_FUN(carg, end) != NULL) {
      /* status is ok on our side, return other callabck's status */
      return CALLBACKARG_PREV_FUN(carg, end)(CALLBACKARG_PREV_CARG(carg), opt);
    }

    return 1;
}

static int my_linkdetected(t_hts_callbackarg * carg, httrackp * opt, char *link) {
    if(0) printf("TOTO my_linkdetected %s\n", link);
    
    if (CALLBACKARG_PREV_FUN(carg, linkdetected) != NULL) {
      /* status is ok on our side, return other callabck's status */
      return CALLBACKARG_PREV_FUN(carg, linkdetected)(CALLBACKARG_PREV_CARG(carg), opt, link);
    }

    return 1;
}

/** A la fin du telechargement d'un  lien, certains telechargements finissent avant d'arriver dans la loop, ce qui affiche des téléchargements incomplets. */
static int my_xfrstatus(t_hts_callbackarg * carg, httrackp * opt, lien_back* back) {
    // TODO: SI 404, ou 500, etc, le signaler dans l'UI
//    if(back->r.soc == INVALID_SOCKET)
//        goto end;
    if(back->r.totalsize <= 0)
        goto end;
    
    if(strlen(back->url_sav) < opt->path_log.length_)
        goto end; /// on ne met pas a jour les fichiers qui ne seront pas sauvegardés sur le disque
    
    NSString* local_file =[NSString stringWithUTF8String:back->url_sav];
    
    if([[local_file pathExtension] isEqualToString:@"delayed"])
        goto end;

    float ratio = (float)back->r.size / back->r.totalsize; /// division par 0 verifiee plus haut
    NSArray<NSString*>* components = [[NSString stringWithUTF8String:(char*)back->url_sav+opt->path_log.length_] pathComponents];
    
    NSURL * default_url = [[NSUserDefaults standardUserDefaults] URLForKey:PREFERENCE_default_save_folder];
    TYPED_CONTAINER(NSArray,NSString*)* components2 = [[NSString stringWithUTF8String:(char*)back->url_sav+[[default_url path] lengthOfBytesUsingEncoding:NSUTF8StringEncoding]+1] pathComponents]; // +1 car le / terminal du dossier n'est pas stocké par NSURL

    struct tm buffer;
    struct tm *tm_s = convert_time_rfc822(&buffer, back->r.lastmodified);
    time_t t = mktime(tm_s);
    NSDate* nsd = [[NSDate alloc] initWithTimeIntervalSince1970:t];
    NSString* path = [NSString stringWithUTF8String:back->url_sav];
    
    MyDowloadableFile* f = [ModelsApp addPathComponents:components2 toArborescence:[s_logic websites] atCompletePath:path createdAt:[nsd autorelease]];
    
    [s_logic.myBacking updateOneBacking:back];
    [s_logic.myLiens updateLiens:*opt->liens total:opt->lien_tot];
    
    [[NSOperationQueue mainQueue] addOperationWithBlock:^{
        BOOL changed = NO;

        changed = [f updateAdvancement:ratio];
        if(changed)
            [[s_logic delegate] coreLogicPageAdded:s_logic lien:path]; // sert juste a refresh le outlineView
        
        [[s_logic delegate] coreLogicUpdateLinks:s_logic links:back total:-1];
        
        [[NSNotificationCenter defaultCenter] postNotificationName:MyNotificationFileAdded object:f];
    }];
end:
    if(CALLBACKARG_PREV_FUN(carg, xfrstatus))
        return CALLBACKARG_PREV_FUN(carg, xfrstatus)(CALLBACKARG_PREV_CARG(carg), opt, back);
    
    return 1;
}

#pragma mark -
#pragma mark fonction coeur de metier
/**
 Construit une arborescence de site a partir des fichiers existants dans le system
A eviter car ca contient des meta fichiers de httrack.
 */
void parseDirectoriesRecurse(MyDirectoryElements * dir, NSURL * adress);
void parseDirectoriesRecurse(MyDirectoryElements * dir, NSURL * adress)
{
    NSDirectoryEnumerator * dirEn = [[NSFileManager defaultManager] enumeratorAtPath:[adress path]];
    
    NSString * file;
    while ((file = [dirEn nextObject])) {
        [dirEn skipDescendants];
        BOOL isDir = NO;
        if([[NSFileManager defaultManager] fileExistsAtPath:[[adress path] stringByAppendingPathComponent:file] isDirectory:&isDir])
        {
            NSDate * created_at;
            NSError* err;
            [adress getResourceValue:&created_at forKey:NSURLCreationDateKey error:&err];

            NSURL * default_url = [[NSUserDefaults standardUserDefaults] URLForKey:PREFERENCE_default_save_folder];

            if(isDir) {
                NSString* ap = [adress path];
                TYPED_CONTAINER(NSArray,NSString*)* comps = [[NSURL URLWithString:[NSString stringWithFormat:@"%s/.", [[adress path] UTF8String]+[[default_url path] length]+1]] pathComponents]; // +1 car le / terminal du dossier n'est pas stocké par NSURL

                parseDirectoriesRecurse([[ModelsApp addPathComponents:comps toArborescence:[dir root] atCompletePath:ap createdAt:created_at] parent], [adress URLByAppendingPathComponent:file]);
//                parseDirectoriesRecurse([ModelsApp addDirectory:file toArborescene:dir], [adress URLByAppendingPathComponent:file]);
            } else {
                NSString* ap = [[adress path] stringByAppendingFormat:@"/%@", file];
                TYPED_CONTAINER(NSArray,NSString*)* comps = [[NSURL URLWithString:[NSString stringWithFormat:@"%s/%@", [[adress path] UTF8String]+[[default_url path] length]+1, file]] pathComponents]; // +1 car le / terminal du dossier n'est pas stocké par NSURL
                [ModelsApp addPathComponents:comps toArborescence:[dir root] atCompletePath:ap createdAt:created_at];
//                [ModelsApp addFile:file toArborescence:dir sittingAtCompletePath:[[adress path] stringByAppendingPathComponent:file] createdAt:createdAt];
            }
        }
    }
}

/**
 Construit une arborescence de site a partir des fichiers indiqués par httrack.
 */
void buildDirTreeFromHttrack(MyDirectoryElements * dir, NSURL * adress) {
    // TODO: implementer a partir de hts_buildtopindex()
}


#pragma mark -
#pragma mark CoreLogic
@implementation CoreLogic
-(id)init{
    self = [super init];
    
    if (self) {
        s_logic = self;

        _state = CORELOGIC_STATE_STOPPED;
        _my_liens = [[MyLiens alloc] init]; // init: s'assure que le pointeur interne est a NULL
        _my_backing = [[MyBacking alloc] init]; // init: s'assure que le pointeur interne est a NULL
        
        sanitize_save_folder_user_settings();
        [self setDefaultAutocomplete];
    }
    
    return self;
}
- (void)dealloc
{
    [self stopMirror];
    
    hts_free_opt(_httrack_opt);
    [_websites release];
    [_my_liens release];
    [_my_backing release];
    [self->_website_url release];
    
    [super dealloc];
}
-(void)setDelegate:(nullable NSObject<CoreLogicDelegate>*)newDelegate {
    _delegate = newDelegate;
}
-(NSObject<CoreLogicDelegate>*)delegate {
    return _delegate;
}
-(void)setAvancementCallback:(nullable SEL) callback {
    _avancementCallback = callback;
}
-(SEL)avancementCallback {
    return _avancementCallback;
}
-(void)setLoopCallback:(nullable SEL) callback withObject:(nullable id) obj {
    _loopCallback = callback;
    _objCallback = obj;
}
-(SEL)loopCallback {
    return _loopCallback;
}
-(id)objCallback {
    return _objCallback;
}
-(nullable httrackp*)httrack_opt {
    return _httrack_opt;
}
-(nullable NSString*) website_url {
    return  _website_url;
}
#pragma mark initHttrack
-(void)initHttrack:(NSString*)url {
    [self setLogLevel:CORELOGIC_LOG_NONE];
    
    hts_init(); // ensure that openSSLctx is initialized
    
    if(_httrack_opt != nil)
        hts_free_opt(_httrack_opt);
    _httrack_opt = hts_create_opt();
    _httrack_opt->makeindex = 1;  // devrait construire un index de pages, mais ne semble pas
    _httrack_opt->makestat = 1;
    _httrack_opt->maketrack = 1;
    _httrack_opt->maxsoc = 2;
    _httrack_opt->timeout = 15;
    // fonctionner
    _httrack_opt->delete_old = 0;  // dans une arbo flat, supprimer anciens fichiers correspond
    _httrack_opt->log = stdout;
    _httrack_opt->errlog = stderr;
    _httrack_opt->flush = 1;
    _httrack_opt->debug = LOG_ERROR;
//    _httrack_opt->debug = LOG_DEBUG;
    /// profondeur liens externes
    _httrack_opt->extdepth = 1;
    _httrack_opt->nearlink = 1;
    _httrack_opt->maxrate = -1; // inutile de monopoliser un socket plus longtemps que necessaire
#if HTTRACK_WANT_VERBOSE
    _httrack_opt->debug = LOG_TRACE;
    _httrack_opt->verbosedisplay = 1;
    _httrack_opt->parsedebug = 1;
    //_httrack_opt->urlhack = 0;
#endif
    
    // On recupere le HOME sur mac
    NSUserDefaults* defaults = [NSUserDefaults standardUserDefaults];
    NSURL * default_url = [defaults URLForKey:PREFERENCE_default_save_folder];
    NSString* fpath =[[[[default_url path] stringByAppendingString:@"/"] stringByAppendingString:url] stringByAppendingString:@"/"];

    StringMemcpy(_httrack_opt->path_html, [fpath UTF8String], [fpath length]);
    StringCopyS(_httrack_opt->path_log, _httrack_opt->path_html);
    StringCopyN(_httrack_opt->path_html_utf8, StringBuff(_httrack_opt->path_html), StringLength(_httrack_opt->path_html));
    
//    htswrap_add(_httrack_opt, "loop", my_loop);
//    htswrap_add(_httrack_opt, "save-file", my_filesave);
//    htswrap_add(_httrack_opt, "save-file2", my_filesave2);
//    htswrap_add(_httrack_opt, "end", my_end);
//    htswrap_add(_httrack_opt, "link-detected", my_linkdetected);
    
    CHAIN_FUNCTION(_httrack_opt, loop, my_loop, NULL);
    CHAIN_FUNCTION(_httrack_opt, filesave, my_filesave, NULL);
    CHAIN_FUNCTION(_httrack_opt, filesave2, my_filesave2, NULL);
    CHAIN_FUNCTION(_httrack_opt, end, my_end, NULL);
    CHAIN_FUNCTION(_httrack_opt, linkdetected, my_linkdetected, NULL);
    CHAIN_FUNCTION(_httrack_opt, xfrstatus, my_xfrstatus, NULL);
    
    //cache_back cache;
    //cache_init(&cache, _httrack_opt);

    int i;
    for(i = 0; i < _httrack_opt->lien_tot; i++) {
        printf("%s\n", _httrack_opt->liens[i]->sav);
    }
}
-(MyDirectoryElements *) websites
{
    if(_websites == nil) {
        _websites = [[MyDirectoryElements createFromString:@"racine" atPath:[[[NSUserDefaults standardUserDefaults] URLForKey:PREFERENCE_default_save_folder]path] atDepth:0 withParent:nil] retain];
        [self indexOfDownloadedSites:_websites];
    }
    
    return _websites;
}
#pragma mark Lance Telechargement
-(void)dowloadSite:(NSString*) url onError:(void (^)(NSString *, NSErrorDomain, NSInteger code)) onError
{
    if(_httrack_opt != nil)
        return;
    
    self->_website_url = [url copy];
    [self initHttrack:url];
    
    NSBlockOperation * operation = [NSBlockOperation blockOperationWithBlock:^{
        int status = httpmirror([url UTF8String], _httrack_opt);
        
        _httrack_opt->state._hts_in_mirror = 0;
        
        hts_buildtopindex(_httrack_opt, StringBuff(_httrack_opt->path_html), StringBuff(_httrack_opt->path_bin));
        
        NSString * description = nil;
        switch(_httrack_opt->state.exit_xh) {
            case 0:
            case 1:
                // arret demandé par l'utilisateur, ne rien faire
                break;
            case -1:
                description = [NSString stringWithFormat: NSLocalizedString(@"Disk error (%d)", @"When httrack signals hard drive error"), _httrack_opt->state.exit_xh];
                break;
            case 2:
                description = [NSString stringWithFormat: NSLocalizedString(@"Couldn't connect (%d)", @"When httrack signals network error"), _httrack_opt->state.exit_xh];
                break;
        }
        if(description)
            [[NSOperationQueue mainQueue] addOperationWithBlock:^{
                onError(description, MacHttrackErrors, NSURLErrorBadURL);
            }];
        
        hts_free_opt(_httrack_opt);
        htsthread_wait();             /* wait for pending threads */
        hts_uninit();
        
        _httrack_opt = nil;
        
        /// send a notification that the download is finished
        NSUserNotification* note = [[NSUserNotification alloc] init];
        note.title = [NSString stringWithFormat:@"Téléchargement de %@ terminé.", url];
        [[NSUserNotificationCenter defaultUserNotificationCenter] deliverNotification: note];
        
        [[NSOperationQueue mainQueue] addOperationWithBlock:^{
            [_delegate coreLogicDownloadDidStop:self];
        }];
    }];
    
    NSOperationQueue * queue = [[NSOperationQueue alloc] init];
    [queue setName:@"Httrack download queue"];
    
    [_delegate coreLogicDownloadWillStart:self]; // our delegate callback
    
    [operation setName:@"Httrack download operation"];
    
    [queue addOperation:operation];

    //[operation autorelease];
    [queue autorelease];
}
-(TYPED_CONTAINER(NSArray,NSString*)*)sitesOnHardDrive
{
    NSMutableArray* arr = [[NSMutableArray alloc] init];
    
    NSUserDefaults* defaults = [NSUserDefaults standardUserDefaults];
    NSURL * url = [defaults URLForKey:PREFERENCE_default_save_folder];
    
    NSFileManager* fm = [NSFileManager defaultManager];
    NSDirectoryEnumerator * dirEn = [fm enumeratorAtPath:[url path]];
    
    NSString * file;
    while ((file = [dirEn nextObject])) {
        [dirEn skipDescendants];
        BOOL isDir = NO;
        if([fm fileExistsAtPath:[[url path] stringByAppendingPathComponent:file] isDirectory:&isDir] && isDir)
        {
            if([fm fileExistsAtPath:[[[url path] stringByAppendingPathComponent:file] stringByAppendingPathComponent:@"index.html"]]) {
                [arr addObject:file];
            }
        }
    }
    
    return [arr autorelease];
}
-(void)indexOfDownloadedSites:(MyDirectoryElements *) arbo
{
    NSUserDefaults* defaults = [NSUserDefaults standardUserDefaults];
    NSURL * url = [defaults URLForKey:PREFERENCE_default_save_folder];
    
    for (NSString* dir in self.sitesOnHardDrive) {
//        NSString *dir = [arr objectAtIndex:0];
//        NSDate* date = [arr objectAtIndex:1];
        NSDate * created_at;
        NSError* err;
        [[url URLByAppendingPathComponent:dir] getResourceValue:&created_at forKey:NSURLCreationDateKey error:&err];
        
        NSString* ap = [[url path] stringByAppendingFormat:@"/%@/.", dir];
        TYPED_CONTAINER(NSArray,NSString*)* comps = [[NSString stringWithFormat:@"%@/.", dir] pathComponents]; // +1 car le / terminal du dossier n'est pas stocké par NSURL
        parseDirectoriesRecurse([[ModelsApp addPathComponents:comps toArborescence:arbo atCompletePath:ap createdAt:created_at] parent], [url URLByAppendingPathComponent:dir]);
//        parseDirectoriesRecurse([ModelsApp addDirectory:dir toArborescene:arbo], [url URLByAppendingPathComponent:dir]);
    }
    return;
}
-(void)pauseMirror:(int)p {
    hts_setpause(_httrack_opt, p);
}
-(void)stopMirror {
    hts_request_stop(_httrack_opt, 0);
}
-(enum CoreLogicState) state {
    return _state;
}
-(void)setState:(enum CoreLogicState)state {
    _state = state;
}
-(enum CoreLogicLogLevel) logLevel {
    return _log_level;
}
-(void)setLogLevel:(enum CoreLogicLogLevel)logLevel {
    _log_level = logLevel;
}
- (MyLiens *)myLiens {
    return _my_liens;
}
- (MyBacking *)myBacking {
    return _my_backing;
}
-(void)setDefaultAutocomplete {
    NSUserDefaults* defaults = [NSUserDefaults standardUserDefaults];
    NSArray* autocomp = [defaults arrayForKey:PREFERENCE_autocomplete_copied_sites];
    
    NSMutableOrderedSet* ms = [NSMutableOrderedSet orderedSetWithArray:autocomp];
    [ms addObjectsFromArray:self.sitesOnHardDrive];
    
    [defaults setObject:[ms array] forKey:PREFERENCE_autocomplete_copied_sites];

}
@end

@implementation DownloadAvancement
+(instancetype) withN:(double)n max:(double)max siteName:(NSString*)name; {
    DownloadAvancement* da = [[DownloadAvancement alloc] init];
    if(!da)
        return nil;
    da->lien_n = n;
    da->lien_max = max;
    da->site_name = name;
    return [da autorelease];
}
@end


NS_ASSUME_NONNULL_END
