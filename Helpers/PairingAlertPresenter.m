//
//  PairingAlertPresenter.m
//  Connect SDK
//
//  Licensed under the Apache License, Version 2.0 (the "License");
//  you may not use this file except in compliance with the License.
//  You may obtain a copy of the License at
//
//      http://www.apache.org/licenses/LICENSE-2.0
//
//  Unless required by applicable law or agreed to in writing, software
//  distributed under the License is distributed on an "AS IS" BASIS,
//  WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
//  See the License for the specific language governing permissions and
//  limitations under the License.
//

#import "PairingAlertPresenter.h"
#import <objc/runtime.h>

static const void *kPairingAlertDismissedKey = &kPairingAlertDismissedKey;

@implementation PairingAlertPresenter

+ (UIAlertController *) pinAlertWithTitle:(NSString *)title message:(NSString *)message cancelTitle:(NSString *)cancelTitle okTitle:(NSString *)okTitle onCancel:(void (^)(void))onCancel onPin:(void (^)(NSString *))onPin
{
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:title message:message preferredStyle:UIAlertControllerStyleAlert];
    [alert addTextFieldWithConfigurationHandler:^(UITextField *textField) {
        textField.keyboardType = UIKeyboardTypeNumberPad;
        textField.accessibilityLabel = [[NSBundle mainBundle] localizedStringForKey:@"Connect_SDK_Pair_Pin_Field" value:@"PIN code" table:@"ConnectSDK"];
    }];
    __weak UIAlertController *weakAlert = alert;
    [alert addAction:[UIAlertAction actionWithTitle:cancelTitle style:UIAlertActionStyleCancel handler:^(UIAlertAction *action) {
        if (onCancel)
            onCancel();
    }]];
    [alert addAction:[UIAlertAction actionWithTitle:okTitle style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
        onPin(weakAlert.textFields.firstObject.text ?: @"");
    }]];
    return alert;
}

+ (UIAlertController *) confirmationAlertWithTitle:(NSString *)title message:(NSString *)message cancelTitle:(NSString *)cancelTitle okTitle:(NSString *)okTitle onCancel:(void (^)(void))onCancel onOK:(void (^)(void))onOK
{
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:title message:message preferredStyle:UIAlertControllerStyleAlert];
    if (cancelTitle)
    {
        [alert addAction:[UIAlertAction actionWithTitle:cancelTitle style:UIAlertActionStyleCancel handler:^(UIAlertAction *action) {
            if (onCancel)
                onCancel();
        }]];
    }
    [alert addAction:[UIAlertAction actionWithTitle:okTitle style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
        if (onOK)
            onOK();
    }]];
    return alert;
}

+ (void) presentAlert:(UIAlertController *)alert
{
    dispatch_async(dispatch_get_main_queue(), ^{
        if ([self isDismissed:alert])
            return;
        UIViewController *presenter = [self topmostViewController];
        [presenter presentViewController:alert animated:YES completion:nil];
    });
}

+ (void) dismissAlert:(UIAlertController *)alert animated:(BOOL)animated
{
    if (!alert)
        return;
    objc_setAssociatedObject(alert, kPairingAlertDismissedKey, @YES, OBJC_ASSOCIATION_RETAIN);
    dispatch_async(dispatch_get_main_queue(), ^{
        if (alert.presentingViewController)
            [alert dismissViewControllerAnimated:animated completion:nil];
    });
}

+ (BOOL) isDismissed:(UIAlertController *)alert
{
    return [objc_getAssociatedObject(alert, kPairingAlertDismissedKey) boolValue];
}

#pragma mark - Presenter lookup

+ (UIViewController *) topmostViewController
{
    UIViewController *controller = [self keyWindow].rootViewController;
    while (controller.presentedViewController && !controller.presentedViewController.isBeingDismissed)
        controller = controller.presentedViewController;
    return controller;
}

+ (UIWindow *) keyWindow
{
    UIWindowScene *scene = nil;
    for (UIScene *candidate in [UIApplication sharedApplication].connectedScenes)
    {
        if (![candidate isKindOfClass:[UIWindowScene class]])
            continue;
        if (candidate.activationState == UISceneActivationStateForegroundActive)
        {
            scene = (UIWindowScene *)candidate;
            break;
        }
        if (!scene)
            scene = (UIWindowScene *)candidate;
    }

    for (UIWindow *window in scene.windows)
    {
        if (window.isKeyWindow)
            return window;
    }
    return scene.windows.firstObject;
}

@end
