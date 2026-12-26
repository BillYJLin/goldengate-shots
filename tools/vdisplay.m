// 開一個 2x 的虛擬螢幕並設成主螢幕，讓截圖有 Retina 解析度
#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
@interface CGVirtualDisplayMode : NSObject
- (instancetype)initWithWidth:(NSUInteger)w height:(NSUInteger)h refreshRate:(double)r;
@end
@interface CGVirtualDisplaySettings : NSObject
@property(retain) NSArray *modes; @property unsigned int hiDPI;
@end
@interface CGVirtualDisplayDescriptor : NSObject
@property(retain) dispatch_queue_t queue; @property(retain) NSString *name;
@property unsigned int maxPixelsWide, maxPixelsHigh, serialNum, productID, vendorID;
@property CGSize sizeInMillimeters; @property(copy) void (^terminationHandler)(id, id);
@end
@interface CGVirtualDisplay : NSObject
- (instancetype)initWithDescriptor:(CGVirtualDisplayDescriptor *)d;
- (BOOL)applySettings:(CGVirtualDisplaySettings *)s;
@property(readonly) unsigned int displayID;
@end
static void modes(CGDirectDisplayID d){
  NSDictionary *o=@{(__bridge id)kCGDisplayShowDuplicateLowResolutionModes:@YES};
  NSArray *a=CFBridgingRelease(CGDisplayCopyAllDisplayModes(d,(__bridge CFDictionaryRef)o));
  for(id m in a){CGDisplayModeRef r=(__bridge CGDisplayModeRef)m;printf("  %zux%zu px %zux%zu\n",CGDisplayModeGetWidth(r),CGDisplayModeGetHeight(r),CGDisplayModeGetPixelWidth(r),CGDisplayModeGetPixelHeight(r));}
}
int main(int argc,char**argv){@autoreleasepool{
  setvbuf(stdout,NULL,_IONBF,0);
  NSUInteger W=argc>1?atoi(argv[1]):1440,H=argc>2?atoi(argv[2]):900;
  CGDirectDisplayID old=CGMainDisplayID(); printf("old %u\n",old); modes(old);
  CGVirtualDisplayDescriptor *d=[CGVirtualDisplayDescriptor new];
  d.queue=dispatch_get_main_queue(); d.name=@"Retina"; d.maxPixelsWide=(unsigned)W*2; d.maxPixelsHigh=(unsigned)H*2;
  d.sizeInMillimeters=CGSizeMake(302,189); d.productID=0x1234; d.vendorID=0x3456; d.serialNum=1; d.terminationHandler=^(id a,id b){};
  CGVirtualDisplay *v=[[CGVirtualDisplay alloc] initWithDescriptor:d]; if(!v){printf("no display\n");return 1;}
  CGVirtualDisplaySettings *s=[CGVirtualDisplaySettings new]; s.hiDPI=1;
  s.modes=@[[[CGVirtualDisplayMode alloc] initWithWidth:W height:H refreshRate:60]];
  printf("apply %d id %u\n",[v applySettings:s],v.displayID); sleep(3); modes(v.displayID);
  NSArray *a=CFBridgingRelease(CGDisplayCopyAllDisplayModes(v.displayID,(__bridge CFDictionaryRef)@{(__bridge id)kCGDisplayShowDuplicateLowResolutionModes:@YES}));
  CGDisplayConfigRef c; CGBeginDisplayConfiguration(&c);
  for(id m in a){CGDisplayModeRef r=(__bridge CGDisplayModeRef)m;if(CGDisplayModeGetWidth(r)==W&&CGDisplayModeGetPixelWidth(r)==W*2){CGConfigureDisplayWithDisplayMode(c,v.displayID,r,NULL);printf("picked hidpi\n");break;}}
  CGConfigureDisplayOrigin(c,v.displayID,0,0); CGConfigureDisplayOrigin(c,old,(int32_t)W,0);
  printf("config %d\n",CGCompleteDisplayConfiguration(c,kCGConfigureForSession)); sleep(1);
  printf("main %u bounds %.0fx%.0f\nready\n",CGMainDisplayID(),CGDisplayBounds(CGMainDisplayID()).size.width,CGDisplayBounds(CGMainDisplayID()).size.height);
  dispatch_main();
}}
