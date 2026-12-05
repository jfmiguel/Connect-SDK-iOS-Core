//
//  PairingAlertPresenter.h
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

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface PairingAlertPresenter : NSObject

+ (UIAlertController *) pinAlertWithTitle:(NSString *)title message:(NSString *)message cancelTitle:(NSString *)cancelTitle okTitle:(NSString *)okTitle onCancel:(void (^_Nullable)(void))onCancel onPin:(void (^)(NSString *pin))onPin;
+ (UIAlertController *) confirmationAlertWithTitle:(NSString *)title message:(NSString *)message cancelTitle:(nullable NSString *)cancelTitle okTitle:(NSString *)okTitle onCancel:(void (^_Nullable)(void))onCancel onOK:(void (^_Nullable)(void))onOK;
+ (void) presentAlert:(UIAlertController *)alert;
+ (void) dismissAlert:(nullable UIAlertController *)alert animated:(BOOL)animated;

@end

NS_ASSUME_NONNULL_END
