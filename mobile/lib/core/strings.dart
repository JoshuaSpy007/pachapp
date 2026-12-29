class AppStrings {
  final String lang;
  const AppStrings(this.lang);

  bool get isMl => lang == 'ml';

  // Common
  String get appName => 'PACHAPP';
  String get verified => isMl ? 'സ്ഥിരീകരിച്ചു' : 'Verified';
  String get pendingVerification => isMl ? 'പരിശോധനയിൽ' : 'Pending';
  String get retry => isMl ? 'വീണ്ടും ശ്രമിക്കുക' : 'Retry';
  String get done => isMl ? 'പൂർത്തിയായി' : 'Done';
  String get cancel => isMl ? 'റദ്ദാക്കുക' : 'Cancel';
  String get save => isMl ? 'സേവ് ചെയ്യുക' : 'Save';
  String get close => isMl ? 'അടയ്ക്കുക' : 'Close';
  String get tokens => isMl ? 'ടോക്കണുകൾ' : 'Tokens';
  String get loading => isMl ? 'ലോഡ് ചെയ്യുന്നു...' : 'Loading...';

  // Bottom nav
  String get navHome => isMl ? 'ഹോം' : 'Home';
  String get navHistory => isMl ? 'ചരിത്രം' : 'History';
  String get navWallet => isMl ? 'വാലറ്റ്' : 'Wallet';
  String get navProfile => isMl ? 'പ്രൊഫൈൽ' : 'Profile';

  // Auth
  String get loginTitle => isMl ? 'ലോഗിൻ ചെയ്യുക' : 'Welcome back';
  String get loginSubtitle => isMl
      ? 'നിങ്ങളുടെ പച്ചപ്പ് ഹൗസ്ഹോൾഡ് അക്കൗണ്ടിലേക്ക് പ്രവേശിക്കുക'
      : 'Sign in to your PachApp Household account';
  String get registerTitle => isMl ? 'അക്കൗണ്ട് സൃഷ്ടിക്കുക' : 'Register Household';
  String get registerSubtitle => isMl
      ? 'മാലിന്യ ശേഖരണവും റിവാർഡുകളും ആരംഭിക്കാൻ രജിസ്റ്റർ ചെയ്യുക'
      : 'Create your household account to track pickups & earn rewards';
  String get emailOrPhone => isMl ? 'ഇമെയിൽ അല്ലെങ്കിൽ ഫോൺ' : 'Email or Phone';
  String get password => isMl ? 'പാസ്‌വേഡ്' : 'Password';
  String get signIn => isMl ? 'സൈൻ ഇൻ' : 'Sign In';
  String get createAccount => isMl ? 'രജിസ്റ്റർ ചെയ്യുക' : 'Create Account';
  String get noAccount => isMl ? 'അക്കൗണ്ട് ഇല്ലേ?' : 'New household?';
  String get haveAccount => isMl ? 'അക്കൗണ്ട് ഉണ്ടോ?' : 'Already registered?';
  String get serverSettings => isMl ? 'സെർവർ ക്രമീകരണം' : 'Server URL';

  // Email verification
  String get verifyEmailTitle => isMl ? 'ഇമെയിൽ സ്ഥിരീകരിക്കുക' : 'Verify Your Email';
  String verifyEmailSubtitle(String email) => isMl
      ? 'ഞങ്ങൾ $email എന്നതിലേക്ക് ഒരു സ്ഥിരീകരണ ലിങ്ക് അയച്ചിട്ടുണ്ട്. ലിങ്കിൽ ക്ലിക്ക് ചെയ്യുമ്പോൾ ഡാഷ്ബോർഡ് താനേ തുറക്കും.'
      : 'We sent a verification link to $email. Tap the link in your email and your dashboard will open automatically.';
  String get waitingAutoCheck => isMl
      ? 'സ്ഥിരീകരണത്തിനായി കാത്തിരിക്കുന്നു (താനേ പരിശോധിക്കുന്നു)...'
      : 'Waiting for verification (checking automatically)...';
  String get emailVerifiedLoading => isMl
      ? 'ഇമെയിൽ സ്ഥിരീകരിച്ചു! ഡാഷ്ബോർഡ് ലോഡ് ചെയ്യുന്നു...'
      : 'Email Verified! Loading your dashboard...';
  String get verifyCodeLabel => isMl ? '6 അക്ക കോഡ് നൽകുക (ഐച്ഛികം)' : 'Or enter 6-digit code from email';
  String get verifyCodeBtn => isMl ? 'കോഡ് സ്ഥിരീകരിക്കുക' : 'Verify Code';
  String get resendEmail => isMl ? 'ഇമെയിൽ വീണ്ടും അയക്കുക' : 'Resend Verification Email';
  String resendWait(int seconds) => isMl
      ? '${seconds}s-ൽ വീണ്ടും അയക്കാം'
      : 'Resend available in ${seconds}s';
  String get backToLogin => isMl ? 'ലോഗിനിലേക്ക് മടങ്ങുക' : 'Back to Sign In';
  String get changeEmail => isMl ? 'തെറ്റായ ഇമെയിൽ? മാറ്റുക' : 'Wrong email? Change it';
  String get forgotPassword => isMl ? 'പാസ്‌വേഡ് മറന്നോ?' : 'Forgot password?';
  String get forgotPasswordTitle => isMl ? 'പാസ്‌വേഡ് റീസെറ്റ്' : 'Reset Password';
  String get sendResetCode => isMl ? 'റീസെറ്റ് കോഡ് അയക്കുക' : 'Send Reset Code';
  String get resetPasswordBtn => isMl ? 'പുതിയ പാസ്‌വേഡ് സേവ് ചെയ്യുക' : 'Reset Password';
  String get editProfile => isMl ? 'പ്രൊഫൈൽ എഡിറ്റ്' : 'Edit Profile';
  String get seeAll => isMl ? 'എല്ലാം കാണുക →' : 'See all →';
  String get allTransactions => isMl ? 'എല്ലാ ഇടപാടുകളും' : 'Transaction Ledger';
  String get pickupDetails => isMl ? 'ശേഖരണ വിശദാംശങ്ങൾ' : 'Pickup Details';
  String get ecoImpactTitle => isMl ? 'നിങ്ങളുടെ പരിസ്ഥിതി സംഭാവന' : 'Your Eco-Impact';
  String get totalRecycled => isMl ? 'പുനരുപയോഗിച്ചത്' : 'Recycled';
  String get bottlesHanded => isMl ? 'കുപ്പികൾ' : 'Bottles';
  String get coversHanded => isMl ? 'കവറുകൾ' : 'Covers';
  String get co2Saved => isMl ? 'CO₂ ലാഭിച്ചത്' : 'CO₂ Saved';
  String get segregationGuide => isMl ? 'മാലിന്യ വേർതിരിവ് ഗൈഡ്' : 'Waste Segregation Guide';
  String get reportMissedPickup => isMl ? 'ശേഖരണം നടന്നില്ലേ? അറിയിക്കുക' : 'Report Missed Pickup';
  String get offlineQrBadge => isMl ? 'ഓഫ്‌ലൈൻ ലഭ്യമാണ്' : 'Available Offline';
  String get feeReceipts => isMl ? 'മാസ ഫീസ് രസീതുകൾ' : 'Monthly Fee Receipts';
  String get noFeeReceipts => isMl ? 'ഇതുവരെ ഫീസ് രസീതുകളില്ല.' : 'No fee receipts recorded yet.';

  // Home
  String helloUser(String name) => isMl ? 'നമസ്കാരം, $name!' : 'Hello, $name!';
  String get highPlasticAlert =>
      isMl ? 'ഉയർന്ന പ്ലാസ്റ്റിക് ഉപയോഗ മുന്നറിയിപ്പ്' : 'High Plastic Usage Alert';
  String get highPlasticBody => isMl
      ? '3 മാസത്തെ പ്ലാസ്റ്റിക് മാലിന്യം വാർഡ് പരിധി കവിഞ്ഞു. ദയവായി കുറയ്ക്കുക.'
      : '3-month plastic waste exceeded ward limit. Please reduce.';
  String get nextWastePickup => isMl ? 'അടുത്ത മാലിന്യ ശേഖരണം' : 'Next Waste Pickup';
  String get noPickupScheduled => isMl
      ? 'നിലവിൽ ശേഖരണം നിശ്ചയിച്ചിട്ടില്ല.'
      : 'No upcoming pickup scheduled yet.';
  String get noPickupHint => isMl
      ? 'നിങ്ങളുടെ വാർഡ് ഹരിത കർമ്മ സേനാംഗം അടുത്ത തീയതി നിശ്ചയിക്കുമ്പോൾ ഇവിടെ കാണാം.'
      : 'Once your ward worker assigns a pickup date, it will appear here.';
  String get workerLabel => isMl ? 'സേനാംഗം' : 'Worker';
  String get workerUnassigned => isMl ? 'നിയോഗിച്ചിട്ടില്ല' : 'Not assigned yet';
  String get areYouAvailable => isMl ? 'നിങ്ങൾ ലഭ്യമാണോ?' : 'Are you available?';
  String get yesAvailable => isMl ? 'അതെ, ലഭ്യമാണ്' : 'Yes, Available';
  String get confirmedAvailable => isMl ? 'ലഭ്യമാണെന്ന് സ്ഥിരീകരിച്ചു' : 'Confirmed Available';
  String get reschedule => isMl ? 'തീയതി മാറ്റുക' : 'Reschedule';
  String get myRewardWallet => isMl ? 'എന്റെ റിവാർഡ് വാലറ്റ്' : 'My Reward Wallet';
  String get redeemAtLink =>
      isMl ? 'സപ്ലൈകോ / കെ.എസ്.ഇ.ബിയിൽ ഉപയോഗിക്കാം →' : 'Redeem at Supplyco / KSEB →';

  // Reschedule modal
  String get reschedulePickup => isMl ? 'ശേഖരണ തീയതി മാറ്റുക' : 'Reschedule Pickup';
  String get currentLabel => isMl ? 'നിലവിലുള്ളത്' : 'Current';
  String get pickNewDate => isMl ? 'പുതിയ തീയതി തിരഞ്ഞെടുക്കുക' : 'Pick a New Date';
  String get preferredTimeSlot => isMl ? 'ഇഷ്ടമുള്ള സമയം' : 'Preferred Time Slot';
  String get noteForWorker =>
      isMl ? 'സേനാംഗത്തിനുള്ള കുറിപ്പ് (ഐച്ഛികം)' : 'Note for Worker (Optional)';
  String get noteHint =>
      isMl ? 'ഉദാ: വീട്ടിൽ ഉണ്ടാവില്ല, അധിക ചാക്ക് തയ്യാറാണ്' : 'e.g., Out of station, extra sack ready';
  String get confirmNewDate => isMl ? 'പുതിയ തീയതി സ്ഥിരീകരിക്കുക' : 'Confirm New Date';

  // History
  String get pickupHistory => isMl ? 'ശേഖരണ ചരിത്രം' : 'Pickup History';
  String get threeMonthPlastic =>
      isMl ? '3 മാസത്തെ പ്ലാസ്റ്റിക് ഉപയോഗം' : '3-Month Plastic Usage';
  String get aboveLimit => isMl ? 'പരിധിക്ക് മുകളിൽ' : 'Above Limit';
  String get withinLimit => isMl ? 'പരിധിയിൽ' : 'Within Limit';
  String get limitLabel => isMl ? 'പരിധി' : 'Limit';
  String get pastPickups => isMl ? 'മുൻ ശേഖരണങ്ങൾ' : 'Past Pickups';
  String get noPickupsYet => isMl ? 'ഇതുവരെ ശേഖരണ രേഖകളില്ല.' : 'No pickup records yet.';
  String get statusPending => isMl ? 'പരിശോധനയിൽ' : 'Pending Review';
  String get statusApproved => isMl ? 'അംഗീകരിച്ചു' : 'Approved';
  String get statusRejected => isMl ? 'നിരസിച്ചു' : 'Rejected';

  // Wallet
  String get rewardWallet => isMl ? 'റിവാർഡ് വാലറ്റ്' : 'Reward Wallet';
  String get availableBalance => isMl ? 'ലഭ്യമായ ബാലൻസ്' : 'Available Balance';
  String minUnlocked(int minTokens, int minRs) => isMl
      ? 'കുറഞ്ഞത് $minTokens ടോക്കണുകൾ (₹$minRs) അൺലോക്ക് ചെയ്തു ✓'
      : 'Min. $minTokens tokens (₹$minRs) unlocked ✓';
  String minLocked(int minTokens, int minRs) => isMl
      ? 'റിഡീം ചെയ്യാൻ കുറഞ്ഞത് $minTokens ടോക്കണുകൾ (₹$minRs) വേണം'
      : 'Reach $minTokens tokens (₹$minRs) to unlock redemption';
  String get redeemDiscounts => isMl ? 'കിഴിവുകൾ നേടുക' : 'Redeem Discounts';
  String get redeemBtn => isMl ? 'റിഡീം →' : 'Redeem →';
  String get recentCredit => isMl ? 'സമീപകാല ഇടപാട്' : 'RECENT CREDIT';
  String get noPartnersYet => isMl
      ? 'നിലവിൽ റിഡംപ്ഷൻ പാർട്ണർമാരെ ചേർത്തിട്ടില്ല.'
      : 'No redemption partners configured yet.';
  String get noTransactionsYet =>
      isMl ? 'ഇതുവരെ ഇടപാടുകളില്ല.' : 'No wallet transactions yet.';

  // Voucher Modal
  String get redeemVoucher => isMl ? 'വൗച്ചർ റിഡീം ചെയ്യുക' : 'Redeem Voucher';
  String get backupCode => isMl ? 'ബാക്കപ്പ് കോഡ്' : 'Backup Code';
  String validForDays(int days) =>
      isMl ? '$days ദിവസത്തേക്ക് സാധു' : 'Valid for $days days';
  String voucherHelper(String rs) => isMl
      ? '₹$rs കിഴിവ് ലഭിക്കാൻ കൗണ്ടറിൽ ഈ ക്യുആർ കാണിക്കുക. ഉപയോഗിക്കാത്ത വൗച്ചറുകൾ ഓട്ടോ-റീഫണ്ട് ചെയ്യപ്പെടും.'
      : 'Show this QR at the counter to apply your ₹$rs discount. Unused vouchers auto-refund.';
  String get saveQr => isMl ? 'ക്യുആർ സേവ്' : 'Save QR';
  String get enterTokenAmount => isMl ? 'ഉപയോഗിക്കേണ്ട ടോക്കണുകൾ' : 'Tokens to Redeem';
  String get confirmRedeem => isMl ? 'വൗച്ചർ സൃഷ്ടിക്കുക' : 'Generate Voucher QR';

  // Profile
  String get myHouseQr => isMl ? 'എന്റെ വീടിന്റെ ക്യുആർ കോഡ്' : 'My House QR Code';
  String get houseQrHint => isMl
      ? 'മാലിന്യ ശേഖരണ സമയത്ത് ഹരിത കർമ്മ സേനാംഗത്തിന് സ്കാൻ ചെയ്യാൻ ഈ ക്യുആർ കാണിക്കുക.'
      : 'Show this QR code to your waste worker during pickup to log collection automatically.';
  String get savedVouchers => isMl ? 'സേവ് ചെയ്ത വൗച്ചറുകൾ' : 'Saved Vouchers';
  String get noVouchersYet => isMl ? 'ഇതുവരെ വൗച്ചറുകളില്ല.' : 'No saved vouchers yet.';
  String get languageMenu => 'Language / ഭാഷ';
  String get localBodySupport => isMl ? 'തദ്ദേശ സ്വയംഭരണ സഹായം' : 'Local Body Support';
  String get changePassword => isMl ? 'പാസ്‌വേഡ് മാറ്റുക' : 'Change Password';
  String get logout => isMl ? 'ലോഗൗട്ട്' : 'Logout';
  String get feeLabel => isMl ? 'ഫീസ്' : 'Fee';
  String get feePerMonth => isMl ? '/മാസം' : '/mo';

  // Notifications & Support
  String get notifications => isMl ? 'അറിയിപ്പുകൾ' : 'Notifications';
  String get markAllRead => isMl ? 'എല്ലാം വായിച്ചു' : 'Mark all read';
  String get noNotifications => isMl ? 'അറിയിപ്പുകളൊന്നുമില്ല.' : 'No notifications yet.';
  String get supportSubject => isMl ? 'വിഷയം' : 'Subject';
  String get supportMessage => isMl ? 'വിവരണം' : 'Describe your issue or request';
  String get submitTicket => isMl ? 'അഭ്യർത്ഥന സമർപ്പിക്കുക' : 'Submit Request';
  String get myTickets => isMl ? 'എന്റെ അഭ്യർത്ഥനകൾ' : 'My Support Requests';
}
