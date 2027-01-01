# Grammar Content Review — `grammar_v1.json`

Status: **Proposed** (menunggu pemeriksaan manusia sebelum ditambah kategori lain: Konjugasi, Ekspresi, Penghubung)

Sumber data: `app/assets/learning/grammar_v1.json`

## Kategori 1: Partikel Inti (`partikel` / `조사`)

### 1. `은 / 는` (`part_eun_neun`)
- **Aturan**: Menandai topik kalimat atau kontras. Pakai `은` setelah konsonan (batchim), `는` setelah vokal.
- **Contoh**:
  1. 저는 매일 아침 한국어를 공부해요. — *Saya belajar bahasa Korea setiap pagi.* / *I study Korean every morning.*
  2. 오늘 날씨는 아주 따뜻해요. — *Cuaca hari ini sangat hangat.* / *Today's weather is very warm.*
  3. 한국 음식은 맵지만 맛있어요. — *Makanan Korea pedas tetapi enak.* / *Korean food is spicy but delicious.*
  4. 동생은 학생이고, 저는 회사원이에요. — *Adik saya pelajar, sedangkan saya karyawan.* / *My younger sibling is a student, and I am an office worker.*
- **Soal**:
  1. `[cloze]` `학생(   ) 도서관에서 공부해요.` → **은**
  2. `[contrast]` `사과는 좋아하지만 바나나(   ) 안 먹어요.` → **는**
  3. `[combination]` `Gabungkan '어머니' + partikel topik:` → **어머니는**
  4. `[error_detection]` `Pilih kalimat yang penggunaan partikelnya BENAR:` → **고양이는 귀여워요.**

### 2. `이 / 가` (`part_i_ga`)
- **Aturan**: Menandai subjek gramatikal atau fokus baru. Pakai `이` setelah konsonan, `가` setelah vokal.
- **Contoh**:
  1. 지금 시간이 있어요? — *Apakah sekarang ada waktu?* / *Do you have time right now?*
  2. 밖에 비가 많이 와요. — *Di luar turun hujan deras.* / *It is raining heavily outside.*
  3. 교실에 의자가 많아요. — *Di ruang kelas ada banyak kursi.* / *There are many chairs in the classroom.*
  4. 누가 한국어를 가르쳐요? — *Siapa yang mengajar bahasa Korea?* / *Who teaches Korean?*
- **Soal**:
  1. `[cloze]` `오늘 바람(   ) 시원해요.` → **이**
  2. `[contrast]` `가방 안에 책상 위 지갑(   ) 있어요.` → **이**
  3. `[combination]` `Gabungkan '커피' + partikel subjek:` → **커피가**
  4. `[error_detection]` `Pilih kalimat yang penggunaan subjeknya TEPAT:` → **강아지가 자요.**

### 3. `을 / 를` (`part_eul_reul`)
- **Aturan**: Menandai objek langsung kata kerja. Pakai `을` setelah konsonan, `를` setelah vokal.
- **Contoh**:
  1. 아침마다 따뜻한 차를 마셔요. — *Setiap pagi saya minum teh hangat.* / *I drink warm tea every morning.*
  2. 저는 도서관에서 책을 읽어요. — *Saya membaca buku di perpustakaan.* / *I read a book at the library.*
  3. 주말에 친구하고 영화를 봐요. — *Akhir pekan saya menonton film bersama teman.* / *I watch a movie with a friend on the weekend.*
  4. 어제 시장에서 사과를 샀어요. — *Kemarin saya membeli apel di pasar.* / *Yesterday I bought apples at the market.*
- **Soal**:
  1. `[cloze]` `지금 점심(   ) 먹어요.` → **을**
  2. `[contrast]` `저녁에 한국 음악(   ) 들어요.` → **을**
  3. `[combination]` `Gabungkan '사진' + partikel objek:` → **사진을**
  4. `[error_detection]` `Pilih kalimat dengan partikel objek yang BENAR:` → **편지를 써요.**

### 4. `에 / 에서` (`part_e_eseo`)
- **Aturan**: `에` untuk tujuan perpindahan, waktu, atau lokasi statis (`있다/없다`); `에서` untuk tempat berlangsungnya aksi.
- **Contoh**:
  1. 지금 학교에 가요. — *Sekarang saya pergi ke sekolah.* / *I am going to school now.*
  2. 학교에서 친구를 만나요. — *Saya bertemu teman di sekolah.* / *I meet my friend at school.*
  3. 오전 9시에 수업이 시작해요. — *Kelas dimulai pada pukul 9 pagi.* / *Class starts at 9 a.m.*
  4. 카페에서 한국어 숙제를 해요. — *Saya mengerjakan PR bahasa Korea di kafe.* / *I do my Korean homework at a cafe.*
- **Soal**:
  1. `[cloze]` `식당(   ) 비빔밥을 먹어요.` → **에서**
  2. `[contrast]` `내일 서울역(   ) 가요.` → **에**
  3. `[combination]` `Lengkapi: '방(   ) 책상이 있어요.'` → **에**
  4. `[error_detection]` `Pilih kalimat yang penggunaan 에/에서-nya SALAH:` → **도서관에 책을 읽어요.**

### 5. `도` (`part_do`)
- **Aturan**: Berarti "juga" atau "pun". Tidak berubah bentuk setelah vokal maupun konsonan.
- **Contoh**:
  1. 저도 한국어를 배우고 싶어요. — *Saya juga ingin belajar bahasa Korea.* / *I also want to learn Korean.*
  2. 오늘도 도서관에 가요. — *Hari ini juga saya pergi ke perpustakaan.* / *Today too, I am going to the library.*
  3. 사과가 맛있고 배도 맛있어요. — *Apel enak dan pir juga enak.* / *Apples are delicious and pears are delicious too.*
  4. 주말에는 친구도 만나고 운동도 해요. — *Di akhir pekan saya juga bertemu teman dan berolahraga.* / *On weekends I meet friends and exercise too.*
- **Soal**:
  1. `[cloze]` `형은 키가 커요. 동생(   ) 키가 커요.` → **도**
  2. `[contrast]` `어제 비가 왔어요. 오늘(   ) 비가 와요.` → **도**
  3. `[combination]` `Gabungkan '수요일' + 'juga':` → **수요일에도**
  4. `[error_detection]` `Pilih kalimat yang penggunaan 도-nya BENAR:` → **물도 마셔요.**

### 6. `와 / 과 / (이)랑` (`part_wa_gwa`)
- **Aturan**: Berarti "dan / bersama". `과`/`이랑` setelah konsonan, `와`/`랑` setelah vokal.
- **Contoh**:
  1. 빵과 우유를 샀어요. — *Saya membeli roti dan susu.* / *I bought bread and milk.*
  2. 커피와 케이크를 주문했어요. — *Saya memesan kopi dan kue.* / *I ordered coffee and cake.*
  3. 주말에 가족이랑 여행을 가요. — *Akhir pekan saya pergi berwisata bersama keluarga.* / *I am going on a trip with my family on the weekend.*
  4. 오늘 친구랑 도서관에서 공부해요. — *Hari ini saya belajar di perpustakaan bersama teman.* / *Today I study at the library with a friend.*
- **Soal**:
  1. `[cloze]` `책상 위에 연필(   ) 공책이 있어요.` → **과**
  2. `[contrast]` `바나나(   ) 딸기를 좋아해요.` → **와**
  3. `[combination]` `Gabungkan '선생님' + '(이)랑':` → **선생님이랑**
  4. `[error_detection]` `Pilih kalimat yang BENAR:` → **사과와 오렌지가 있어요.**

### 7. `(으)로` (`part_euro`)
- **Aturan**: Menandai arah tujuan atau alat/sarana. Pakai `로` setelah vokal atau `ㄹ`; `으로` setelah konsonan lain.
- **Contoh**:
  1. 지하철로 회사에 가요. — *Saya pergi ke kantor naik kereta bawah tanah.* / *I go to work by subway.*
  2. 버스로 학교에 갑니다. — *Saya pergi ke sekolah naik bus.* / *I go to school by bus.*
  3. 오른쪽으로 쭉 가세요. — *Silakan jalan lurus ke arah kanan.* / *Please go straight to the right.*
  4. 한국어로 자기소개를 해요. — *Saya memperkenalkan diri dengan bahasa Korea.* / *I introduce myself in Korean.*
- **Soal**:
  1. `[cloze]` `내일 비행기(   ) 제주도에 가요.` → **로**
  2. `[contrast]` `연필(   ) 이름을 쓰세요.` → **로**
  3. `[combination]` `Gabungkan '왼쪽' (kiri) + '(으)로':` → **왼쪽으로**
  4. `[error_detection]` `Pilih kalimat yang penggunaan (으)로-nya BENAR:` → **숟가락으로 밥을 먹어요.**
