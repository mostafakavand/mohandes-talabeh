class PresetHabit {
  final String title;
  final String category;
  final String smallBite;
  final String specialBite;
  final String emergencyBite;
  final String? note;

  const PresetHabit({
    required this.title,
    required this.category,
    required this.smallBite,
    required this.specialBite,
    required this.emergencyBite,
    this.note,
  });

  bool get hasEmergencyBite =>
      emergencyBite.trim().isNotEmpty && emergencyBite.trim() != 'ندارد';
}

/// فهرست عادت‌ها و لقمه‌های آماده بر اساس نمودار لقمه‌های دوره
class PresetHabitsCatalog {
  PresetHabitsCatalog._();

  static const List<PresetHabit> all = [
    // -------------------- محرمات (حرام) --------------------
    PresetHabit(
      title: 'غیبت',
      category: 'حرام',
      smallBite: 'فرد و همگام غیبت نکنند',
      specialBite: 'اگر همگام غیبت کرد فرد غیبت نکند',
      emergencyBite: 'ندارد',
    ),
    PresetHabit(
      title: 'دروغ',
      category: 'حرام',
      smallBite: 'به همگام دروغ نگوید',
      specialBite: 'اگر دروغ گفت راست آن را بگوید',
      emergencyBite: 'ندارد',
    ),
    PresetHabit(
      title: 'خشم',
      category: 'حرام',
      smallBite: 'یک صلوات قبل از بروز خشم نسبت به همگام',
      specialBite: 'اگر قبل بروز خشم نسبت به همگام صلوات نفرستاد عذرخواهی کند',
      emergencyBite: 'ندارد',
    ),
    PresetHabit(
      title: 'استمناء',
      category: 'حرام',
      smallBite: 'به تاخیر انداختن یک ساعت انجام استمناء یا عوامل آن',
      specialBite: 'انجام آنها را نیم ساعت به تاخیر انداختن',
      emergencyBite: 'یک یا دو دقیقه با تاخیر انداختن',
    ),

    // -------------------- واجبات (واجب) --------------------
    PresetHabit(
      title: 'نماز',
      category: 'واجب',
      smallBite: 'خواندن وعده‌های نماز به جز نماز صبح',
      specialBite: 'هر وعده که خوانده نشد تا قبل خواب ادا شود',
      emergencyBite: 'ندارد',
    ),
    PresetHabit(
      title: 'نماز قضا',
      category: 'واجب',
      smallBite: 'یک نماز دو رکعتی',
      specialBite: 'یک نماز مستحبی',
      emergencyBite: 'ندارد',
    ),

    // -------------------- مستحبات (مستحب) --------------------
    PresetHabit(
      title: 'قرائت قرآن (پیشنهاد ۱)',
      category: 'مستحب',
      smallBite: 'خواندن یک صفحه قرآن',
      specialBite: 'خواندن نیم صفحه قرآن',
      emergencyBite: 'خواندن یک خط قرآن',
    ),
    PresetHabit(
      title: 'قرائت قرآن (پیشنهاد ۲)',
      category: 'مستحب',
      smallBite: 'پنج دقیقه قرآن خواندن',
      specialBite: 'دو دقیقه قرآن خواندن',
      emergencyBite: 'نیم یا یک دقیقه قرآن خواندن',
    ),
    PresetHabit(
      title: 'ارتباط با امام زمان (عج)',
      category: 'مستحب',
      smallBite: 'اول صبح به حضرت سلام کردن و صدقه دادن',
      specialBite: 'سلام و صدقه در طول روز',
      emergencyBite: 'سلام به تنهایی هر زمان مقدور شد',
    ),
    PresetHabit(
      title: 'سحرخیزی (تنظیم خواب)',
      category: 'مستحب',
      smallBite: 'ثابت کردن ساعت خوابی که الان می‌خوابد',
      specialBite: 'یک ساعت دیرتر خوابیدن',
      emergencyBite: 'سه ساعت دیرتر خوابیدن',
      note: 'زیرمجموعه نماز صبح اول وقت',
    ),
    PresetHabit(
      title: 'نماز اول وقت (غیر از نماز صبح)',
      category: 'مستحب',
      smallBite: 'خواندن تا نیم ساعت بعد اذان',
      specialBite: 'خواندن تا یک ساعت بعد اذان',
      emergencyBite: 'خواندن تا سه ساعت بعد اذان',
    ),
    PresetHabit(
      title: 'تمرکز در نماز (پیشنهاد ۱)',
      category: 'مستحب',
      smallBite: 'توجه به معانی رکوع و سجود رکعت اول',
      specialBite: 'توجه به معانی رکوع و سجود رکعت دوم',
      emergencyBite: 'توجه به معانی رکوع و سجود رکعت سوم',
    ),
    PresetHabit(
      title: 'تمرکز در نماز (پیشنهاد ۲)',
      category: 'مستحب',
      smallBite: 'توجه به معانی سه آیه اول سوره حمد',
      specialBite: 'توجه به معانی چهار آیه بعدی سوره حمد',
      emergencyBite: 'تمرکز در معنای سوره توحید',
    ),

    // -------------------- مکروهات (مکروه) --------------------
    PresetHabit(
      title: 'پرحرفی',
      category: 'مکروه',
      smallBite: 'یک ساعت حرف زائد نزدن',
      specialBite: 'نیم ساعت حرف زائد نزدن',
      emergencyBite: 'پنج دقیقه حرف زائد نزدن',
    ),
    PresetHabit(
      title: 'فضای مجازی',
      category: 'مکروه',
      smallBite: 'تا یک ساعت بعد بیدار شدن سراغ فضای مجازی نرفتن',
      specialBite: 'تا نیم ساعت بعد بیدار شدن سراغ فضای مجازی نرفتن',
      emergencyBite: 'پنج دقیقه ساعت پاک داشتن',
    ),

    // -------------------- سلامتی --------------------
    PresetHabit(
      title: 'کنترل تغذیه',
      category: 'سلامتی',
      smallBite: 'محاسبه دقیق کالری مصرفی',
      specialBite: 'محاسبه حدودی کالری مصرفی در آخر شب',
      emergencyBite: 'ندارد',
    ),
    PresetHabit(
      title: 'ورزش',
      category: 'سلامتی',
      smallBite: 'پنج دقیقه ورزش',
      specialBite: 'دو دقیقه ورزش کردن',
      emergencyBite: 'یک دقیقه ورزش کردن',
    ),

    // -------------------- خانواده --------------------
    PresetHabit(
      title: 'وقت گذاشتن برای والدین (فرد متأهل)',
      category: 'خانواده',
      smallBite: 'یک تماس در طول روز با پدر یا مادر',
      specialBite: 'یک تماس بدون پاسخ',
      emergencyBite: 'ندارد',
    ),
    PresetHabit(
      title: 'وقت گذاشتن برای والدین (فرد مجرد)',
      category: 'خانواده',
      smallBite: '۱۵ دقیقه وقت گذاشتن',
      specialBite: '۵ دقیقه وقت گذاشتن',
      emergencyBite: 'یک دقیقه وقت گذاشتن',
    ),
    PresetHabit(
      title: 'وقت گذاشتن برای همسر (وقت‌گذاری)',
      category: 'خانواده',
      smallBite: '۱۵ دقیقه وقت گذاشتن',
      specialBite: '۵ دقیقه وقت گذاشتن',
      emergencyBite: 'یک دقیقه وقت گذاشتن',
    ),
    PresetHabit(
      title: 'وقت گذاشتن برای همسر (محبت)',
      category: 'خانواده',
      smallBite: 'بیان لفظی دوست داشتن',
      specialBite: 'بیان متنی دوست داشتن',
      emergencyBite: 'ندارد',
    ),
    PresetHabit(
      title: 'وقت گذاشتن برای فرزند (فرزند کوچک)',
      category: 'خانواده',
      smallBite: '۱۵ دقیقه بازی',
      specialBite: '۵ دقیقه بازی',
      emergencyBite: 'یک دقیقه بازی',
    ),
    PresetHabit(
      title: 'وقت گذاشتن برای فرزند (فرزند بزرگ)',
      category: 'خانواده',
      smallBite: '۱۵ دقیقه وقت گذاشتن',
      specialBite: '۵ دقیقه وقت گذاشتن',
      emergencyBite: 'یک دقیقه وقت گذاشتن',
    ),

    // -------------------- علمی --------------------
    PresetHabit(
      title: 'مطالعه کتاب',
      category: 'علمی',
      smallBite: '۵ دقیقه مطالعه کردن',
      specialBite: '۲ دقیقه مطالعه کردن',
      emergencyBite: '۱ دقیقه مطالعه کردن',
    ),
  ];
}
