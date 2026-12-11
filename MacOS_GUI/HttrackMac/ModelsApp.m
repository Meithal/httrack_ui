//
//  ModelsApp.m
//  HttrackMac
//
//  Created by ivo on 13/02/2026.
//
#if defined(__clang__) /** we are using gcc only to check retrocomp, do not fill the error log with system headers incompatibilities */
#include <Foundation/Foundation.h>

#endif

#include "htscore.h"

#import "retro_comp.h"
#include "ModelsApp.h"

NS_ASSUME_NONNULL_BEGIN

@implementation MyDowloadableFile
+ (instancetype)fromString:(NSString *)name atPath:(NSString *)path createdAt:(NSDate*)date parent:(MyDirectoryElements *)parent{
    MyDowloadableFile * me =[[MyDowloadableFile alloc] init];
    
    if(me) {
        me->_name = [name copy];
        me->_hd_path = [path copy];
        me->_dateCreated = [date retain];
        me->_parent = parent; /// no retain to avoid cycle
        
        me->_downloadAdvancement = -1;
        
    }
    return [me autorelease];
}
-(void) dealloc {
    [_name release];
    [_hd_path release];
    [_dateCreated release];
    
    [super dealloc];
}

-(float)avancement {
    // si progression en direct
    if(_downloadAdvancement != -1)
        return _downloadAdvancement ;
    
    // si deja existant
    if ([[NSFileManager defaultManager] fileExistsAtPath:[self hd_path]])
        _downloadAdvancement = 1;
    
    return _downloadAdvancement;
}
- (NSString *)hd_path {
    return _hd_path;
}
- (NSString *)name {
    return _name;
}
- (NSDate *)dateCreated {
    return _dateCreated;
}
- (BOOL)updateAdvancement:(float)ratio {
    //NSLog(@"me: %@ path: %@ site: %@ ratio: %.2f\n", _name, path, site, ratio);
    float old = _downloadAdvancement;
    _downloadAdvancement = ratio;
    return old != ratio;
}
- (MyDirectoryElements *)parent {
    return _parent;
}

@end

@implementation MyDirectoryElements
+(instancetype) createFromString:(NSString *) name atPath:(NSString*)path atDepth:(int)depth withParent:(nullable MyDirectoryElements *)parent {
    MyDirectoryElements * me =[[MyDirectoryElements alloc] init];
    if(me) {
        me->_name = [name copy];
        me->_hd_path = [path copy];
        me->_directories = [[NSMutableArray alloc] init];
        me->_files = [[NSMutableArray alloc] init];
        me->_depth = depth;
        me->_alternative_icon_path = nil;
        me->_parent = parent; /// No retain to avoid cycles
    }
    return [me autorelease];
}
-(void)dealloc {
    [_name release];
    [_hd_path release];
    [_files release];
    [_directories release];
    [_alternative_icon_path release];
    
    [super dealloc];
}
/// Getters
-(const NSString*) name {
    return _name;
}
-(const NSString*) hd_path {
    return _hd_path;
}
-(const TYPED_CONTAINER(NSMutableArray, MyDirectoryElements *) *) directories {
    return _directories;
}
-(const TYPED_CONTAINER(NSMutableArray, MyDowloadableFile *) *) files {
    return _files;
}
-(const int)depth {
    return _depth;
}
- (NSString*) alternativeIconPath {
    return _alternative_icon_path;
}
- (void) setAlternativeIconPath:(NSString*)path {
    if(_alternative_icon_path != path) {
        [_alternative_icon_path release];
        _alternative_icon_path = [path copy];
    }
}
/// Utilities
- (int) numberOfChildren
{
    int count = 0, i;
    
    count += [[self files] count];
    for(i = 0; i<[[self directories] count]; i++)
        count += [[[self directories] objectAtIndex:i] numberOfChildren];
    
    return count;
}
- (float) completionAdvancement
{
    float completion = 0;
    NSUInteger i, ct;
    
    for (i = 0, ct = [[self files] count]; i < ct; i++) {
        completion += [[[self files] objectAtIndex:i] avancement];
    }
    for(i = 0; i<[[self directories] count]; i++)
        completion += [[[self directories] objectAtIndex:i] completionAdvancement];
    
    return completion;
}
-(float)avancement {
    float completedFiles = [self completionAdvancement];
    int total = [self numberOfChildren];
    if(total <= 0)
        return 1.0;
    return (float)completedFiles / total;
}
- (MyDirectoryElements *)root {
    MyDirectoryElements* root = self;
    while(root->_parent)
        root = root->_parent;
    return root;
}
- (MyDirectoryElements*)parent {
    return _parent;
}
- (NSArray<MyDowloadableFile*>*)filesWithExtension:(NSString*)extension {
    NSMutableArray* arr = [[NSMutableArray alloc] init];
    for (int i = 0; i < [_files count]; i++) {
        if([[[[_files objectAtIndex:i] name] pathExtension] isEqualToString:extension])
            [arr addObject:[_files objectAtIndex:i]];
    }
    
    return [arr autorelease];
}
@end

@implementation MyLinkBidge
@end

@implementation MyLiens
- (instancetype)init
{
    self = [super init];
    if (self) {
        _liensBridge = [[NSMutableArray alloc] init];
    }
    return self;
}
-(void)dealloc {
    [_liensBridge dealloc];
    
    [super dealloc];
}
- (void)updateLiens:(lien_url*)liens total:(int)tot {
    int diff = tot - (int)[_liensBridge count];
    int i;
    for(i = 0; i < diff ; i++) {
        MyLinkBidge* mlb = [[MyLinkBidge alloc] init];
        NSUInteger last = [_liensBridge count];
        
        mlb->remoteUrl = [[NSString stringWithFormat:@"%s%s", liens[last].adr, liens[last].fil] copy];
        mlb->status = [[NSString stringWithFormat:@"%s%s", liens[last].former_adr, liens[last].former_fil] copy];
        mlb->previous = [NSNumber numberWithInt:liens[last].precedent];
        mlb->passe = [NSNumber numberWithInt:liens[last].pass2];
        mlb->depth = [NSNumber numberWithInt:liens[last].depth];
        mlb->retires = [NSNumber numberWithInt:liens[last].retry];
        
        [_liensBridge addObject:mlb];

        [mlb release];
    }
    
}
-(int)count {
    return (int)[_liensBridge count];
}
//-(TYPED_CONTAINER(NSArray,MyLinkBidge*)*)liens {
//    return _liensBridge;
//}
-(MyLinkBidge*)lienAt:(NSUInteger)at {
    return [_liensBridge objectAtIndex:at];
}
@end

@implementation MyBackingBridge
@end

@implementation MyBacking
- (instancetype)init
{
    self = [super init];
    if (self) {
        _backing = [[NSMutableArray alloc] init];
    }
    return self;
}
-(void)dealloc {
    [_backing release];
    
    [super dealloc];
}

-(int)updateOneBacking:(lien_back*)lien {
    NSString*local = [NSString stringWithFormat:@"%s", lien->url_sav];
    BOOL found;
    //todo: make it a hash
    for(NSUInteger i, ct = [_backing count]; i < ct; i++) {
        if([_backing[i]->local isEqualToString:local]) {
            _backing[i]->status = lien->r.statuscode;
            _backing[i]->progression = lien->r.totalsize ? (float)lien->r.size / lien->r.totalsize : 0;
            _backing[i]->totalsize = lien->r.totalsize;
            return (int)i;
        }
    }
    return -1;
}

- (void)updateBacking:(lien_back *)liens total:(int)tot {
    int i;
    if([_backing count] != tot) {
        [_backing removeAllObjects];
        for(i = 0; i < tot; i++) {
            MyBackingBridge * b = [[MyBackingBridge alloc] init];
            [_backing addObject:b];
            [b release];
        }
    }
    
    for(i = 0; i < tot; i++) {
        MyBackingBridge* b = [_backing objectAtIndex:i];
        [b->remote release];
        [b->referer release];
        [b->local release];
        b->remote = [[NSString stringWithFormat:@"%s%s", liens[i].url_adr, liens[i].url_fil] copy];
        b->referer = [[NSString stringWithFormat:@"%s%s", liens[i].referer_adr, liens[i].referer_fil] copy];
        b->local = [[NSString stringWithFormat:@"%s", liens[i].url_sav] copy];
        b->status = liens[i].r.statuscode;
        b->progression = liens[i].r.totalsize ? (float)liens[i].r.size / liens[i].r.totalsize : 0;
        b->totalsize = liens[i].r.totalsize;
    }
}
-(NSUInteger)count {
    return [_backing count];
}
-(MyBackingBridge*)backAt:(NSUInteger)idx {
    return [_backing objectAtIndex:idx];
}
@end

@implementation ModelsApp
+(MyDowloadableFile*)addPathComponents:(TYPED_CONTAINER(NSArray,NSString*)*)comps toArborescence:(MyDirectoryElements *)arbo atCompletePath:(NSString*)complete_path createdAt:(NSDate*)date
{
    MyDirectoryElements * orig = arbo;
    NSString*file = [comps objectAtIndex:[comps count] - 1];
    int i;
    for(i = 0; i < [comps count] - 1; i++) {
        NSString*s = [comps objectAtIndex:i];
        int j;
        for(j =0; j < [[arbo directories] count]; j++) {
            if([[[[arbo directories] objectAtIndex:j] name] isEqualToString:s]) {
                arbo = [[arbo directories] objectAtIndex:j];
                goto directory_found;
            }
        }
        /// directory not found, we must create it
        NSString*path = [[NSURL URLWithString:s relativeToURL:[NSURL URLWithString:[NSString stringWithFormat:@"%@/",[arbo hd_path]]]] path];
        MyDirectoryElements *n =[MyDirectoryElements createFromString:s atPath:path atDepth:[arbo depth] + 1 withParent:arbo];
        [[arbo directories] addObject:n];
        arbo = n;
        
        directory_found:;
        /// Gestion du favicon
        if([file isEqualTo:@"favicon.ico"]) {
            if([arbo alternativeIconPath] == nil)
                [arbo setAlternativeIconPath:complete_path];
        }
    }
    
    MyDowloadableFile* f = [MyDowloadableFile fromString:file atPath:complete_path createdAt:date parent:arbo];
    /// Cas special où on veut juste creer un dossier, sans aucun fichier
    if([file isEqualToString:@"."])
        goto file_found;
    
    for(i = 0; i < [[arbo files] count] ; i++) {
        if([[[[arbo files] objectAtIndex:i] name] isEqualToString:file]) {
            f = [[arbo files] objectAtIndex:i];
            goto file_found;
        }
    }
    /// file not found, we must create it
    [[arbo files] addObject:f];
//    f = [ModelsApp addFile:file toArborescence:arbo sittingAtCompletePath:complete_path createdAt:date];

    file_found:;
    
    return f;
}
+(id<YTPavancement>)fromPath:(NSString*)path inArbo:(MyDirectoryElements *)arbo {
    NSString*rel = [NSString stringWithUTF8String:[path UTF8String] + [[arbo hd_path] length]+1];
    NSURL* url = [NSURL URLWithString:rel];
    return [ModelsApp addPathComponents:[url pathComponents] toArborescence:arbo atCompletePath:path createdAt:[NSDate date]];
}
@end

NS_ASSUME_NONNULL_END
