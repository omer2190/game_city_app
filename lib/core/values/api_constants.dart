class ApiConstants {
  // static const String baseUrl = 'http://localhost:7000';
  static const String baseUrl = 'https://gmaingcity.com';
  // static const String baseUrl = 'https://gaming-city-seven.vercel.app';

  // Auth Endpoints
  static const String login = '$baseUrl/api/users/login';
  static const String register = '$baseUrl/api/users/register';
  static const String verifyAccount = '$baseUrl/api/users/verify';
  static const String resendVerification =
      '$baseUrl/api/users/resend-verification';
  static const String forgotPassword = '$baseUrl/api/users/forgot-password';
  static const String resetPassword = '$baseUrl/api/users/reset-password';
  static const String changePassword = '$baseUrl/api/users/change-password';
  static const String googleLogin = '$baseUrl/api/users/google-login';
  static const String userProfile = '$baseUrl/api/users/me/profile';
  static const String updateUser = '$baseUrl/api/users/';

  // Play Now library — paginated list of full game objects with `userState`.
  static const String myPlayNow = '$baseUrl/api/users/play-now';

  // Profile (owner + visitor)
  //
  // `:id` accepts a user id or the literal `me` for the authenticated user.
  // All three endpoints answer with `{ success: true, data: ... }`; when an
  // endpoint is not deployed the app falls back to locally known data.
  static String profileStats(String userId) =>
      '$baseUrl/api/users/$userId/profile-stats';
  static String profileFavorites(String userId) =>
      '$baseUrl/api/users/$userId/favorites';
  static String profileLastInteraction(String userId) =>
      '$baseUrl/api/users/$userId/last-interaction';

  // Games Endpoints
  static const String games = '$baseUrl/api/games';
  static const String personalizedGames = '$baseUrl/api/games/personalized';
  static const String gamesFilters = '$baseUrl/api/games/filters';
  static const String gameSections = '$baseUrl/api/game-sections';
  static const String gameSearchOrRequest =
      '$baseUrl/api/games/search-or-request';
  static const String friendsSuggestions = '$baseUrl/api/friends/suggestions';
  static const String friendsList = '$baseUrl/api/friends/list';
  static const String friendRequest = '$baseUrl/api/friends/request';
  static const String acceptFriendRequest = '$baseUrl/api/friends/accept';
  static const String pendingRequests = '$baseUrl/api/friends/requests/pending';
  static const String socialMedia = '$baseUrl/api/socialMedia';
  static const String socialMediaLink = '$baseUrl/api/socialMedia/link';

  // Chat
  static const String chatSend = '$baseUrl/api/chat/send';
  static const String chatRooms = '$baseUrl/api/chat/rooms';

  // News
  static const String news = '$baseUrl/api/news/';
  static const String newsFeed = '$baseUrl/api/news/feed';

  // User Info
  static const String userInfoTypes = '$baseUrl/api/user-info/types';
  static const String userInfo = '$baseUrl/api/user-info';

  // Notifications
  static const String notifications = '$baseUrl/api/notifications';

  // Wishlist
  static const String toggleWishlist = '$baseUrl/api/wishlist/toggle';
  static const String myWishlist = '$baseUrl/api/wishlist/my';

  // Home Dashboard
  static const String homeDashboard = '$baseUrl/api/reports/home';
  static const String playersWaiting = '$baseUrl/api/reports/players-waiting';

  // Version Check
  static const String checkVersion = '$baseUrl/api/version/check';

  // Block
  static const String blockUser = '$baseUrl/api/blocks/block';
  static const String unblockUser = '$baseUrl/api/blocks/unblock';
  static const String getBlockedUsers = '$baseUrl/api/blocks/blocked';
  static String checkBlockStatus(String targetId) =>
      '$baseUrl/api/blocks/check/$targetId';

  // Review Comments (Game Ratings)
  static const String reviewComments = '$baseUrl/api/reviewComments';
  static String gameReviews(String gameId) =>
      '$baseUrl/api/reviewComments/game/$gameId';
  static String userReview(String gameId) =>
      '$baseUrl/api/reviewComments/user?gameId=$gameId';
  static String reviewById(String id) => '$baseUrl/api/reviewComments/$id';

  // Review Likes & Replies
  static String reviewLike(String reviewId) =>
      '$baseUrl/api/reviewComments/$reviewId/like';
  static String reviewReplies(String reviewId) =>
      '$baseUrl/api/reviewComments/$reviewId/replies';
  static String reviewReplyById(String replyId) =>
      '$baseUrl/api/reviewComments/replies/$replyId';

  // Game User Status (completed / liked)
  static String gameStatus(String gameId) =>
      '$baseUrl/api/games/$gameId/status';
  static const String myGameStatuses = '$baseUrl/api/games/status/my';

  // Invitations
  static String validateInviteCode(String code) =>
      '$baseUrl/api/invitations/validate/$code';
  static const String myInviteCode = '$baseUrl/api/invitations/my-code';
  static const String myTeam = '$baseUrl/api/invitations/my-team';
  static const String whoInvitedMe = '$baseUrl/api/invitations/who-invited-me';
  static const String joinWithInviteCode = '$baseUrl/api/invitations/join';
}
