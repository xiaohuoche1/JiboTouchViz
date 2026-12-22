#import "JTVConflictGuard.h"

#import <mach-o/dyld.h>
#import <string.h>

BOOL JTVOriginalTouchVizLoaded(void) {
    static BOOL loaded = NO;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
      uint32_t count = _dyld_image_count();
      for (uint32_t i = 0; i < count; i++) {
          const char *path = _dyld_get_image_name(i);
          if (!path) {
              continue;
          }
          const char *leaf = strrchr(path, '/');
          leaf = leaf ? leaf + 1 : path;
          // 原版注入的 dylib 名为 TouchViz.dylib，本插件为 JiboTouchViz.dylib
          if (strcmp(leaf, "TouchViz.dylib") == 0) {
              loaded = YES;
              break;
          }
      }
    });
    return loaded;
}
