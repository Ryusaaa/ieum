import 'package:flutter_test/flutter_test.dart';
import 'package:ieum_app/domain/topik_session.dart';
import 'package:ieum_app/features/content/content_models.dart';
import 'package:ieum_app/features/practice/topik_content_adapter.dart';

void main() {
  group('TopikContentAdapter', () {
    test('adapts keyed and unkeyed multiple-choice items without guessing keys',
        () {
      const items = [
        ContentItem(
          id: '1',
          chapter: 'ch1',
          position: 1,
          type: 'soal_pilihan',
          version: 1,
          payload: {
            'prompt': '도서관에서 책을 (   ).',
            'options': ['읽습니다', '먹습니다', '갑니다', '잡니다'],
            'answer_index': 0,
            'section': 'reading',
            'points': 2,
          },
        ),
        ContentItem(
          id: '2',
          chapter: 'ch1',
          position: 2,
          type: 'soal_pilihan',
          version: 1,
          payload: {
            'prompt': 'Missing key item',
            'options': ['A', 'B', 'C', 'D'],
            'section': 'reading',
          },
        ),
        ContentItem(
          id: '3',
          chapter: 'ch1',
          position: 3,
          type: 'soal_tata_bahasa',
          version: 1,
          payload: {
            'prompt': '가: 어디 가요? 나: 학교에 (   ).',
            'options': ['가요', '먹어요'],
            'answer': '가요',
            'section': 'listening',
            'transcript': '어디 가요? 학교에 가요.',
          },
        ),
      ];

      final report = TopikContentAdapter.adaptBookItems(
        bookSlug: 'topik-prep',
        items: items,
      );

      expect(report.questions.length, 3);
      expect(report.unkeyedCount, 1);
      expect(report.questions[0].hasAnswerKey, isTrue);
      expect(report.questions[0].correctIndex, 0);
      expect(report.questions[0].pointWeight, 2.0);
      expect(report.questions[1].hasAnswerKey, isFalse);
      expect(report.questions[1].correctIndex, TopikQuestion.unkeyedIndex);
      expect(report.questions[2].section, TopikSection.listening);
      expect(report.questions[2].correctIndex, 0);
      expect(report.questions[2].speechScript, '어디 가요? 학교에 가요.');
    });

    test('builds deterministic reading questions from vocab-only books', () {
      const vocab = [
        ContentItem(
          id: 'v1',
          chapter: 'ch1',
          position: 1,
          type: 'kartu_kosakata',
          version: 1,
          payload: {'korean': '학교', 'meaning': 'sekolah'},
        ),
        ContentItem(
          id: 'v2',
          chapter: 'ch1',
          position: 2,
          type: 'kartu_kosakata',
          version: 1,
          payload: {'korean': '도서관', 'meaning': 'perpustakaan'},
        ),
        ContentItem(
          id: 'v3',
          chapter: 'ch1',
          position: 3,
          type: 'kartu_kosakata',
          version: 1,
          payload: {'korean': '우산', 'meaning': 'payung'},
        ),
        ContentItem(
          id: 'v4',
          chapter: 'ch1',
          position: 4,
          type: 'kartu_kosakata',
          version: 1,
          payload: {'korean': '물', 'meaning': 'air'},
        ),
      ];

      final report = TopikContentAdapter.adaptBookItems(
        bookSlug: 'vocab-book',
        items: vocab,
        maxQuestions: 2,
      );

      expect(report.questions.length, 2);
      expect(report.questions.first.options.length, 4);
      expect(report.questions.first.hasAnswerKey, isTrue);
      expect(
        report.questions.first.options[report.questions.first.correctIndex],
        'sekolah',
      );
    });
  });
}
