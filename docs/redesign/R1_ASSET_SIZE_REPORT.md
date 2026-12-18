# Laporan Ukuran Aset R1 (Palet Tanah Liat vs Baseline v0.2.3)

- **Status:** Proposed
- **Arsip aset lama:** ssets/_archive_deprecated/v0_2_3_bright_palette/
- **Aset Approved yang tidak diubah:** ssets/brand/icon/** dan ssets/brand/wordmark/**

## Ringkasan per Kategori (Runtime Bundled + Master)

| Kategori | Jumlah Berkas | Sebelum (bytes) | Sesudah (bytes) | Selisih (bytes) | Selisih (%) |
|---|---:|---:|---:|---:|---:|
| sprites | 26 | 928,461 | 911,038 | -17,423 | -1.88% |
| models_3d | 22 | 712,182 | 697,262 | -14,920 | -2.09% |
| world | 28 | 1,158,436 | 1,154,754 | -3,682 | -0.32% |
| ui/icons | 10 | 281,711 | 283,872 | +2,161 | +0.77% |
| characters | 71 | 1,611,120 | 1,749,992 | +138,872 | +8.62% |
| **Total ssets/ diregenerasi** | **157** | **4,691,910** | **4,796,918** | **+105,008** | **+2.24%** |

**Total aset runtime yang dibundel di pp/assets/ (84 berkas):** 1,039,179 bytes -> 1,008,094 bytes (-31,085 bytes / -2.99%).

## Rincian Berkas Runtime yang Dibundel di pp/assets/

| Path Relatif | Sebelum (bytes) | Sesudah (bytes) | Selisih (bytes) | Selisih (%) |
|---|---:|---:|---:|---:|
| sprites/characters/avatar_cheer_sheet.webp | 33,226 | 31,584 | -1,642 | -4.94% |
| sprites/characters/avatar_idle_sheet.webp | 30,126 | 28,632 | -1,494 | -4.96% |
| sprites/characters/avatar_walk_sheet.webp | 31,424 | 31,142 | -282 | -0.90% |
| sprites/characters/tutor_cheer_sheet.webp | 29,324 | 28,686 | -638 | -2.18% |
| sprites/characters/tutor_idle_sheet.webp | 26,884 | 25,862 | -1,022 | -3.80% |
| sprites/characters/tutor_talk_sheet.webp | 27,446 | 26,502 | -944 | -3.44% |
| sprites/characters/tutor_think_sheet.webp | 26,826 | 26,032 | -794 | -2.96% |
| sprites/icons/ui_icon_mic_voice_sheet.webp | 9,650 | 9,434 | -216 | -2.24% |
| sprites/icons/ui_icon_speaker_sound_sheet.webp | 6,144 | 5,800 | -344 | -5.60% |
| sprites/icons/ui_icon_streak_flame_sheet.webp | 8,816 | 8,226 | -590 | -6.69% |
| sprites/icons/ui_icon_trophy_sparkle_sheet.webp | 8,556 | 8,366 | -190 | -2.22% |
| sprites/icons/ui_icon_voxel_chest_sheet.webp | 10,802 | 9,398 | -1,404 | -13.00% |
| sprites/sprite_animation_manifest.json | 5,380 | 5,379 | -1 | -0.02% |
| models_3d/models_3d_manifest.json | 4,759 | 4,759 | +0 | +0.00% |
| models_3d/voxel_avatar_learner.glb | 33,224 | 33,224 | +0 | +0.00% |
| models_3d/voxel_hangul_tile_block.glb | 5,144 | 5,144 | +0 | +0.00% |
| models_3d/voxel_learning_path_node.glb | 7,908 | 7,908 | +0 | +0.00% |
| models_3d/voxel_mic_voice.glb | 10,488 | 10,488 | +0 | +0.00% |
| models_3d/voxel_progress_trophy.glb | 13,100 | 13,100 | +0 | +0.00% |
| models_3d/voxel_reward_chest.glb | 10,880 | 10,880 | +0 | +0.00% |
| models_3d/voxel_room_floor_tile.glb | 4,216 | 4,216 | +0 | +0.00% |
| models_3d/voxel_sky_clouds.glb | 10,208 | 10,208 | +0 | +0.00% |
| models_3d/voxel_speaker_sound.glb | 8,276 | 8,276 | +0 | +0.00% |
| models_3d/voxel_srs_flashcard.glb | 8,416 | 8,416 | +0 | +0.00% |
| models_3d/voxel_stage_backdrop.glb | 28,336 | 28,336 | +0 | +0.00% |
| models_3d/voxel_streak_flame.glb | 11,752 | 11,752 | +0 | +0.00% |
| models_3d/voxel_study_desk.glb | 9,740 | 9,740 | +0 | +0.00% |
| models_3d/voxel_topik_listening.glb | 8,608 | 8,608 | +0 | +0.00% |
| models_3d/voxel_topik_reading.glb | 7,532 | 7,532 | +0 | +0.00% |
| models_3d/voxel_topik_target.glb | 8,800 | 8,800 | +0 | +0.00% |
| models_3d/voxel_topik_writing.glb | 5,876 | 5,876 | +0 | +0.00% |
| models_3d/voxel_tutor_chat_bubble.glb | 10,608 | 10,608 | +0 | +0.00% |
| models_3d/voxel_tutor_ieum.glb | 37,284 | 37,284 | +0 | +0.00% |
| models_3d/voxel_vocab_book.glb | 7,348 | 7,348 | +0 | +0.00% |
| world/backgrounds/voxel_stage_bg.webp | 9,600 | 8,884 | -716 | -7.46% |
| world/hangul/hangul_tile_consonant.webp | 16,562 | 15,678 | -884 | -5.34% |
| world/hangul/hangul_tile_syllable.webp | 16,270 | 15,180 | -1,090 | -6.70% |
| world/hangul/hangul_tile_vowel.webp | 17,524 | 16,268 | -1,256 | -7.17% |
| world/learning_objects/learning_path_node.webp | 14,550 | 14,466 | -84 | -0.58% |
| world/learning_objects/progress_trophy.webp | 14,792 | 14,104 | -688 | -4.65% |
| world/learning_objects/srs_flashcard.webp | 18,044 | 17,232 | -812 | -4.50% |
| world/learning_objects/tutor_chat_bubble.webp | 16,186 | 15,454 | -732 | -4.52% |
| world/learning_objects/vocab_book.webp | 17,188 | 16,080 | -1,108 | -6.45% |
| world/topik_objects/topik_listening_object.webp | 14,206 | 13,604 | -602 | -4.24% |
| world/topik_objects/topik_reading_object.webp | 16,666 | 15,478 | -1,188 | -7.13% |
| world/topik_objects/topik_timer_target.webp | 16,186 | 14,966 | -1,220 | -7.54% |
| world/topik_objects/topik_writing_object.webp | 17,878 | 16,744 | -1,134 | -6.34% |
| ui/icons/ui_icon_friends_social.webp | 14,708 | 14,032 | -676 | -4.60% |
| ui/icons/ui_icon_mic_voice.webp | 14,380 | 13,406 | -974 | -6.77% |
| ui/icons/ui_icon_settings_gear.webp | 15,342 | 14,700 | -642 | -4.18% |
| ui/icons/ui_icon_speaker_sound.webp | 14,728 | 14,644 | -84 | -0.57% |
| ui/icons/ui_icon_streak_flame.webp | 12,288 | 11,216 | -1,072 | -8.72% |
| characters/avatar/accessory/avatar_accessory_beanie_01.webp | 6,876 | 6,140 | -736 | -10.70% |
| characters/avatar/accessory/avatar_accessory_cap_01.webp | 6,444 | 6,026 | -418 | -6.49% |
| characters/avatar/accessory/avatar_accessory_glasses_01.webp | 3,608 | 3,260 | -348 | -9.65% |
| characters/avatar/accessory/avatar_accessory_headphones_01.webp | 5,002 | 4,730 | -272 | -5.44% |
| characters/avatar/accessory/avatar_accessory_scarf_01.webp | 3,818 | 3,446 | -372 | -9.74% |
| characters/avatar/base/avatar_base_default.webp | 12,312 | 12,272 | -40 | -0.32% |
| characters/avatar/base/avatar_preset_01.webp | 15,460 | 14,862 | -598 | -3.87% |
| characters/avatar/base/avatar_preset_02.webp | 14,436 | 14,046 | -390 | -2.70% |
| characters/avatar/base/avatar_preset_03.webp | 15,336 | 14,686 | -650 | -4.24% |
| characters/avatar/expression/avatar_expression_happy.webp | 3,738 | 3,592 | -146 | -3.91% |
| characters/avatar/expression/avatar_expression_neutral.webp | 1,816 | 1,784 | -32 | -1.76% |
| characters/avatar/expression/avatar_expression_proud.webp | 3,628 | 3,474 | -154 | -4.24% |
| characters/avatar/expression/avatar_expression_surprised.webp | 1,838 | 1,822 | -16 | -0.87% |
| characters/avatar/expression/avatar_expression_thinking.webp | 2,468 | 2,414 | -54 | -2.19% |
| characters/avatar/hair/avatar_hair_bob_01.webp | 4,916 | 4,710 | -206 | -4.19% |
| characters/avatar/hair/avatar_hair_bun_01.webp | 4,664 | 4,450 | -214 | -4.59% |
| characters/avatar/hair/avatar_hair_parted_01.webp | 4,468 | 4,170 | -298 | -6.67% |
| characters/avatar/hair/avatar_hair_short_01.webp | 4,314 | 4,044 | -270 | -6.26% |
| characters/avatar/hair/avatar_hair_wave_01.webp | 6,650 | 6,018 | -632 | -9.50% |
| characters/avatar/outfit/avatar_outfit_cardigan_01.webp | 3,978 | 4,304 | +326 | +8.20% |
| characters/avatar/outfit/avatar_outfit_casual_01.webp | 4,582 | 4,430 | -152 | -3.32% |
| characters/avatar/outfit/avatar_outfit_hanbok_01.webp | 4,960 | 5,114 | +154 | +3.10% |
| characters/avatar/outfit/avatar_outfit_hoodie_01.webp | 4,224 | 3,726 | -498 | -11.79% |
| characters/avatar/outfit/avatar_outfit_jacket_01.webp | 4,966 | 4,552 | -414 | -8.34% |
| characters/tutor/tutor_expression_happy.webp | 13,974 | 13,960 | -14 | -0.10% |
| characters/tutor/tutor_expression_neutral.webp | 13,658 | 13,694 | +36 | +0.26% |
| characters/tutor/tutor_expression_proud.webp | 13,936 | 13,932 | -4 | -0.03% |
| characters/tutor/tutor_expression_surprised.webp | 13,658 | 13,680 | +22 | +0.16% |
| characters/tutor/tutor_expression_thinking.webp | 13,876 | 13,892 | +16 | +0.12% |
| characters/tutor/tutor_ieum_happy.webp | 13,974 | 13,960 | -14 | -0.10% |
| characters/tutor/tutor_ieum_neutral.webp | 13,658 | 13,694 | +36 | +0.26% |
| characters/tutor/tutor_ieum_speaking.webp | 13,738 | 13,528 | -210 | -1.53% |
