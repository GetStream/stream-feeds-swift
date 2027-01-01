//
// Copyright © 2027 Stream.io Inc. All rights reserved.
//

import Foundation
import StreamCore
@testable import StreamFeeds

extension AcceptFeedMemberInviteResponse {
    static func dummy(
        member: FeedMemberResponse
    ) -> AcceptFeedMemberInviteResponse {
        AcceptFeedMemberInviteResponse(
            member: member
        )
    }
}
