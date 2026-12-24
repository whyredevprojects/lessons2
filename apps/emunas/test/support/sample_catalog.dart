import 'package:emunas_data/emunas_data.dart';

const _languages = [
  ContentLanguage(
    code: 'en',
    name: 'English',
    isRtl: false,
    fallback: ['en', 'yi'],
  ),
  ContentLanguage(
    code: 'yi',
    name: 'אידיש',
    isRtl: true,
    fallback: ['yi', 'en'],
  ),
];

/// One area, English unless [area] says otherwise.
EmunasCatalog sampleCatalog(List<EmunasGroup> groups, {String area = 'en'}) =>
    EmunasCatalog(
      buildId: 'test',
      dataSha: null,
      languages: _languages,
      aiLabel: const Localized({'en': 'Made by AI', 'yi': 'דורך AI'}),
      areas: [
        EmunasArea(
          id: area,
          title: const Localized({'en': 'English', 'yi': 'אידיש'}),
          items: groups,
        ),
      ],
    );

EmunasGroup sampleGroup(
  String id,
  List<EmunasItem> items, {
  EmunasGroupKind kind = EmunasGroupKind.category,
}) =>
    EmunasGroup(id: id, kind: kind, title: Localized({'en': id}), items: items);

EmunasClass sampleClass(
  String id, {
  String? shiurId,
  String language = 'en',
  String? title,
  String? heading,
  String? number,
  String? perek,
  List<int> years = const [],
  ({int number, int of})? part,
  String? improvedAudioUrl,
}) => EmunasClass(
  id: id,
  shiurId: shiurId ?? id,
  language: language,
  title: title ?? shiurId ?? id,
  heading: heading,
  number: number,
  perek: perek,
  years: years,
  part: part,
  duration: const Duration(minutes: 10),
  audioUrl: 'https://media.example/$id.mp3',
  improvedAudioUrl: improvedAudioUrl,
  hasNotes: true,
);
