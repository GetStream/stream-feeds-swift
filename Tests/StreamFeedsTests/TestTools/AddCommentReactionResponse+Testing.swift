//
// Copyright © 2027 Stream.io Inc. All rights reserved.
//

import Foundation
import StreamCore
@testable import StreamFeeds

extension AddCommentReactionResponse {
    static func dummy(
        comment: CommentResponse,
        reaction: FeedsReactionResponse = .dummy()
    ) -> AddCommentReactionResponse {
        AddCommentReactionResponse(
            comment: comment,
            reaction: reaction
        )
    }
}
