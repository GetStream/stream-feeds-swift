//
// Copyright © 2027 Stream.io Inc. All rights reserved.
//

import Foundation
import StreamCore
@testable import StreamFeeds

extension RejectFeedMemberInviteResponse {
    static func dummy(
        member: FeedMemberResponse
    ) -> RejectFeedMemberInviteResponse {
        RejectFeedMemberInviteResponse(
            member: member
        )
    }
}
