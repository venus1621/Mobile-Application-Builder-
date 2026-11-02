#import "TelebirrPayBridge.h"
#import <EthiopiaPaySDK/EthiopiaPayManager.h>

@interface TelebirrPayBridge () <EthiopiaPayManagerDelegate>
@property (nonatomic, copy, nullable) TelebirrPayCompletion completion;
@end

@implementation TelebirrPayBridge

+ (instancetype)shared {
    static TelebirrPayBridge *instance;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ instance = [[TelebirrPayBridge alloc] init]; });
    return instance;
}

+ (void)payWithAppId:(NSString *)appId
           shortCode:(NSString *)shortCode
         receiveCode:(NSString *)receiveCode
        returnScheme:(NSString *)returnScheme
          completion:(TelebirrPayCompletion)completion {
    dispatch_async(dispatch_get_main_queue(), ^{
        TelebirrPayBridge *bridge = [self shared];
        bridge.completion = completion;
        EthiopiaPayManager *manager = [EthiopiaPayManager sharedManager];
        manager.delegate = bridge;
        [manager startPayWithAppId:appId
                         shortCode:shortCode
                       receiveCode:receiveCode
                   returnAppScheme:returnScheme];
    });
}

+ (void)handleOpenURL:(NSURL *)url {
    [[EthiopiaPayManager sharedManager] handleOpenURL:url];
}

#pragma mark - EthiopiaPayManagerDelegate

- (void)payResultCallbackWithCode:(NSInteger)code msg:(NSString *)msg {
    TelebirrPayCompletion completion = self.completion;
    self.completion = nil;
    if (completion) completion(code, msg ?: @"");
}

@end
