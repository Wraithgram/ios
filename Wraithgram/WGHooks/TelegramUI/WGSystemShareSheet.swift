// Compiled into TelegramUI (filegroup //Wraithgram/WGHooks:TelegramUIHookSources).

import Foundation
import UIKit
import AsyncDisplayKit
import Display
import AccountContext
import ShareController
import WGFeaturesShared

/// «Системное меню «Поделиться»» (`WGExtrasSettings.systemShareSheet`): «Share» opens the iOS sheet at
/// once instead of Telegram's. Telegram 13.5 replaced ShareController's `immediateExternalShare` with the
/// new share screen, so `SharedAccountContext.makeShareScreen` returns this controller instead: every
/// caller presents what it gets, and this one shows nothing of its own, hands the subject to the iOS
/// sheet (the share screen's own «Share to…» path) and goes away.
enum WGSystemShareSheet {
    /// Only where the caller allows sharing outside the app, with no chat picked in advance and one
    /// subject (segmented share screens offer several, the iOS sheet takes one).
    static func controller(context: AccountContext, params: ShareControllerParams) -> ViewController? {
        guard params.immediatePeerId == nil, params.segmentedValues == nil, WGExtrasPolicy.opensSystemShareSheet(externalShare: params.externalShare) else {
            return nil
        }
        return WGSystemShareSheetController(context: context, params: params)
    }
}

private final class WGSystemShareSheetController: ViewController {
    private let context: AccountContext
    private let params: ShareControllerParams
    private var started = false

    init(context: AccountContext, params: ShareControllerParams) {
        self.context = context
        self.params = params
        super.init(navigationBarPresentationData: nil)
        self.statusBar.statusBarStyle = .Ignore
    }

    required init(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func loadDisplayNode() {
        self.displayNode = ASDisplayNode()
        self.displayNode.backgroundColor = .clear
        self.displayNode.isUserInteractionEnabled = false
        self.displayNodeDidLoad()
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        if self.started {
            return
        }
        self.started = true

        let params = self.params
        params.externalShareStarted?()
        presentExternalShare(context: self.context, subject: params.subject, shareAsLink: params.shareAsLink, completion: { activityType, completed in
            params.dismissed?(completed && activityType != nil)
        })
        // The iOS sheet and its loading indicator are presented on their own; nothing here waits for them.
        self.presentingViewController?.dismiss(animated: false, completion: nil)
    }
}
