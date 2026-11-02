#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

typedef void (^TelebirrPayCompletion)(NSInteger code, NSString *message);

/// Thin wrapper over EthiopiaPayManager. The SDK keeps only a weak delegate, so this
/// singleton owns the delegate role and forwards the single result to a block.
@interface TelebirrPayBridge : NSObject

/// Opens the Telebirr app for payment. `completion` fires once with the SDK result
/// (0 success, -1 unknown, -2 parameter error, -3 cancelled, -10 app not installed,
/// -11 app too old). Replaces any earlier completion that never fired.
+ (void)payWithAppId:(NSString *)appId
           shortCode:(NSString *)shortCode
         receiveCode:(NSString *)receiveCode
        returnScheme:(NSString *)returnScheme
          completion:(TelebirrPayCompletion)completion
    NS_SWIFT_NAME(pay(appId:shortCode:receiveCode:returnScheme:completion:));

/// Forward the URL Telebirr uses to return to this app.
+ (void)handleOpenURL:(NSURL *)url NS_SWIFT_NAME(handleOpen(_:));

@end

NS_ASSUME_NONNULL_END
