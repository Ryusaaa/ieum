import 'package:ieum_app/features/content/book_import_validator.dart';
import 'package:ieum_app/models/profile_models.dart';

class IeumL10n {
  const IeumL10n._(this.lang);

  final PreferredLanguage lang;

  static IeumL10n of(PreferredLanguage lang) => IeumL10n._(lang);

  String _pick(String id, String en, String ko) {
    return switch (lang) {
      PreferredLanguage.id => id,
      PreferredLanguage.en => en,
      PreferredLanguage.ko => ko,
    };
  }

  String get appName => '이음 Ieum';
  String get wordmark => '이음';

  String get authSubtitle => _pick(
        'Belajar Hangul & TOPIK terarah',
        'Focused Hangul & TOPIK learning',
        '체계적인 한글 & TOPIK 학습',
      );
  String get signIn => _pick('Masuk', 'Sign In', '로그인');
  String get signUp => _pick('Daftar', 'Sign Up', '회원가입');
  String get emailLabel => _pick('Email', 'Email', '이메일');
  String get passwordLabel => _pick('Kata Sandi', 'Password', '비밀번호');
  String get displayNameLabel => _pick('Nama Tampilan', 'Display Name', '이름');
  String get appLanguageLabel =>
      _pick('Bahasa Aplikasi', 'App Language', '앱 언어');
  String get signInAndStart => _pick(
        'MASUK & MULAI BELAJAR',
        'SIGN IN & START',
        '로그인하고 학습 시작',
      );
  String get signUpAndStart => _pick(
        'DAFTAR & MULAI BELAJAR',
        'SIGN UP & START',
        '가입하고 학습 시작',
      );
  String get continueOffline => _pick(
        'Lanjut Mode Offline',
        'Continue Offline',
        '오프라인으로 계속',
      );
  String get audioReadyNote => _pick(
        'Sound tombol & Voice Over siap aktif',
        'Button sound & Voice Over ready',
        '버튼 효과음 및 음성 안내 준비됨',
      );
  String get authOfflineFallbackNotice => _pick(
        'Server tidak terjangkau — masuk ke mode belajar offline.',
        'Server unreachable — switched to offline study mode.',
        '서버에 연결할 수 없어 오프라인 모드로 전환했습니다.',
      );

  String get navHome => _pick('Beranda', 'Home', '홈');
  String get navStudy => _pick('Belajar', 'Study', '학습');
  String get navTopik => 'TOPIK';
  String get navTutor => _pick('Tutor', 'Tutor', '튜터');
  String get navProfile => _pick('Profil', 'Profile', '프로필');

  String greeting(String name) => _pick(
        'Halo, $name!',
        'Hi, $name!',
        '안녕하세요, $name님!',
      );
  String targetAndLevel(int target, int level) =>
      'Target TOPIK $target • Lv.$level';
  String get dashboardStatsTitle =>
      _pick('Statistik Dashboard', 'Study Dashboard', '학습 통계');
  String get learningRoadmapTitle =>
      _pick('Roadmap Belajar', 'Learning Roadmap', '학습 로드맵');
  String get continueLearningCta =>
      _pick('Lanjutkan Belajar', 'Continue Learning', '학습 이어하기');
  String daysLabel(int n) => _pick('$n Hari', '$n Days', '$n일');
  String masteredLabel(int n) =>
      _pick('$n kartu hafal', '$n cards mastered', '$n개 단어 암기');
  String get topikReadyLabel => _pick('Siap TOPIK', 'TOPIK Ready', 'TOPIK 준비도');
  String attemptsLabel(int n) =>
      _pick('$n simulasi', '$n simulations', '$n회 모의고사');

  String get stage1Title => _pick(
        'Tahap 1 • Hangul Dasar',
        'Stage 1 • Basic Hangul',
        '1단계 • 기초 한글',
      );
  String get stage1Sub => _pick(
        'Konsonan, vokal & goresan',
        'Consonants, vowels & strokes',
        '자음, 모음 및 획순 연습',
      );
  String get stage2Title => _pick(
        'Tahap 2 • Kosakata & SRS',
        'Stage 2 • Vocab & SRS',
        '2단계 • 어휘 & SRS',
      );
  String get stage2Sub => _pick(
        'Review harian & Voice Over',
        'Daily review & Voice Over',
        '일일 복습 및 음성 듣기',
      );
  String get stage3Title => _pick(
        'Tahap 3 • Tata Bahasa',
        'Stage 3 • Grammar',
        '3단계 • 기초 문법',
      );
  String get stage3Sub => _pick(
        'Partikel 은/는, 이/가',
        'Particles 은/는, 이/가',
        '조사 은/는, 이/가',
      );
  String get stage4Title => _pick(
        'Tahap 4 • Simulasi TOPIK',
        'Stage 4 • TOPIK Mock',
        '4단계 • TOPIK 실전',
      );
  String get stage4Sub => _pick(
        'Reading, Listening, Writing',
        'Reading, Listening, Writing',
        '읽기, 듣기, 쓰기 실전',
      );

  String statusDone(int pct) =>
      _pick('Selesai $pct%', 'Done $pct%', '완료 $pct%');
  String statusProgress(int pct) =>
      _pick('Berjalan $pct%', 'In Progress $pct%', '진행 중 $pct%');
  String get statusAvailable => _pick('Tersedia', 'Available', '학습 가능');

  String get hangulTitle => _pick('Huruf Hangul', 'Hangul Studio', '한글 연습');
  String get consonants => _pick('Konsonan', 'Consonants', '자음');
  String get vowels => _pick('Vokal', 'Vowels', '모음');
  String get syllables => _pick('Suku Kata', 'Syllables', '음절');
  String get traceHint => _pick(
        'Ikuti titik panduan untuk melatih urutan goresan.',
        'Trace along the guide dots to practice stroke order.',
        '안내선을 따라 글씨 획순을 연습하세요.',
      );
  String get clearStroke => _pick('Hapus', 'Clear', '지우기');
  String get checkStroke => _pick('Cek Goresan', 'Check Stroke', '획 확인');

  String get lessonTitle => _pick(
        'Latihan Kosakata & Voice Over',
        'Vocabulary & Voice Over',
        '어휘 연습 & 음성 듣기',
      );
  String get modeQuiz => _pick('Latihan', 'Quiz', '퀴즈');
  String get modeFlashcard => _pick('Flashcard', 'Flashcard', '플래시카드');
  String get playVoiceOver => _pick(
      'Putar Voice Over (ko-KR)', 'Play Voice Over (ko-KR)', '음성 듣기 (ko-KR)');
  String get slowRate => _pick('0.75× Pelan', '0.75× Slow', '0.75× 천천히');
  String get showMeaning => _pick('Lihat Arti', 'Show Meaning', '뜻 보기');
  String get correctBanner => _pick('Benar!', 'Correct!', '정답입니다!');
  String get wrongBanner => _pick('Kurang tepat, coba lagi pelan.',
      'Not quite, try again.', '다시 한 번 생각해보세요.');
  String get nextButton => _pick('LANJUTKAN', 'CONTINUE', '계속하기');
  String get deckDoneTitle => _pick(
        'Semua kartu selesai direview!',
        'All due cards reviewed!',
        '오늘의 복습을 완료했습니다!',
      );
  String dueCardsLabel(int count) => _pick(
        'Jatuh tempo: $count kartu',
        'Due: $count cards',
        '복습 대기: $count장',
      );
  String offlineQueueLabel(int count) => _pick(
        'Antrean sinkron offline: $count review',
        'Offline sync queue: $count reviews',
        '오프라인 대기열: $count건',
      );
  String get gradeAgain => _pick('Ulang', 'Again', '다시');
  String get gradeHard => _pick('Sulit', 'Hard', '어려움');
  String get gradeGood => _pick('Baik', 'Good', '알맞음');
  String get gradeEasy => _pick('Mudah', 'Easy', '쉬움');

  String get topikTitle =>
      _pick('Simulasi TOPIK', 'TOPIK Practice', 'TOPIK 모의고사');
  String get focusMode => _pick('Mode Fokus', 'Focus Mode', '집중 모드');
  String get submitExam => _pick('Selesai Simulasi', 'Finish Exam', '시험 완료');
  String scoreResult(int s, int total) =>
      _pick('Skor: $s / $total', 'Score: $s / $total', '점수: $s / $total');

  String get tutorTitle => _pick('Tutor 이음', 'Tutor 이음', '튜터 이음');
  String get tutorSubtitleActive => _pick(
        'Agnes AI • Mode Suara & Chat aktif',
        'Agnes AI • Voice & Chat active',
        'Agnes AI • 음성 & 채팅 활성',
      );
  String get tutorTyping => _pick(
      'Sedang berpikir & mengetik...', 'Thinking & typing...', '답변을 작성 중...');
  String get tutorListening =>
      _pick('Mendengarkan suara Korea...', 'Listening...', '음성을 듣고 있습니다...');
  String get tutorSleeping => _pick(
      'Tutor beristirahat (ketuk untuk bangunkan)',
      'Tutor resting (tap to wake)',
      '튜터 휴식 중 (터치하여 깨우기)');
  String get tutorPlaceholder =>
      _pick('Tulis pesan…', 'Write a message…', '메시지를 입력하세요…');
  String get replayVoice =>
      _pick('Putar Ulang Suara', 'Replay Voice', '음성 다시 듣기');
  String get sendLabel => _pick('Kirim', 'Send', '전송');
  String get quickReplyLabel => _pick(
        'Balas cepat atau bicara:',
        'Quick replies or speak:',
        '빠른 답장 또는 말하기:',
      );
  List<String> get quickReplies => switch (lang) {
        PreferredLanguage.id => const [
            'Ulangi pelan',
            'Contoh TOPIK I',
            'Koreksi pelafalan',
          ],
        PreferredLanguage.en => const [
            'Repeat slowly',
            'TOPIK I example',
            'Pronunciation check',
          ],
        PreferredLanguage.ko => const [
            '천천히 다시 말해줘',
            'TOPIK I 예문',
            '발음 교정해줘',
          ],
      };

  String get profileTitle =>
      _pick('Profil Pengguna', 'User Profile', '사용자 프로필');
  String get tabAvatar => _pick('Avatar', 'Avatar', '아바타');
  String get tabStats => _pick('Statistik', 'Stats', '통계');
  String get tabSocial => _pick('Teman & Feeds', 'Friends & Feeds', '친구 & 피드');
  String get avatarPresets =>
      _pick('Preset Avatar', 'Avatar Presets', '아바타 프리셋');
  String get saveProfile => _pick(
        'SIMPAN AVATAR & PROFIL',
        'SAVE AVATAR & PROFILE',
        '아바타 및 프로필 저장',
      );
  String get profileSaved =>
      _pick('Profil tersimpan!', 'Profile saved!', '프로필이 저장되었습니다!');
  String get avatarCatHair => _pick('Rambut', 'Hair', '머리');
  String get avatarCatOutfit => _pick('Pakaian', 'Outfit', '의상');
  String get avatarCatAccessory => _pick('Aksesori', 'Accessory', '액세서리');
  String get avatarCatExpression => _pick('Ekspresi', 'Mood', '표정');
  String get avatarPoseWave => _pick('Sapa', 'Wave', '인사');
  String get avatarPoseCheer => _pick('Semangat', 'Cheer', '응원');
  String get avatarPoseCelebrate => _pick('Rayakan', 'Celebrate', '축하');
  String avatarItemLabel(String code) => switch (code) {
        'short' => _pick('Pendek', 'Short', '단발'),
        'bob' => _pick('Bob', 'Bob', '보브'),
        'bun' => _pick('Sanggul', 'Bun', '만두머리'),
        'parted' => _pick('Belah', 'Parted', '가르마'),
        'wave' => _pick('Ikal', 'Wave', '웨이브'),
        'casual' => _pick('Santai', 'Casual', '캐주얼'),
        'hoodie' => _pick('Hoodie', 'Hoodie', '후드티'),
        'cardigan' => _pick('Kardigan', 'Cardigan', '카디건'),
        'hanbok' => _pick('Hanbok', 'Hanbok', '한복'),
        'jacket' => _pick('Jaket', 'Jacket', '재킷'),
        'none' => _pick('Tanpa', 'None', '없음'),
        'glasses' => _pick('Kacamata', 'Glasses', '안경'),
        'beanie' => _pick('Kupluk', 'Beanie', '비니'),
        'headphones' => _pick('Headphone', 'Headphones', '헤드폰'),
        'scarf' => _pick('Syal', 'Scarf', '목도리'),
        'cap' => _pick('Topi', 'Cap', '모자'),
        'happy' => _pick('Senang', 'Happy', '기쁨'),
        'neutral' => _pick('Tenang', 'Neutral', '보통'),
        'proud' => _pick('Bangga', 'Proud', '뿌듯'),
        'thinking' => _pick('Berpikir', 'Thinking', '생각'),
        'surprised' => _pick('Kaget', 'Surprised', '놀람'),
        _ => code,
      };
  String get friendsCountLabel => _pick('12 Teman', '12 Friends', '친구 12명');
  String get feedCountLabel => _pick(
      '3 kiriman feed (pratinjau)', '3 feed posts (preview)', '피드 3건 (미리보기)');

  String get settingsTitle =>
      _pick('Pengaturan Aplikasi', 'App Settings', '앱 설정');
  String get settingsSubtitle => _pick(
        'Bahasa, suara interaktif, & akun',
        'Language, interactive audio, & account',
        '언어, 효과음 및 계정',
      );
  String get audioSectionTitle => _pick(
        'Suara & Audio Interaktif',
        'Sound & Interactive Audio',
        '사운드 및 인터랙티브 오디오',
      );
  String get buttonSfxTitle =>
      _pick('Efek Suara Tombol', 'Button Sound FX', '버튼 효과음');
  String get buttonSfxSub => _pick(
        'Bunyi klik taktil saat menekan tombol',
        'Tactile wood-block click on tap',
        '버튼을 누를 때 부드러운 클릭음',
      );
  String get voiceOverToggleTitle =>
      _pick('Voice Over & Ngobrol AI', 'Voice Over & AI Talk', '음성 안내 & AI 대화');
  String get voiceOverToggleSub => _pick(
        'Pelafalan Korea (ko-KR) & mic tutor',
        'Korean pronunciation (ko-KR) & mic',
        '한국어 발음 안내 및 마이크 튜터',
      );
  String get hapticToggleTitle =>
      _pick('Getaran Haptic', 'Haptic Feedback', '진동 피드백');
  String get interfaceLangTitle => _pick(
        'Bahasa Antarmuka (ID / EN / KO)',
        'Interface Language (ID / EN / KO)',
        '인터페이스 언어 (ID / EN / KO)',
      );
  String get targetTopikTitle =>
      _pick('Target Level TOPIK', 'Target TOPIK Level', '목표 TOPIK 급수');
  String get accountSyncTitle =>
      _pick('Akun & Sinkronisasi', 'Account & Sync', '계정 및 동기화');
  String get logoutButton => _pick('KELUAR AKUN (LOGOUT)', 'LOG OUT', '로그아웃');

  String get statsTitle =>
      _pick('Statistik & Kesiapan', 'Stats & Readiness', '통계 및 준비도');

  String get bigMomentLessonTitle => _pick(
        'Latihan Selesai!',
        'Lesson Complete!',
        '학습 완료!',
      );
  String bigMomentLevelTitle(int level) => _pick(
        'Naik ke Level $level!',
        'Level $level Reached!',
        '레벨 $level 달성!',
      );
  String bigMomentStreakTitle(int days) => _pick(
        'Streak $days Hari!',
        '$days-Day Streak!',
        '$days일 연속 학습!',
      );
  String get bigMomentChestTitle => _pick(
        'Peti Hadiah Voxel',
        'Voxel Reward Chest',
        '복셀 보상 상자',
      );
  String get tapToOpenChest => _pick(
        'Ketuk untuk Membuka Peti',
        'Tap to Open Chest',
        '눌러서 상자 열기',
      );
  String get chestOpenedReward => _pick(
        'Terbuka! +25 EXP Bonus',
        'Opened! +25 Bonus EXP',
        '열림! +25 보너스 EXP',
      );

  String get dailyQuestTitle => _pick('Misi Harian', 'Daily Quests', '오늘의 미션');
  String get questReview5 =>
      _pick('Review 5 kartu', 'Review 5 cards', '카드 5장 복습');
  String get questTutor1 =>
      _pick('1× Ngobrol Tutor', '1× Tutor chat', '튜터와 1회 대화');
  String get questPractice1 => _pick(
      '1× Latihan Hangul/TOPIK', '1× Hangul/TOPIK drill', '한글/TOPIK 1회 연습');
  String get claimChestCta => _pick('Klaim Peti', 'Claim Chest', '보상 받기');
  String get questClaimedLabel =>
      _pick('Hadiah diklaim', 'Reward claimed', '보상 완료');

  String get voxelRoomTitle =>
      _pick('Ruang Voxel Saya', 'My Voxel Room', '나의 복셀 방');
  String get dashboard3dTitle =>
      _pick('Dunia Voxel 3D', '3D Voxel Stage', '3D 복셀 무대');
  String get dashboard3dHint => _pick(
        'Geser putar • Cubit zoom',
        'Drag orbit • Pinch zoom',
        '드래그 회전 • 핀치 줌',
      );
  String get openVoxelRoomCta => _pick('Buka Ruang', 'Open Room', '방 열기');
  String get voxelRoomHint => _pick(
        'Ketuk lantai atau dinding untuk menaruh benda, ketuk lagi untuk memutar, tahan lalu geser untuk memindahkan.',
        'Tap the floor or wall to place an item, tap again to rotate, long-press and drag to move.',
        '바닥이나 벽을 눌러 물건을 놓고, 다시 눌러 회전하며, 길게 눌러 끌어 이동하세요.',
      );
  String get voxelRoomDevBadge => _pick(
        'Ruang 3D Interaktif',
        'Interactive 3D Room',
        '인터랙티브 3D 방',
      );
  String get voxelRoomDevTitle => _pick(
        'Ruang Voxel 3D Aktif (Beta)',
        'Live 3D Voxel Room (Beta)',
        '3D 복셀 방 활성화 (베타)',
      );
  String get voxelRoomDevBody => _pick(
        'Geser 1 jari untuk memutar sudut kamera dan cubit 2 jari untuk zoom in/out (ketuk 2× untuk reset). Pilih objek di bawah lalu ketuk ubin untuk menata ruangan — sinkronisasi cloud & dekorasi baru terus dikembangkan.',
        'Drag with 1 finger to orbit and pinch with 2 fingers to zoom in/out (double-tap to reset). Pick an object below and tap tiles to decorate — cloud sync & more room props are in development.',
        '한 손가락으로 화면을 돌려 보고 두 손가락으로 확대/축소해 보세요 (두 번 탭하면 초기화). 아래 오브젝트를 선택해 타일에 배치할 수 있으며, 클라우드 동기화와 추가 가구는 계속 개발 중입니다.',
      );
  String get clearTile => _pick('Kosongkan Ubin', 'Clear Tile', '타일 비우기');

  String get pronunciationCheckCta =>
      _pick('Uji Pelafalan (Mic)', 'Pronunciation Check', '발음 테스트');
  String pronunciationScoreLabel(int pct) =>
      _pick('Skor Pelafalan: $pct%', 'Pronunciation: $pct%', '발음 점수: $pct%');

  String get grammarTitle =>
      _pick('Tata Bahasa Korea', 'Korean Grammar', '한국어 문법');
  String get grammarCheckLabel =>
      _pick('Latihan Singkat', 'Quick Check', '간단 퀴즈');
  String get grammarSampleLabel =>
      _pick('Contoh Kalimat', 'Example Sentence', '예문');

  String tutorStatusOnline(int level) => 'TOPIK $level · online';
  String tutorStatusOfflineLevel(int level) => 'TOPIK $level · offline';
  String get tutorStatusOffline =>
      _pick('Mode offline', 'Offline mode', '오프라인 모드');
  String get tutorModeLive => _pick('Live Agnes AI • Real-time',
      'Live Agnes AI • Real-time', '실시간 Agnes AI 연결됨');
  String get tutorModeOffline => _pick(
        'Tutor Offline Cerdas • Pratinjau',
        'Smart Offline Coach • Preview',
        '스마트 오프라인 튜터 • 미리보기',
      );
  String get tutorOfflineNotice => _pick(
        'Backend belum aktif atau mode offline — memakai umpan balik tutor lokal.',
        'Backend offline or unauthenticated — using local tutor feedback.',
        '서버 미연결 또는 오프라인 모드 — 로컬 튜터 피드백으로 응답합니다.',
      );
  String get tutorFeedbackLabel =>
      _pick('Umpan Balik Tutor', 'Tutor Feedback', '튜터 피드백');
  String get tutorSlowVoice => _pick('0.75× Pelan', '0.75× Slow', '0.75× 천천히');
  String get tutorCheckPronunciation =>
      _pick('Cek Ucap', 'Speak Check', '발음 확인');
  String get tutorMicUnavailable => _pick(
        'Izin mikrofon atau pengenalan suara Korea (ko-KR) belum tersedia di perangkat ini.',
        'Microphone permission or Korean speech recognition (ko-KR) is unavailable on this device.',
        '마이크 권한 또는 한국어 음성 인식(ko-KR)을 사용할 수 없습니다.',
      );
  String get stopVoice => _pick('Hentikan Suara', 'Stop Audio', '음성 정지');
  String get explanationLabel => _pick('Penjelasan', 'Explanation', '해설');

  String get hangulReinforceCta => _pick(
        'Penguatan Semua Huruf Hangul',
        'Reinforce All Hangul Letters',
        '전체 한글 집중 강화',
      );
  String get hangulReinforceTitle => _pick(
        'Penguatan Huruf Hangul',
        'Hangul Mastery Drill',
        '한글 전체 강화 학습',
      );
  String get hangulOverallMastery => _pick(
        'Penguasaan Keseluruhan',
        'Overall Mastery',
        '전체 숙련도',
      );
  String get hangulAllFilter => _pick('Semua', 'All', '전체');
  String get hangulDrillPrompt => _pick(
        'Dengar suara atau lihat contoh, lalu pilih huruf Hangul yang tepat:',
        'Listen or check the hint, then pick the matching Hangul letter:',
        '소리를 듣거나 힌트를 보고 알맞은 한글 글자를 고르세요:',
      );
  String hangulMasteryRatio(int mastered, int total) => _pick(
        '$mastered / $total huruf kuat (≥80%)',
        '$mastered / $total letters strong (≥80%)',
        '$mastered / $total 글자 숙달 (≥80%)',
      );

  String get applyTargetCta => _pick(
        'Terapkan Target & Reset Soal',
        'Apply Target & Reset Questions',
        '목표 적용 및 문제 초기화',
      );
  String get refreshingQuestionsLabel => _pick(
        'Mereset & memuat ulang semua soal TOPIK...',
        'Resetting & reloading all TOPIK questions...',
        '모든 TOPIK 문제를 초기화하고 새로고침하는 중...',
      );
  String targetAppliedNotice(int level) => _pick(
        'Target TOPIK Level $level diterapkan — semua soal telah di-reset!',
        'TOPIK Level $level applied — all questions have been reset!',
        'TOPIK $level급 목표가 적용되었으며 문제가 초기화되었습니다!',
      );

  String get topikSkillFocusTitle => _pick(
        'Pilih Penguatan Materi Ujian',
        'Choose Skill Reinforcement',
        '강화 영역 선택',
      );
  String get topikSkillAll => _pick('Semua', 'All', '전체');
  String get topikSkillReading => _pick('Reading (읽기)', 'Reading', '읽기');
  String get topikSkillListening => _pick('Listening (듣기)', 'Listening', '듣기');
  String get topikSkillWriting => _pick('Writing (쓰기)', 'Writing', '쓰기');
  String get topikStartExamCta => _pick(
      'Mulai Ujian Fokus (1 Soal/Halaman)', 'Start Focused Exam', '시험 시작');
  String get topikChangeFocusCta =>
      _pick('Ganti Fokus Materi', 'Change Focus', '영역 다시 선택');
  String topikQuestionCounter(int current, int total) => _pick(
      'Soal $current / $total',
      'Question $current / $total',
      '$current / $total번 문제');
  String get prevButton => _pick('Sebelumnya', 'Previous', '이전');
  String get nextQuestionButton =>
      _pick('Soal Berikutnya', 'Next Question', '다음 문제');

  String usernameTag(String username) =>
      _pick('Username: @$username', 'Username: @$username', '아이디: @$username');
  String get openFeedsCta => _pick(
        'Buka Halaman Feeds & Tambah Teman',
        'Open Feeds & Add Friends',
        '피드 & 친구 추가 열기',
      );
  String get socialFeedsTitle =>
      _pick('Feeds & Tambah Teman', 'Feeds & Friends', '피드 & 친구');
  String get addFriendTitle =>
      _pick('Tambah Teman Baru', 'Add New Friend', '새 친구 추가');
  String get addFriendHint => _pick(
        'Masukkan username (mis. minji_kr)',
        'Enter username (e.g. minji_kr)',
        '아이디 입력 (예: minji_kr)',
      );
  String get addFriendCta => _pick('Tambah Teman', 'Add Friend', '친구 추가');
  String get friendListTitle => _pick('Daftar Teman', 'Friends List', '친구 목록');
  String get feedComposerHint => _pick(
        'Bagikan progres belajarmu hari ini...',
        'Share your study update today...',
        '오늘의 학습 기록을 공유하세요...',
      );
  String get postFeedCta => _pick('Kirim Feed', 'Post Feed', '피드 올리기');
  String get feedTimelineTitle =>
      _pick('Timeline Belajar', 'Study Timeline', '학습 타임라인');
  String get cheerAction => _pick('Semangati', 'Cheer', '응원하기');

  String get tutorSandboxTitle => _pick(
        'Sandbox Personalisasi AI Tutor',
        'AI Tutor Personalization Sandbox',
        'AI 튜터 개인화 샌드박스',
      );
  String get tutorSandboxFocusLabel =>
      _pick('Fokus Latihan', 'Training Focus', '학습 초점');
  String get tutorSandboxStyleLabel =>
      _pick('Gaya Tutor', 'Tutor Style', '튜터 스타일');
  String get tutorSandboxCustomHint => _pick(
        'Instruksi khusus (mis. latih percakapan TOPIK I)...',
        'Custom prompt (e.g. TOPIK I daily dialogue)...',
        '맞춤 지시사항 (예: TOPIK I 일상 대화 연습)...',
      );
  String get tutorSandboxApplyCta => _pick(
        'Simpan Personalisasi',
        'Save Personalization',
        '개인화 설정 저장',
      );
  String get ttsCheckMissing => _pick(
        'Data suara Korea (ko-KR) belum terdeteksi di TTS perangkat — periksa pengaturan Google TTS Android.',
        'Korean voice pack (ko-KR) was not detected on device TTS — check Android TTS settings.',
        '기기에 한국어 TTS 음성 데이터가 감지되지 않았습니다. Android 음성 설정을 확인하세요.',
      );

  String get contentLibraryTitle =>
      _pick('Pustaka Buku', 'Book Library', '도서 라이브러리');
  String get contentLibrarySubtitle => _pick(
        'Unduh buku belajar untuk dibaca offline',
        'Download study books for offline reading',
        '오프라인 학습용 도서 다운로드',
      );
  String get contentLibraryOpenCta =>
      _pick('Buka Pustaka', 'Open Library', '라이브러리 열기');
  String get contentStorageTitle =>
      _pick('Kelola Ruang Penyimpanan', 'Manage Storage', '저장 공간 관리');
  String get contentStorageLimitTitle =>
      _pick('Batas Ruang Offline', 'Offline Storage Limit', '오프라인 저장 한도');
  String get contentStorageLimitSubtitle => _pick(
        'Pilih batas maksimum penyimpanan buku di perangkat ini.',
        'Choose the maximum storage for offline books on this device.',
        '이 기기에 저장할 오프라인 도서의 최대 용량을 선택하세요.',
      );
  String contentStorageUsed(String used, String limit) => _pick(
        '$used / $limit terpakai',
        '$used / $limit used',
        '$used / $limit 사용 중',
      );
  String contentDownloadedCount(int count) => _pick(
        '$count buku terunduh',
        '$count books downloaded',
        '도서 $count권 다운로드됨',
      );
  String get contentOfflineBadge => _pick('Offline', 'Offline', '오프라인');
  String get contentPrivateBadge => _pick('Privat', 'Private', '비공개');
  String get contentAvailableOffline =>
      _pick('Tersedia Offline', 'Available Offline', '오프라인 사용 가능');
  String get contentLoadingCatalog => _pick(
        'Memuat katalog buku...',
        'Loading book catalog...',
        '도서 목록을 불러오는 중...',
      );
  String get contentEmptyTitle => _pick(
        'Belum ada buku tersedia',
        'No books available yet',
        '이용 가능한 도서가 아직 없습니다',
      );
  String get contentEmptyBody => _pick(
        'Muat ulang untuk memeriksa katalog buku terbaru.',
        'Refresh to check for the latest study books.',
        '새로고침하여 최신 학습 도서를 확인하세요.',
      );
  String get contentRetryCta => _pick('Coba Lagi', 'Try Again', '다시 시도');
  String get contentForbiddenTitle => _pick(
        'Akses Buku Privat Dibatasi (403)',
        'Private Book Access Restricted (403)',
        '비공개 도서 접근 제한 (403)',
      );
  String get contentForbiddenBody => _pick(
        'Buku berstatus privat memerlukan izin akun pemilik untuk diunduh atau dibuka.',
        'Private books require owner account permission to download or open.',
        '비공개 도서는 소유자 계정 권한이 있어야 다운로드하거나 열 수 있습니다.',
      );
  String get contentOfflineBannerTitle =>
      _pick('Mode Offline Aktif', 'Offline Mode Active', '오프라인 모드 활성화');
  String get contentOfflineBannerBody => _pick(
        'Buku yang sudah terunduh tetap dapat dipelajari offline. Buku belum terunduh membutuhkan koneksi internet.',
        'Downloaded books remain available offline. Undownloaded books require an internet connection.',
        '다운로드한 도서는 오프라인으로 학습할 수 있습니다. 미다운로드 도서는 인터넷 연결이 필요합니다.',
      );
  String get contentNeedInternetTitle => _pick(
      'Butuh Koneksi Internet', 'Internet Connection Required', '인터넷 연결 필요');
  String get contentNeedInternetBody => _pick(
        'Perlu internet untuk mengunduh buku ini.',
        'Internet is required to download this book.',
        '이 도서를 다운로드하려면 인터넷 연결이 필요합니다.',
      );
  String get contentDownloadCta => _pick('Unduh', 'Download', '다운로드');
  String get contentResumeDownloadCta =>
      _pick('Lanjutkan Unduhan', 'Resume Download', '다운로드 이어하기');
  String get contentPauseDownloadCta => _pick('Jeda', 'Pause', '일시정지');
  String get contentOpenBookCta => _pick('Buka', 'Open', '열기');
  String get contentOpenNowCta => _pick('Buka Sekarang', 'Open Now', '지금 열기');
  String get contentDeleteBookCta => _pick('Hapus', 'Delete', '삭제');
  String contentUpdateBookCta(int version) => _pick(
        'Perbarui (v$version)',
        'Update (v$version)',
        '업데이트 (v$version)',
      );
  String get contentCancelCta => _pick('Batal', 'Cancel', '취소');
  String get contentCloseCta => _pick('Tutup', 'Close', '닫기');
  String get contentNoItemsBadge => _pick(
        '0 item • Belum ada item teks siap pakai',
        '0 items • No text items ready yet',
        '0개 항목 • 준비된 텍스트 항목 없음',
      );
  String contentItemCount(int count) =>
      _pick('$count item', '$count items', '$count개 항목');
  String get contentDownloadPreviewTitle =>
      _pick('Konfirmasi Unduh Buku', 'Confirm Book Download', '도서 다운로드 확인');
  String contentDownloadPreviewBody(String title, String size) => _pick(
        'Unduh "$title" ($size) agar dapat dipelajari kapan saja secara offline?',
        'Download "$title" ($size) so you can study anytime offline?',
        '"$title" ($size) 도서를 다운로드하여 오프라인에서도 학습할까요?',
      );
  String get contentDownloadDoneTitle =>
      _pick('Unduhan Selesai!', 'Download Complete!', '다운로드 완료!');
  String contentDownloadDoneBody(String title) => _pick(
        '"$title" siap dipelajari secara offline.',
        '"$title" is ready for offline study.',
        '"$title" 도서를 이제 오프라인으로 학습할 수 있습니다.',
      );
  String get contentDeleteConfirmTitle =>
      _pick('Hapus Buku Offline?', 'Delete Offline Book?', '오프라인 도서 삭제');
  String contentDeleteConfirmBody(String title) => _pick(
        'Hapus salinan offline "$title" untuk mengosongkan ruang penyimpanan?',
        'Remove the offline copy of "$title" to free up storage space?',
        '"$title" 오프라인 사본을 삭제하여 저장 공간을 확보할까요?',
      );
  String get contentStorageLimitExceededBody => _pick(
        'Ruang penyimpanan offline penuh. Naikkan batas ruang atau hapus buku lama.',
        'Offline storage limit reached. Increase the limit or delete older books.',
        '오프라인 저장 한도에 도달했습니다. 한도를 늘리거나 기존 도서를 삭제하세요.',
      );
  String contentKindLabel(String kind) => switch (kind) {
        'kosakata' => _pick('Kosakata', 'Vocabulary', '어휘'),
        'tata_bahasa' => _pick('Tata Bahasa', 'Grammar', '문법'),
        'teks' => _pick('Teks Bacaan', 'Reading', '읽기'),
        _ => kind,
      };
  String get contentAudioDevTitle =>
      _pick('Audio Listening', 'Audio Listening', '듣기 오디오');
  String get contentAudioDevSubtitle => _pick(
        'Paket audio TOPIK & rekaman penutur asli',
        'TOPIK audio packs & native recordings',
        'TOPIK 듣기 팩 및 원어민 음성',
      );
  String get contentFeatureInDevTitle => _pick(
        'Fitur sedang dalam pengembangan',
        'Feature in development',
        '기능 개발 중',
      );
  String get contentFeatureInDevBody => _pick(
        'Fitur sedang dalam pengembangan. Saat ini kamu dapat memakai Voice Over (TTS) pada buku kosakata dan teks bacaan.',
        'This feature is currently in development. For now, you can use Voice Over (TTS) in vocabulary and reading books.',
        '현재 개발 중인 기능입니다. 지금은 어휘 및 읽기 도서의 음성 안내(TTS)를 사용할 수 있습니다.',
      );
  String get contentStudyEmpty => _pick(
        'Belum ada item lokal untuk buku ini.',
        'No local items found for this book.',
        '이 도서의 로컬 학습 항목이 없습니다.',
      );
  String contentStudyItemCounter(int current, int total) => _pick(
        'Item $current / $total',
        'Item $current / $total',
        '$current / $total 항목',
      );
  String get contentStudyFinishCta =>
      _pick('Selesai Bab', 'Finish Chapter', '단원 완료');
  String get contentStudyDoneTitle =>
      _pick('Sesi Bacaan Selesai!', 'Study Session Complete!', '학습 완료!');
  String contentStudyDoneBody(String title, int count) => _pick(
        'Kamu telah menyelesaikan $count item dari "$title" secara offline.',
        'You completed $count items from "$title" offline.',
        '"$title"에서 $count개 항목을 오프라인으로 완료했습니다.',
      );
  String get contentStudyBackToLibrary =>
      _pick('Kembali ke Pustaka', 'Back to Library', '라이브러리로 돌아가기');
  String get contentSettingsLibraryTitle => _pick(
        'Kelola Buku & Ruang Offline',
        'Manage Books & Offline Storage',
        '도서 및 오프라인 저장소 관리',
      );
  String get contentSettingsLibrarySub => _pick(
        'Unduh buku, atur batas ruang, dan baca tanpa internet',
        'Download books, set storage limits, and read offline',
        '도서 다운로드, 저장 한도 설정 및 오프라인 읽기',
      );
  String contentDownloadingProgress(int done, int total) => _pick(
        'Mengunduh $done / $total item...',
        'Downloading $done / $total items...',
        '$done / $total 항목 다운로드 중...',
      );
  String contentPausedProgress(int done, int total) => _pick(
        'Terjeda di $done / $total item',
        'Paused at $done / $total items',
        '$done / $total 항목에서 일시정지됨',
      );
  String get contentGrammarPatternLabel =>
      _pick('Pola Tata Bahasa', 'Grammar Pattern', '문법 패턴');
  String get contentReadingPassageLabel =>
      _pick('Teks Bacaan', 'Reading Passage', '읽기 지문');
  String get contentVocabCardLabel =>
      _pick('Kartu Kosakata', 'Vocabulary Card', '어휘 카드');
  String get contentHideMeaning =>
      _pick('Sembunyikan Arti', 'Hide Meaning', '뜻 숨기기');
  String get contentRefreshTooltip => _pick('Muat Ulang', 'Refresh', '새로고침');
  String get settingsShortLabel => _pick('Pengaturan', 'Settings', '설정');
  String get emailHint =>
      _pick('nama@email.com', 'name@email.com', 'name@email.com');
  String get passwordHint =>
      _pick('Masukkan kata sandi', 'Enter password', '비밀번호 입력');
  String get showPasswordLabel =>
      _pick('Tampilkan kata sandi', 'Show password', '비밀번호 보기');
  String get hidePasswordLabel =>
      _pick('Sembunyikan kata sandi', 'Hide password', '비밀번호 숨기기');
  String get socialLiveStatus =>
      _pick('Live WebSocket', 'Live WebSocket', '실시간 연결됨');
  String get socialOfflineStatus => _pick('Mode Lokal', 'Local Mode', '로컬 모드');
  String get tutorSandboxShortLabel => _pick('Sandbox', 'Sandbox', '샌드박스');
  String get tutorWelcomeTitle => _pick(
        'Halo! Saya Tutor 이음',
        'Hi! I am Tutor 이음',
        '안녕하세요! 튜터 이음입니다',
      );
  String get tutorWelcomeSubtitle => _pick(
        'Tanya Bahasa Korea, TOPIK, budaya Korea, atau fitur aplikasi Ieum.',
        'Ask about Korean, TOPIK, Korean culture, or Ieum app features.',
        '한국어, TOPIK, 한국 문화, 이음 앱 기능을 물어보세요.',
      );
  String get tutorScopeTitle => _pick(
        'Batasan Topik Tutor',
        'Tutor Topic Boundaries',
        '튜터 대화 범위',
      );
  String get tutorScopeBody => _pick(
        'Fokus pada Bahasa Korea & TOPIK, budaya Korea, persona Tutor 이음, serta panduan aplikasi Ieum.',
        'Focused on Korean & TOPIK, Korean culture, Tutor 이음 persona, and Ieum app help.',
        '한국어·TOPIK, 한국 문화, 튜터 이음 소개, 이음 앱 안내에 집중합니다.',
      );
  String get tutorResetChat => _pick('Mulai Chat Baru', 'New Chat', '새 대화 시작');
  String get tutorBackLabel => _pick('Kembali', 'Back', '뒤로');
  String get tutorSettingsLabel =>
      _pick('Pengaturan tutor', 'Tutor settings', '튜터 설정');
  String get tutorEmptyHeading => '오늘 뭐 했어요?';
  String get tutorEmptySubheading => _pick(
        'Ceritakan harimu, saya bantu koreksi.',
        'Tell me about your day, I will help correct it.',
        '오늘 있었던 일을 말해 보세요. 자연스럽게 고쳐 드릴게요.',
      );
  List<({String title, String subtitle, String prompt})>
      get tutorStarterItems => switch (lang) {
            PreferredLanguage.id => const [
                (
                  title: 'Latihan percakapan',
                  subtitle: 'Ngobrol santai sesuai levelmu',
                  prompt: 'Ayo latihan percakapan santai sesuai levelku',
                ),
                (
                  title: 'Koreksi kalimatku',
                  subtitle: 'Tulis satu kalimat Korea',
                  prompt: 'Tolong koreksi kalimat bahasa Koreaku',
                ),
                (
                  title: 'Contoh kalimat TOPIK I',
                  subtitle: 'Lengkap dengan artinya',
                  prompt: 'Contoh kalimat TOPIK I',
                ),
              ],
            PreferredLanguage.en => const [
                (
                  title: 'Conversation practice',
                  subtitle: 'Casual chat at your level',
                  prompt:
                      'Let us practice casual Korean conversation at my level',
                ),
                (
                  title: 'Correct my sentence',
                  subtitle: 'Write one Korean sentence',
                  prompt: 'Please correct my Korean sentence',
                ),
                (
                  title: 'TOPIK I example sentences',
                  subtitle: 'Complete with meanings',
                  prompt: 'TOPIK I example sentence',
                ),
              ],
            PreferredLanguage.ko => const [
                (
                  title: '회화 연습',
                  subtitle: '내 수준에 맞춰 편하게 대화하기',
                  prompt: '내 수준에 맞춰 편하게 한국어 회화 연습해요',
                ),
                (
                  title: '내 문장 교정하기',
                  subtitle: '한국어 문장 하나 써 보기',
                  prompt: '내가 쓴 한국어 문장을 교정해 줘',
                ),
                (
                  title: 'TOPIK I 예문',
                  subtitle: '뜻과 함께 확인하기',
                  prompt: 'TOPIK I 예문 알려줘',
                ),
              ],
          };
  String get tutorDictateLabel =>
      _pick('Dikte suara', 'Voice dictation', '음성 입력');
  String get tutorWaitingSemantics => _pick(
        'Tutor sedang menyusun jawaban',
        'Tutor is composing a reply',
        '튜터가 답변을 작성하고 있습니다',
      );
  String get tutorWaitingSlowLabel => _pick(
        'Masih menyusun jawaban…',
        'Still composing a reply…',
        '아직 답변을 정리하고 있어요…',
      );
  String get tutorRetryCta => _pick('Coba lagi', 'Try again', '다시 시도');
  String get tutorScrollToBottomLabel =>
      _pick('Ke bawah', 'Scroll to bottom', '맨 아래로');
  String get tutorPlayAudioLabel => _pick('Putar suara', 'Play audio', '음성 재생');
  String get tutorPlaySlowLabel =>
      _pick('Putar pelan', 'Play slowly', '느리게 재생');
  String get tutorCheckSpeechLabel =>
      _pick('Cek ucapan', 'Check pronunciation', '발음 확인');
  String get tutorCorrectionPrefix => _pick('Koreksi', 'Correction', '교정');
  String get tutorNewChatConfirmTitle => _pick(
        'Mulai chat baru?',
        'Start a new chat?',
        '새 대화를 시작할까요?',
      );
  String get tutorNewChatConfirmBody => _pick(
        'Riwayat percakapan saat ini akan dihapus dari perangkat ini.',
        'The current conversation history will be cleared from this device.',
        '현재 대화 기록이 이 기기에서 삭제됩니다.',
      );
  String get tutorNewChatConfirmCta => _pick(
        'Hapus & Mulai Baru',
        'Clear & Start New',
        '삭제하고 새로 시작',
      );
  String get tutorCancelCta => _pick('Batal', 'Cancel', '취소');
  String get tutorErrorTimeout => _pick(
        'Koneksi terlalu lama. Coba kirim ulang sebentar lagi.',
        'Connection timed out. Please try again shortly.',
        '응답 시간이 초과되었어요. 잠시 후 다시 시도해 주세요.',
      );
  String get tutorErrorNetwork => _pick(
        'Tidak dapat terhubung ke server. Memakai mode lokal sementara.',
        'Could not reach the server. Using local mode for now.',
        '서버에 연결할 수 없어 임시로 로컬 모드를 사용해요.',
      );
  String get tutorErrorUnauthorized => _pick(
        'Sesi masuk berakhir. Masuk ulang untuk memakai tutor online.',
        'Session expired. Sign in again to use the online tutor.',
        '로그인 세션이 만료되었어요. 온라인 튜터를 쓰려면 다시 로그인해 주세요.',
      );
  String get tutorErrorRateLimit => _pick(
        'Terlalu banyak permintaan. Tunggu sebentar lalu coba lagi.',
        'Too many requests. Wait a moment and try again.',
        '요청이 너무 많아요. 잠시 후 다시 시도해 주세요.',
      );
  String get tutorErrorGeneric => _pick(
        'Gagal memuat jawaban online. Coba lagi.',
        'Could not load online reply. Please try again.',
        '온라인 답변을 불러오지 못했어요. 다시 시도해 주세요.',
      );
  List<String> get tutorStarterPrompts => switch (lang) {
        PreferredLanguage.id => const [
            'Siapa kamu?',
            'Apa saja fitur Ieum?',
            'Budaya sopan santun Korea',
            'Contoh kalimat TOPIK I',
          ],
        PreferredLanguage.en => const [
            'Who are you?',
            'What are Ieum features?',
            'Korean etiquette & culture',
            'TOPIK I example sentence',
          ],
        PreferredLanguage.ko => const [
            '당신은 누구세요?',
            '이음 앱 기능 알려줘',
            '한국 예절과 문화',
            'TOPIK I 예문 알려줘',
          ],
      };

  String tutorSkillLabel(String code) => switch (code) {
        'general' => _pick('Umum', 'General', '일반'),
        'reading' => _pick('Membaca', 'Reading', '읽기'),
        'listening' => _pick('Mendengar', 'Listening', '듣기'),
        'writing' => _pick('Menulis', 'Writing', '쓰기'),
        'speaking' => _pick('Berbicara', 'Speaking', '말하기'),
        'grammar' => _pick('Tata Bahasa', 'Grammar', '문법'),
        _ => code,
      };

  String tutorStyleLabel(String code) => switch (code) {
        'gentle' => _pick('Ramah', 'Gentle', '친절함'),
        'structured' => _pick('Terstruktur', 'Structured', '체계적'),
        'exam_coach' => _pick('Pelatih Ujian', 'Exam Coach', '시험 코치'),
        _ => code,
      };

  String get feedTypeNote => _pick('Catatan', 'Note', '메모');
  String get feedTypeStreak => _pick('Streak', 'Streak', '연속');
  String get feedTypeMilestone => _pick('Target', 'Milestone', '목표');
  String get socialEmptyFriends => _pick(
        'Belum ada teman. Tambahkan lewat @username di atas.',
        'No friends yet. Add one by @username above.',
        '아직 친구가 없어요. 위에서 @아이디로 추가해 보세요.',
      );
  String get socialEmptyFeeds => _pick(
        'Belum ada kiriman. Bagikan progres belajarmu hari ini!',
        'No posts yet. Share your study progress today!',
        '아직 피드가 없어요. 오늘의 학습 기록을 공유해 보세요!',
      );
  String get friendRequestsTitle => _pick(
        'Permintaan Pertemanan',
        'Friend Requests',
        '친구 요청',
      );
  String get acceptFriendCta => _pick('Terima', 'Accept', '수락');
  String get declineFriendCta => _pick('Tolak', 'Decline', '거절');
  String get pendingRequestLabel => _pick('Menunggu', 'Pending', '대기 중');
  String get incomingRequestSubtitle => _pick(
        'ingin berteman denganmu',
        'wants to be friends',
        '친구 요청을 보냈어요',
      );

  String get contentImportBookCta => _pick(
        'Impor Buku',
        'Import Book',
        '책 가져오기',
      );
  String get contentImportTitleLabel => _pick(
        'Judul Buku',
        'Book Title',
        '책 제목',
      );
  String get contentImportKindLabel => _pick('Jenis', 'Kind', '유형');
  String get contentImportLevelLabel => _pick('Level', 'Level', '레벨');
  String get contentImportRightsLabel => _pick(
        'Dasar Hak Konten',
        'Content Rights Basis',
        '콘텐츠 권리 구분',
      );
  String get contentImportNotice => _pick(
        'Dokumen diproses di server (ekstraksi teks/OCR) dan disimpan sebagai buku pribadi.',
        'Documents are processed on the server (text/OCR) and saved as private books.',
        '문서는 서버에서 처리(텍스트/OCR)되며 개인 전용 책으로 저장됩니다.',
      );
  String get contentImportFilePathLabel => _pick(
        'Path file lokal (.md, .csv, .tsv, .pdf) — opsional',
        'Local file path (.md, .csv, .tsv, .pdf) — optional',
        '로컬 파일 경로 (.md, .csv, .tsv, .pdf) — 선택',
      );
  String get contentImportPasteLabel => _pick(
        'Atau tempel catatan Markdown / CSV di sini',
        'Or paste Markdown / CSV notes here',
        '또는 여기에 Markdown / CSV 노트를 붙여넣으세요',
      );
  String get contentImportSubmitCta => _pick(
        'Unggah & Proses',
        'Upload & Process',
        '업로드 및 처리',
      );
  String get contentImportReviewCta => _pick(
        'Tinjau',
        'Review',
        '검토',
      );
  String get contentImportPublishCta => _pick(
        'Terbitkan',
        'Publish',
        '게시',
      );
  String get contentImportApproveCta => _pick(
        'Setujui',
        'Approve',
        '승인',
      );
  String get contentImportDiscardCta => _pick(
        'Buang',
        'Discard',
        '삭제',
      );
  String get contentImportReviewTitle => _pick(
        'Tinjau Item Impor',
        'Review Imported Items',
        '가져온 항목 검토',
      );
  String get contentImportNoReviewItems => _pick(
        'Semua item sudah siap diterbitkan.',
        'All items are ready to publish.',
        '모든 항목을 게시할 준비가 되었습니다.',
      );
  String contentImportStatusLabel(String status) => switch (status) {
        'queued' => _pick('Antre', 'Queued', '대기 중'),
        'extracting' => _pick('Ekstraksi', 'Extracting', '추출 중'),
        'classifying' => _pick('Klasifikasi', 'Classifying', '분류 중'),
        'enriching' => _pick('Pengayaan', 'Enriching', '보강 중'),
        'awaiting_review' => _pick('Perlu Tinjau', 'Needs Review', '검토 필요'),
        'published' => _pick('Terbit', 'Published', '게시됨'),
        'failed' => _pick('Gagal', 'Failed', '실패'),
        'cancelled' => _pick('Dibatalkan', 'Cancelled', '취소됨'),
        _ => status,
      };

  String get tutorModeChatLabel => _pick('Chat', 'Chat', '채팅');
  String get tutorModeVoiceLabel => _pick('Ngobrol', 'Talk', '대화');
  String get tutorVoiceMicNotice => _pick(
        'Suara diubah menjadi teks di perangkat lalu dikirim ke Tutor Ieum. Audio mentah tidak disimpan.',
        'Speech is transcribed on-device and sent to Tutor Ieum. Raw audio is not stored.',
        '음성은 기기에서 텍스트로 변환되어 튜터 이음에 전송되며 원본 오디오는 저장되지 않습니다.',
      );
  String get tutorVoicePauseCta => _pick('Jeda', 'Pause', '일시정지');
  String get tutorVoiceResumeCta => _pick('Lanjutkan', 'Resume', '계속하기');
  String get tutorVoiceTranscriptCta =>
      _pick('Transkrip', 'Transcript', '대화 기록');
  String get tutorVoiceOfflineFallback => _pick(
        'Mode offline aktif — memakai latihan frasa lokal.',
        'Offline mode active — using local phrase practice.',
        '오프라인 모드 — 로컬 회화 연습으로 진행합니다.',
      );
  String get tutorOrbIdleLabel => _pick('Siap', 'Ready', '대기 중');
  String get tutorOrbIdleHint =>
      _pick('Ketuk orb untuk mulai bicara', 'Tap orb to speak', '오브를 눌러 말하세요');
  String get tutorOrbListeningLabel =>
      _pick('Mendengarkan', 'Listening', '듣는 중');
  String get tutorOrbListeningHint => _pick(
        'Ketuk orb saat selesai bicara',
        'Tap orb when done speaking',
        '말을 마치면 오브를 누르세요',
      );
  String get tutorOrbThinkingLabel => _pick('Berpikir', 'Thinking', '생각 중');
  String get tutorOrbThinkingHint =>
      _pick('Ketuk orb untuk membatalkan', 'Tap orb to cancel', '오브를 눌러 취소하세요');
  String get tutorOrbSpeakingLabel => _pick('Berbicara', 'Speaking', '말하는 중');
  String get tutorOrbSpeakingHint => _pick(
        'Ketuk orb untuk memotong jawaban',
        'Tap orb to interrupt',
        '오브를 눌러 말을 멈추세요',
      );
  String get tutorOrbPausedLabel => _pick('Jeda', 'Paused', '일시정지');
  String get tutorOrbPausedHint =>
      _pick('Ketuk orb untuk lanjut', 'Tap orb to resume', '오브를 눌러 재개하세요');
  String get tutorOrbOfflineLabel => _pick('Offline', 'Offline', '오프라인');
  String get tutorOrbOfflineHint => _pick(
        'Ketuk orb untuk coba lagi atau pindah ke Chat',
        'Tap orb to retry or switch to Chat',
        '다시 시도하거나 채팅으로 전환하세요',
      );
  String get continueWithGoogle => _pick(
        'Lanjutkan dengan Google',
        'Continue with Google',
        'Google로 계속하기',
      );
  String get googleLinkTitle => _pick(
        'Tautkan Akun Google',
        'Link Google Account',
        'Google 계정 연결',
      );
  String get googleLinkBody => _pick(
        'Email ini sudah terdaftar dengan kata sandi. Masukkan kata sandi lama untuk menautkan.',
        'This email already uses a password. Enter your password to link.',
        '이미 비밀번호 계정이 있습니다. 기존 비밀번호를 입력해 연결하세요.',
      );
  String get googleLinkCta => _pick('Tautkan', 'Link Account', '연결하기');
  String get themeSectionTitle =>
      _pick('Tema Tampilan', 'Display Theme', '화면 테마');
  String get themeSystem => _pick('Sistem', 'System', '시스템');
  String get themeLight => _pick('Terang', 'Light', '라이트');
  String get themeDark => _pick('Gelap', 'Dark', '다크');
  String get themeSky => _pick('Biru Langit', 'Sky Blue', '하늘색');
  String get themeSakura => _pick('Sakura', 'Sakura', '벚꽃');
  String get themeMatcha => _pick('Matcha', 'Matcha', '말차');
  String get themeLavender => _pick('Senja Lavender', 'Lavender Dusk', '라벤더');
  String get themeHanji => _pick('Hanji', 'Hanji', '한지');
  String get islandMapTitle =>
      _pick('Peta Pulau Belajar', 'Learning Island Map', '학습 섬 지도');
  String get roomInventoryCta =>
      _pick('Inventaris Furnitur', 'Furniture Inventory', '가구 인벤토리');
  String get roomCategoryStudy => _pick('Belajar', 'Study', '학습');
  String get roomCategoryTopik => 'TOPIK';
  String get roomCategoryDecor =>
      _pick('Audio & Dekor', 'Audio & Decor', '오디오 & 장식');
  String get avatarSkinToneTitle => _pick('Tone Kulit', 'Skin Tone', '피부 톤');
  String get avatarAnimatedPreviewLabel =>
      _pick('Animasi Voxel', 'Voxel Animation', '복셀 애니메이션');
  String get avatarLayersPreviewLabel =>
      _pick('Kustomisasi', 'Customize', '커스터마이즈');
  String hangulStageLabel(int stage) => switch (stage) {
        1 => _pick(
            'Tahap 1: Tulis dengan panduan penuh',
            'Stage 1: Trace with full guide',
            '1단계: 전체 가이드 따라 쓰기',
          ),
        2 => _pick(
            'Tahap 2: Variasi suku kata',
            'Stage 2: Syllable family variations',
            '2단계: 음절 조합 쓰기',
          ),
        3 => _pick(
            'Tahap 3: Dengar audio, pilih suku kata',
            'Stage 3: Listen & pick syllable',
            '3단계: 소리 듣고 음절 고르기',
          ),
        4 => _pick(
            'Tahap 4: Tulis mandiri tanpa panduan',
            'Stage 4: Write without guide',
            '4단계: 가이드 없이 혼자 쓰기',
          ),
        _ => _pick('Tahap $stage', 'Stage $stage', '$stage단계'),
      };
  String hangulSyllableStepLabel(int step, int total) => _pick(
        'Suku kata $step/$total',
        'Syllable $step/$total',
        '음절 $step/$total',
      );
  String get hangulAudioPrompt => _pick(
        'Putar audio lalu pilih suku kata yang sesuai:',
        'Play audio and pick the matching syllable:',
        '소리를 듣고 알맞은 음절을 고르세요:',
      );
  String hangulRomanizationFallbackHint(String romanization) => _pick(
        'Audio ko-KR belum tersedia — petunjuk bunyi: "$romanization"',
        'ko-KR audio unavailable — sound hint: "$romanization"',
        '한국어 음성 미지원 — 발음 힌트: "$romanization"',
      );
  String get hangulScoreTotalLabel => _pick('Total', 'Total', '총점');
  String get hangulScoreCoverageLabel => _pick('Cakupan', 'Coverage', '포함도');
  String get hangulScorePrecisionLabel => _pick('Presisi', 'Precision', '정확도');
  String get hangulScoreStrokeLabel => _pick('Goresan', 'Strokes', '획순');
  String get hangulFeedbackTooShort => _pick(
        'Goresan terlalu pendek. Tulis lebih besar memenuhi kotak.',
        'Strokes are too short. Write larger inside the box.',
        '획이 너무 짧아요. 칸에 맞춰 크게 써 보세요.',
      );
  String get hangulFeedbackLowCoverage => _pick(
        'Lengkapi bagian huruf yang masih kosong.',
        'Complete the missing parts of the letter.',
        '글자의 빠진 부분을 마저 채워 보세요.',
      );
  String get hangulFeedbackLowPrecision => _pick(
        'Terlalu banyak coretan keluar jalur huruf.',
        'Too many strokes went outside the letter path.',
        '글자 모양에서 벗어난 선이 많아요.',
      );
  String get hangulFeedbackWrongOrder => _pick(
        'Perhatikan jumlah dan arah goresan (kiri → kanan, atas → bawah).',
        'Check stroke count and direction (left → right, top → bottom).',
        '획 수와 방향(왼쪽→오른쪽, 위→아래)을 확인해 보세요.',
      );
  String get hangulMasteredNotice => _pick(
        'Dikuasai (Tahap 4)! Masuk jadwal review mulai besok.',
        'Mastered (Stage 4)! Scheduled for review starting tomorrow.',
        '마스터 완료 (4단계)! 내일부터 복습 대기열에 추가됩니다.',
      );
  String get hangulReviewModeSubtitle => _pick(
        'Mode review: mempertahankan penguasaan Tahap 4 (tidak menaikkan tahap).',
        'Review mode: maintains Stage 4 mastery without skipping stages.',
        '복습 모드: 단계를 건너뛰지 않고 4단계 숙련도를 유지합니다.',
      );
  String get hangulHintShowCta => _pick('Lihat Petunjuk', 'Show Hint', '힌트 보기');
  String get hangulHintHideCta =>
      _pick('Sembunyikan Petunjuk', 'Hide Hint', '힌트 숨기기');
  String hangulHintDetail(int strokeCount, String romanization) => _pick(
        'Petunjuk: $strokeCount goresan • bunyi "$romanization"',
        'Hint: $strokeCount strokes • sound "$romanization"',
        '힌트: $strokeCount획 • 발음 "$romanization"',
      );
  String get todaySessionTitle =>
      _pick('Sesi Hari Ini', "Today's Session", '오늘의 학습');
  String get todaySessionSubtitle => _pick(
        '~10 menit • Review, item lemah & materi baru',
        '~10 min • Reviews, weak items & new material',
        '약 10분 • 복습, 약점 및 새 학습',
      );
  String get todaySessionStartCta =>
      _pick('Mulai Sesi (~10 mnt)', 'Start Session (~10 min)', '학습 시작 (~10분)');
  String todaySessionDueCount(int count) => _pick(
        '$count item siap diulas hari ini',
        '$count items ready to review today',
        '오늘 복습할 항목 $count개',
      );
  String get todaySessionDeferredNotice => _pick(
        'Tunggakan review > 30 item. Fokus selesaikan review dulu sebelum materi baru.',
        'Review backlog > 30 items. Clear reviews before adding new material.',
        '복습 대기 항목이 30개를 넘어 새 학습을 잠시 미루고 복습에 집중합니다.',
      );
  String get todaySessionSummaryTitle =>
      _pick('Ringkasan Sesi Hari Ini', "Today's Session Summary", '오늘의 학습 요약');
  String get todaySessionMasteredLabel =>
      _pick('Dikuasai / Lulus', 'Mastered / Passed', '통과 / 숙달');
  String get todaySessionWeakLabel =>
      _pick('Perlu Dilatih Lagi', 'Needs More Practice', '다시 연습 필요');
  String get todaySessionNextReviewLabel =>
      _pick('Jadwal review berikutnya', 'Next scheduled review', '다음 복습 예정');
  String get todaySessionEmptyTitle => _pick(
        'Semua review hari ini sudah beres!',
        'All reviews for today are complete!',
        '오늘 복습할 항목을 모두 마쳤어요!',
      );
  String get todaySessionDoneCta =>
      _pick('Kembali ke Beranda', 'Back to Home', '홈으로 돌아가기');
  String get grammarCheckpointTitle => _pick(
      'Jalur Checkpoint Tata Bahasa', 'Grammar Checkpoint Path', '문법 체크포인트');
  String get grammarStatusPassed => _pick('Lulus', 'Passed', '통과');
  String get grammarStatusMastered => _pick('Dikuasai', 'Mastered', '마스터');
  String get grammarStatusInProgress =>
      _pick('Sedang Dipelajari', 'In Progress', '학습 중');
  String grammarCpLabel(int cp) => 'CP $cp';
  String grammarReviewExamplesHint(int reviewed, int target) => _pick(
        'Tinjau minimal $target contoh kalimat ($reviewed/$target ditinjau)',
        'Review at least $target examples ($reviewed/$target reviewed)',
        '예문 $target개 이상 확인 ($reviewed/$target 완료)',
      );
  String grammarStartCpCta(int cp) => _pick(
        'Mulai Checkpoint $cp',
        'Start Checkpoint $cp',
        '체크포인트 $cp 시작',
      );
  String get grammarFormulaHintLabel =>
      _pick('Petunjuk Rumus', 'Formula Hint', '문법 힌트');
  String grammarFirstAttemptAccuracy(int pct) => _pick(
        'Akurasi percobaan pertama: $pct%',
        'First-attempt accuracy: $pct%',
        '첫 시도 정확도: $pct%',
      );
  String get grammarRequeuedNotice => _pick(
        'Soal salah akan diulang di akhir sesi (maks. 2×).',
        'Missed questions repeat at the end of the session (max 2×).',
        '틀린 문제는 세션 끝에서 다시 출제됩니다 (최대 2회).',
      );
  String get grammarReviewMasteryCta => _pick(
        'Review Penguasaan (≥ 80%)',
        'Mastery Review (≥ 80%)',
        '마스터 복습 (80% 이상)',
      );
  String get grammarCategoryParticles => _pick(
        'Partikel Inti (조사)',
        'Core Particles (조사)',
        '핵심 조사',
      );
  String get stage5Title => _pick(
        '5 • Penghubung',
        '5 • Connectors',
        '5 • 연결어미',
      );
  String get statusLocked => _pick('Terkunci', 'Locked', '잠김');
  String get statusMasteredBadge => _pick('Dikuasai', 'Mastered', '마스터');
  String placementTestTitle(String islandTitle) => _pick(
        'Tes Penempatan: $islandTitle',
        'Placement Test: $islandTitle',
        '배치 테스트: $islandTitle',
      );
  String get placementTestSubtitle => _pick(
        'Jawab minimal 8 dari 10 soal (≥ 80%) untuk membuka pulau ini lebih awal.',
        'Answer at least 8 of 10 questions (≥ 80%) to unlock this island early.',
        '10문제 중 8문제 이상(80% 이상) 맞히면 이 섬을 미리 열 수 있어요.',
      );
  String get placementSubmitCta =>
      _pick('Kirim Jawaban', 'Submit Answers', '답안 제출');
  String placementPassedMessage(int pct) => _pick(
        'Lulus $pct%! Pulau berhasil dibuka.',
        'Passed with $pct%! Island unlocked.',
        '$pct% 통과! 섬이 열렸어요.',
      );
  String placementFailedMessage(int pct) => _pick(
        'Skor $pct% (butuh ≥ 80%). Pelajari pulau sebelumnya atau coba lagi.',
        'Score $pct% (needs ≥ 80%). Master the previous island or retry.',
        '$pct%입니다 (80% 이상 필요). 이전 섬을 마스터하거나 다시 도전하세요.',
      );
  String get friendsQuickLink =>
      _pick('Teman & Feed', 'Friends & Feed', '친구 및 피드');
  String get closeCta => _pick('Tutup', 'Close', '닫기');
  String get profileEditCosmetics =>
      _pick('Edit Kosmetik Avatar', 'Edit Avatar Cosmetics', '아바타 꾸미기');
  String get profileEditCosmeticsSub => _pick(
      'Rambut, pakaian, ekspresi & aksesori',
      'Hair, outfits, expressions & accessories',
      '헤어, 의상, 표정 및 액세서리');
  String get profileStatsMenu =>
      _pick('Statistik Belajar', 'Study Statistics', '학습 통계');
  String get profileStatsMenuSub => _pick(
      'Heatmap, akurasi, item lemah & TOPIK',
      'Heatmap, accuracy, weak items & TOPIK',
      '히트맵, 정확도, 취약 항목 및 TOPIK');
  String get profileFriendsMenuSub => _pick(
      'Feed teman, daftar & papan mingguan',
      'Friends feed, list & weekly board',
      '친구 피드, 목록 및 주간 순위');
  String get profileRoomMenuSub => _pick('Atur furnitur & misi penguasaan',
      'Arrange furniture & mastery missions', '가구 배치 및 마스터 미션');
  String get profileSettingsMenuSub => _pick('Bahasa, suara, tema & akun',
      'Language, sound, theme & account', '언어, 사운드, 테마 및 계정');
  String get statsRange7d => _pick('7 Hari', '7 Days', '7일');
  String get statsRange30d => _pick('30 Hari', '30 Days', '30일');
  String get statsRangeAll => _pick('Semua', 'All', '전체');
  String get statsAccuracyLabel => _pick('Akurasi', 'Accuracy', '정확도');
  String get statsStudyTimeLabel =>
      _pick('Waktu Belajar', 'Study Time', '학습 시간');
  String get statsHeatmapTitle =>
      _pick('Heatmap Aktivitas', 'Activity Heatmap', '학습 히트맵');
  String get statsSkillMasteryTitle =>
      _pick('Penguasaan Skill', 'Skill Mastery', '영역별 숙련도');
  String get statsWeakItemsTitle => _pick('Item Lemah', 'Weak Items', '취약 항목');
  String get statsReviewScheduleTitle =>
      _pick('Jadwal Review', 'Review Schedule', '복습 일정');
  String get statsTopikHistoryTitle =>
      _pick('Riwayat TOPIK', 'TOPIK History', 'TOPIK 기록');
  String get statsEmptyActivity => _pick(
      'Belum ada aktivitas belajar pada rentang ini.',
      'No study activity in this range yet.',
      '이 기간에 학습 기록이 아직 없어요.');
  String get statsEmptyWeak => _pick('Tidak ada item lemah saat ini.',
      'No weak items right now.', '현재 취약 항목이 없어요.');
  String get statsEmptyTopik => _pick('Belum ada riwayat simulasi TOPIK.',
      'No TOPIK simulation history yet.', '아직 TOPIK 모의고사 기록이 없어요.');
  String get statsDueToday => _pick('Hari ini', 'Today', '오늘');
  String get statsDueTomorrow => _pick('Besok', 'Tomorrow', '내일');
  String get statsDueWeek => _pick('Minggu ini', 'This week', '이번 주');
  String get socialTabFeed => _pick('Feed', 'Feed', '피드');
  String get socialTabFriends => _pick('Daftar Teman', 'Friends', '친구 목록');
  String get socialTabWeekly =>
      _pick('Papan Mingguan', 'Weekly Board', '주간 순위');
  String get socialAddFriendCta => _pick('Tambah Teman', 'Add Friend', '친구 추가');
  String get socialOutgoingTitle =>
      _pick('Menunggu Konfirmasi', 'Pending Sent', '보낸 요청');
  String get socialEmptyOutgoing => _pick('Tidak ada permintaan tertunda.',
      'No pending sent requests.', '대기 중인 보낸 요청이 없어요.');
  String get roomModeArrange => _pick('Atur', 'Arrange', '배치');
  String get roomModeInventory => _pick('Inventori', 'Inventory', '인벤토리');
  String get roomModeMissions => _pick('Misi', 'Missions', '미션');
  String get roomUnlockedLabel => _pick('Terbuka', 'Unlocked', '잠금 해제');
  String get roomLockedLabel => _pick('Terkunci', 'Locked', '잠김');

  String formatBookImportIssue(BookImportIssue issue) {
    final msg = switch (issue.code) {
      BookImportIssueCode.emptyFile => _pick(
          'File kosong, isi catatan atau pilih file lain.',
          'File is empty. Add notes or choose another file.',
          '파일이 비어 있습니다. 내용을 입력하거나 다른 파일을 선택하세요.',
        ),
      BookImportIssueCode.fileTooLarge => _pick(
          'Ukuran file melebihi batas 50 MB.',
          'File exceeds the 50 MB limit.',
          '파일 크기가 50MB 제한을 초과했습니다.',
        ),
      BookImportIssueCode.unsupportedFormat => _pick(
          'Format file tidak didukung (gunakan .md, .txt, .csv, .tsv, atau PDF berteks).',
          'Unsupported format (use .md, .txt, .csv, .tsv, or text-based PDF).',
          '지원하지 않는 형식입니다(.md, .txt, .csv, .tsv, 텍스트 PDF 사용).',
        ),
      BookImportIssueCode.invalidUtf8 => _pick(
          'File teks harus menggunakan encoding UTF-8.',
          'Text file must use UTF-8 encoding.',
          '텍스트 파일은 UTF-8 인코딩이어야 합니다.',
        ),
      BookImportIssueCode.imageResidue => _pick(
          'Hapus tag atau tautan gambar agar impor bersih.',
          'Remove image tags or links for a clean import.',
          '깔끔한 가져오기를 위해 이미지 태그나 링크를 제거하세요.',
        ),
      BookImportIssueCode.missingHangul => _pick(
          'Kolom atau teks Korea wajib memuat huruf Hangul.',
          'Korean column or prompt must contain Hangul.',
          '한국어 항목에는 한글이 포함되어야 합니다.',
        ),
      BookImportIssueCode.missingMeaning => _pick(
          'Arti atau terjemahan tidak boleh kosong.',
          'Meaning or translation cannot be empty.',
          '뜻이나 번역이 비어 있을 수 없습니다.',
        ),
      BookImportIssueCode.incompleteChoices => _pick(
          'Soal pilihan ganda harus memiliki tepat 4 opsi.',
          'Multiple-choice question must have exactly 4 options.',
          '객관식 문항에는 정확히 4개의 선택지가 있어야 합니다.',
        ),
      BookImportIssueCode.duplicateOrEmptyChoices => _pick(
          'Opsi pilihan ganda tidak boleh kosong atau ganda.',
          'Multiple-choice options cannot be empty or duplicated.',
          '객관식 선택지는 비어 있거나 중복될 수 없습니다.',
        ),
      BookImportIssueCode.missingAnswerKey => _pick(
          'Tambahkan baris "Kunci: 1" sampai "4" (atau A–D).',
          'Add an answer line such as "Kunci: 1" to "4" (or A–D).',
          '"정답: 1"~"4"(또는 A–D) 줄을 추가하세요.',
        ),
      BookImportIssueCode.missingExplanation => _pick(
          'Blok tata bahasa wajib memiliki baris penjelasan.',
          'Grammar block must include an explanation line.',
          '문법 블록에는 설명 줄이 반드시 필요합니다.',
        ),
      BookImportIssueCode.noExtractableItems => _pick(
          'Tidak ditemukan kosakata, tata bahasa, soal, atau bacaan yang valid.',
          'No valid vocabulary, grammar, quiz, or reading blocks found.',
          '유효한 어휘, 문법, 문제 또는 읽기 항목을 찾지 못했습니다.',
        ),
    };
    return _pick(
      'Baris ${issue.line}: $msg',
      'Line ${issue.line}: $msg',
      '${issue.line}행: $msg',
    );
  }
}
