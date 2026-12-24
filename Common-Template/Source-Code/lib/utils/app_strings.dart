/// Lightweight offline translations for core UI strings.
///
/// Supports English (default), Tamil and Hindi. Falls back to English for any
/// other language option.
class AppStrings {
  const AppStrings._({
    required this.appTagline,
    required this.navHome,
    required this.navCrops,
    required this.navTasks,
    required this.navMarket,
    required this.navMore,
    required this.greetingDefault,
    required this.heroSubtitle,
    required this.activeCrops,
    required this.pendingTasks,
    required this.farmSnapshot,
    required this.quickActions,
    required this.todaysTip,
    required this.farmBalance,
    required this.viewFinances,
    required this.myCrops,
    required this.tasks,
    required this.diseaseHelp,
    required this.expenses,
    required this.lowStockTitle,
    required this.viewInventory,
  });

  final String appTagline;
  final String navHome;
  final String navCrops;
  final String navTasks;
  final String navMarket;
  final String navMore;
  final String greetingDefault;
  final String heroSubtitle;
  final String activeCrops;
  final String pendingTasks;
  final String farmSnapshot;
  final String quickActions;
  final String todaysTip;
  final String farmBalance;
  final String viewFinances;
  final String myCrops;
  final String tasks;
  final String diseaseHelp;
  final String expenses;
  final String lowStockTitle;
  final String viewInventory;

  static const AppStrings english = AppStrings._(
    appTagline: 'Your farm companion',
    navHome: 'Home',
    navCrops: 'Crops',
    navTasks: 'Tasks',
    navMarket: 'Market',
    navMore: 'More',
    greetingDefault: 'Farmer',
    heroSubtitle: 'Small steps today, a healthier harvest tomorrow.',
    activeCrops: 'Active crops',
    pendingTasks: 'Pending tasks',
    farmSnapshot: 'Farm snapshot',
    quickActions: 'Quick actions',
    todaysTip: "Today's farming tip",
    farmBalance: 'Farm balance',
    viewFinances: 'View finances',
    myCrops: 'My crops',
    tasks: 'Tasks',
    diseaseHelp: 'Disease help',
    expenses: 'Expenses',
    lowStockTitle: 'Low stock alert',
    viewInventory: 'Check stock',
  );

  static const AppStrings tamil = AppStrings._(
    appTagline: 'உங்கள் பண்ணை தோழன்',
    navHome: 'முகப்பு',
    navCrops: 'பயிர்கள்',
    navTasks: 'பணிகள்',
    navMarket: 'சந்தை',
    navMore: 'மேலும்',
    greetingDefault: 'விவசாயி',
    heroSubtitle: 'இன்றைய சிறிய முயற்சி, நாளைய நல்ல அறுவடை.',
    activeCrops: 'செயலில் பயிர்கள்',
    pendingTasks: 'நிலுவை பணிகள்',
    farmSnapshot: 'பண்ணை நிலை',
    quickActions: 'விரைவு செயல்கள்',
    todaysTip: 'இன்றைய வேளாண் குறிப்பு',
    farmBalance: 'பண்ணை இருப்பு',
    viewFinances: 'கணக்கு பார்க்க',
    myCrops: 'என் பயிர்கள்',
    tasks: 'பணிகள்',
    diseaseHelp: 'நோய் உதவி',
    expenses: 'செலவுகள்',
    lowStockTitle: 'குறைந்த இருப்பு எச்சரிக்கை',
    viewInventory: 'இருப்பைப் பார்',
  );

  static const AppStrings hindi = AppStrings._(
    appTagline: 'आपका खेती साथी',
    navHome: 'होम',
    navCrops: 'फसलें',
    navTasks: 'कार्य',
    navMarket: 'मंडी',
    navMore: 'अधिक',
    greetingDefault: 'किसान',
    heroSubtitle: 'आज के छोटे कदम, कल की बेहतर फसल।',
    activeCrops: 'सक्रिय फसलें',
    pendingTasks: 'बाकी कार्य',
    farmSnapshot: 'खेत की झलक',
    quickActions: 'त्वरित कार्य',
    todaysTip: 'आज का खेती सुझाव',
    farmBalance: 'खेत का शेष',
    viewFinances: 'हिसाब देखें',
    myCrops: 'मेरी फसलें',
    tasks: 'कार्य',
    diseaseHelp: 'रोग सहायता',
    expenses: 'खर्च',
    lowStockTitle: 'कम स्टॉक चेतावनी',
    viewInventory: 'स्टॉक देखें',
  );

  static AppStrings of(String language) {
    return switch (language) {
      'Tamil' => tamil,
      'Hindi' => hindi,
      _ => english,
    };
  }
}
